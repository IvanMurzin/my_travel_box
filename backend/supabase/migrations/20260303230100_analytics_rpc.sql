drop function if exists public.rpc_tx_list(uuid, uuid, int, timestamptz, uuid);

create or replace function public.rpc_tx_list(
  p_user_id uuid,
  p_trip_id uuid,
  p_limit int,
  p_cursor_occurred_at timestamptz,
  p_cursor_id uuid,
  p_category_id int,
  p_from timestamptz,
  p_to timestamptz
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_limit int;
begin
  perform public.rpc_require_active_profile(p_user_id);
  perform public.rpc_require_trip_membership(p_user_id, p_trip_id);

  if (p_cursor_occurred_at is null and p_cursor_id is not null)
    or (p_cursor_occurred_at is not null and p_cursor_id is null) then
    raise exception 'validation';
  end if;

  if p_category_id is not null and p_category_id <= 0 then
    raise exception 'validation';
  end if;

  if p_from is not null and p_to is not null and p_from > p_to then
    raise exception 'validation';
  end if;

  v_limit := greatest(1, least(coalesce(p_limit, 30), 100));

  return (
    with selected as (
      select
        tx.id,
        tx.trip_id,
        tx.title,
        tx.amount_str,
        tx.currency_code,
        tx.occurred_at,
        tx.category_id,
        tx.description,
        tx.author_user_id,
        tx.is_shared,
        tx.created_by,
        tx.created_at,
        tx.updated_at
      from public.transactions tx
      where tx.trip_id = p_trip_id
        and (
          p_category_id is null
          or tx.category_id = p_category_id
        )
        and (
          p_from is null
          or tx.occurred_at >= p_from
        )
        and (
          p_to is null
          or tx.occurred_at <= p_to
        )
        and (
          p_cursor_occurred_at is null
          or tx.occurred_at < p_cursor_occurred_at
          or (tx.occurred_at = p_cursor_occurred_at and tx.id < p_cursor_id)
        )
      order by tx.occurred_at desc, tx.id desc
      limit v_limit + 1
    ),
    page_items as (
      select *
      from selected s
      order by s.occurred_at desc, s.id desc
      limit v_limit
    ),
    next_row as (
      select s.occurred_at, s.id
      from selected s
      order by s.occurred_at desc, s.id desc
      offset v_limit
      limit 1
    )
    select jsonb_build_object(
      'items',
      coalesce(
        (
          select jsonb_agg(
            jsonb_build_object(
              'id', pi.id,
              'trip_id', pi.trip_id,
              'title', pi.title,
              'amount', pi.amount_str,
              'currency_code', pi.currency_code,
              'occurred_at', pi.occurred_at,
              'category_id', pi.category_id,
              'description', pi.description,
              'author_user_id', pi.author_user_id,
              'is_shared', pi.is_shared,
              'created_by', pi.created_by,
              'created_at', pi.created_at,
              'updated_at', pi.updated_at
            )
            order by pi.occurred_at desc, pi.id desc
          )
          from page_items pi
        ),
        '[]'::jsonb
      ),
      'next_cursor_occurred_at', (select nr.occurred_at from next_row nr),
      'next_cursor_id', (select nr.id from next_row nr)
    )
  );
end;
$$;

create or replace function public.rpc_tx_analytics(
  p_user_id uuid,
  p_trip_id uuid,
  p_from timestamptz,
  p_to timestamptz
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_trip_currency_code text;
  v_trip_usd_rate_num numeric;
  v_default_from timestamptz;
  v_default_to timestamptz;
  v_from timestamptz;
  v_to timestamptz;
begin
  perform public.rpc_require_active_profile(p_user_id);
  perform public.rpc_require_trip_membership(p_user_id, p_trip_id);

  select
    t.base_currency_code,
    c.usd_rate_num
  into
    v_trip_currency_code,
    v_trip_usd_rate_num
  from public.trips t
  inner join public.currencies c
    on c.code = t.base_currency_code
  where t.id = p_trip_id;

  if not found then
    raise exception 'not_found';
  end if;

  if v_trip_usd_rate_num is null or v_trip_usd_rate_num <= 0 then
    raise exception 'validation';
  end if;

  select
    min(tx.occurred_at),
    max(tx.occurred_at)
  into
    v_default_from,
    v_default_to
  from public.transactions tx
  where tx.trip_id = p_trip_id;

  if v_default_from is null or v_default_to is null then
    return jsonb_build_object(
      'trip_id', p_trip_id,
      'currency_code', v_trip_currency_code,
      'from', null,
      'to', null,
      'total_spent', '0',
      'items', '[]'::jsonb
    );
  end if;

  v_from := coalesce(p_from, v_default_from);
  v_to := coalesce(p_to, v_default_to);

  if v_from > v_to then
    raise exception 'validation';
  end if;

  return (
    with filtered as (
      select
        tx.category_id,
        ((tx.amount_num * tx_currency.usd_rate_num) / v_trip_usd_rate_num) as amount_trip
      from public.transactions tx
      inner join public.currencies tx_currency
        on tx_currency.code = tx.currency_code
      where tx.trip_id = p_trip_id
        and tx.occurred_at >= v_from
        and tx.occurred_at <= v_to
    ),
    total as (
      select coalesce(sum(f.amount_trip), 0::numeric) as total_trip
      from filtered f
    ),
    by_category as (
      select
        f.category_id,
        coalesce(sum(f.amount_trip), 0::numeric) as amount_trip
      from filtered f
      group by f.category_id
    ),
    items as (
      select
        bc.category_id,
        bc.amount_trip,
        case
          when t.total_trip = 0 then 0::numeric
          else round((bc.amount_trip / t.total_trip) * 100, 2)
        end as percent
      from by_category bc
      cross join total t
    )
    select jsonb_build_object(
      'trip_id', p_trip_id,
      'currency_code', v_trip_currency_code,
      'from', v_from,
      'to', v_to,
      'total_spent', (select t.total_trip::text from total t),
      'items',
      coalesce(
        (
          select jsonb_agg(
            jsonb_build_object(
              'category_id', i.category_id,
              'amount', i.amount_trip::text,
              'percent', i.percent::text
            )
            order by i.amount_trip desc, i.category_id asc
          )
          from items i
        ),
        '[]'::jsonb
      )
    )
  );
end;
$$;

create index if not exists transactions_trip_category_occurred_idx
  on public.transactions (trip_id, category_id, occurred_at desc);

grant execute on function public.rpc_tx_list(
  uuid,
  uuid,
  int,
  timestamptz,
  uuid,
  int,
  timestamptz,
  timestamptz
) to authenticated, service_role;
grant execute on function public.rpc_tx_analytics(uuid, uuid, timestamptz, timestamptz)
  to authenticated, service_role;
