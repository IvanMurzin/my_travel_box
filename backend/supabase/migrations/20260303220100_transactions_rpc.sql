create or replace function public.rpc_trip_total_spent(
  p_user_id uuid,
  p_trip_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_trip_currency_code text;
  v_trip_usd_rate_num numeric;
  v_total_usd numeric;
  v_total_trip numeric;
begin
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

  select coalesce(sum(tx.amount_num * tx_currency.usd_rate_num), 0::numeric)
  into v_total_usd
  from public.transactions tx
  inner join public.currencies tx_currency
    on tx_currency.code = tx.currency_code
  where tx.trip_id = p_trip_id;

  v_total_trip := v_total_usd / v_trip_usd_rate_num;

  return jsonb_build_object(
    'total_spent', coalesce(v_total_trip, 0::numeric)::text,
    'currency_code', v_trip_currency_code
  );
end;
$$;

create or replace function public.rpc_trip_item_json(
  p_user_id uuid,
  p_trip_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_trip record;
  v_total jsonb;
begin
  select
    t.id,
    t.name,
    t.base_currency_code,
    t.starts_at,
    t.ends_at,
    t.description,
    t.timezone,
    t.invite_code,
    t.created_by,
    t.is_archived,
    t.updated_at,
    (
      select count(*)::int
      from public.trip_members tm
      where tm.trip_id = t.id
    ) as members_count
  into v_trip
  from public.trips t
  where t.id = p_trip_id;

  if not found then
    return null;
  end if;

  v_total := public.rpc_trip_total_spent(p_user_id, p_trip_id);

  return jsonb_build_object(
    'id', v_trip.id,
    'name', v_trip.name,
    'base_currency_code', v_trip.base_currency_code,
    'starts_at', v_trip.starts_at,
    'ends_at', v_trip.ends_at,
    'description', v_trip.description,
    'timezone', v_trip.timezone,
    'invite_code', v_trip.invite_code,
    'created_by', v_trip.created_by,
    'is_archived', v_trip.is_archived,
    'total_spent', v_total->>'total_spent',
    'total_currency_code', v_total->>'currency_code',
    'members_count', v_trip.members_count,
    'updated_at', v_trip.updated_at
  );
end;
$$;

create or replace function public.rpc_trips_list(
  p_user_id uuid,
  p_include_archived boolean
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_active_trip_id uuid;
begin
  v_active_trip_id := public.rpc_require_active_profile(p_user_id);

  return jsonb_build_object(
    'items',
    coalesce(
      (
        select jsonb_agg(
          public.rpc_trip_item_json(p_user_id, t.id)
          order by
            case when t.id = v_active_trip_id then 0 else 1 end,
            t.updated_at desc,
            t.id asc
        )
        from public.trips t
        inner join public.trip_members tm
          on tm.trip_id = t.id
        where tm.user_id = p_user_id
          and (
            coalesce(p_include_archived, false)
            or t.is_archived = false
          )
      ),
      '[]'::jsonb
    ),
    'active_trip_id', v_active_trip_id
  );
end;
$$;

create or replace function public.rpc_trips_create(
  p_user_id uuid,
  p_name text,
  p_base_currency_code text,
  p_starts_at timestamptz,
  p_ends_at timestamptz,
  p_description text,
  p_timezone text
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_name text;
  v_base_currency_code text;
  v_timezone text;
  v_description text;
  v_trip_id uuid;
  v_active_trip_id uuid;
begin
  v_active_trip_id := public.rpc_require_active_profile(p_user_id);

  v_name := trim(coalesce(p_name, ''));
  if char_length(v_name) < 1 or char_length(v_name) > 64 then
    raise exception 'validation';
  end if;

  v_base_currency_code := upper(trim(coalesce(p_base_currency_code, '')));
  if v_base_currency_code !~ '^[A-Z]{3}$' then
    raise exception 'validation';
  end if;

  v_timezone := trim(coalesce(p_timezone, ''));
  if char_length(v_timezone) < 1 then
    raise exception 'validation';
  end if;

  if p_starts_at is not null and p_ends_at is not null and p_ends_at < p_starts_at then
    raise exception 'validation';
  end if;

  v_description := nullif(trim(coalesce(p_description, '')), '');

  insert into public.trips (
    name,
    base_currency_code,
    starts_at,
    ends_at,
    description,
    timezone,
    invite_code,
    created_by
  )
  values (
    v_name,
    v_base_currency_code,
    p_starts_at,
    p_ends_at,
    v_description,
    v_timezone,
    public.generate_trip_invite_code(),
    p_user_id
  )
  returning id into v_trip_id;

  insert into public.trip_members (trip_id, user_id)
  values (v_trip_id, p_user_id)
  on conflict (trip_id, user_id) do nothing;

  if v_active_trip_id is null then
    v_active_trip_id := v_trip_id;
    update public.profiles
    set active_trip_id = v_active_trip_id
    where id = p_user_id;
  end if;

  return jsonb_build_object(
    'trip', public.rpc_trip_item_json(p_user_id, v_trip_id),
    'active_trip_id', v_active_trip_id
  );
end;
$$;

create or replace function public.rpc_trips_update(
  p_user_id uuid,
  p_trip_id uuid,
  p_name text,
  p_base_currency_code text,
  p_starts_at timestamptz,
  p_ends_at timestamptz,
  p_description text,
  p_timezone text
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_name text;
  v_base_currency_code text;
  v_timezone text;
  v_description text;
begin
  perform public.rpc_require_active_profile(p_user_id);
  perform public.rpc_require_trip_membership(p_user_id, p_trip_id);

  if p_name is not null then
    v_name := trim(p_name);
    if char_length(v_name) < 1 or char_length(v_name) > 64 then
      raise exception 'validation';
    end if;
  end if;

  if p_base_currency_code is not null then
    v_base_currency_code := upper(trim(p_base_currency_code));
    if v_base_currency_code !~ '^[A-Z]{3}$' then
      raise exception 'validation';
    end if;
  end if;

  if p_timezone is not null then
    v_timezone := trim(p_timezone);
    if char_length(v_timezone) < 1 then
      raise exception 'validation';
    end if;
  end if;

  if p_starts_at is not null and p_ends_at is not null and p_ends_at < p_starts_at then
    raise exception 'validation';
  end if;

  if p_description is not null then
    v_description := nullif(trim(p_description), '');
  end if;

  update public.trips
  set
    name = case when p_name is null then name else v_name end,
    base_currency_code = case
      when p_base_currency_code is null then base_currency_code
      else v_base_currency_code
    end,
    starts_at = case when p_starts_at is null then starts_at else p_starts_at end,
    ends_at = case when p_ends_at is null then ends_at else p_ends_at end,
    description = case when p_description is null then description else v_description end,
    timezone = case when p_timezone is null then timezone else v_timezone end
  where id = p_trip_id;

  if not found then
    raise exception 'not_found';
  end if;

  return public.rpc_trip_item_json(p_user_id, p_trip_id);
end;
$$;

create or replace function public.rpc_trips_join_by_code(
  p_user_id uuid,
  p_invite_code text
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_code text;
  v_trip_id uuid;
begin
  perform public.rpc_require_active_profile(p_user_id);

  v_code := upper(trim(coalesce(p_invite_code, '')));
  if char_length(v_code) < 6 or char_length(v_code) > 12 then
    raise exception 'validation';
  end if;

  select t.id
  into v_trip_id
  from public.trips t
  where t.invite_code = v_code;

  if v_trip_id is null then
    raise exception 'not_found';
  end if;

  insert into public.trip_members (trip_id, user_id)
  values (v_trip_id, p_user_id)
  on conflict (trip_id, user_id) do nothing;

  update public.profiles
  set active_trip_id = v_trip_id
  where id = p_user_id;

  update public.trips
  set updated_at = now()
  where id = v_trip_id;

  return jsonb_build_object(
    'trip', public.rpc_trip_item_json(p_user_id, v_trip_id),
    'active_trip_id', v_trip_id
  );
end;
$$;

create or replace function public.rpc_tx_list(
  p_user_id uuid,
  p_trip_id uuid,
  p_limit int,
  p_cursor_occurred_at timestamptz,
  p_cursor_id uuid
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

create or replace function public.rpc_tx_create(
  p_user_id uuid,
  p_trip_id uuid,
  p_title text,
  p_amount_str text,
  p_currency_code text,
  p_occurred_at timestamptz,
  p_category_id int,
  p_description text,
  p_author_user_id uuid,
  p_is_shared boolean
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_title text;
  v_amount_str text;
  v_amount_num numeric;
  v_currency_code text;
  v_description text;
  v_is_shared boolean;
  v_author_user_id uuid;
  v_tx public.transactions%rowtype;
begin
  perform public.rpc_require_active_profile(p_user_id);
  perform public.rpc_require_trip_membership(p_user_id, p_trip_id);

  v_title := trim(coalesce(p_title, ''));
  if char_length(v_title) < 1 or char_length(v_title) > 64 then
    raise exception 'validation';
  end if;

  v_amount_str := trim(coalesce(p_amount_str, ''));
  if v_amount_str !~ '^[0-9]+([.][0-9]+)?$' then
    raise exception 'validation';
  end if;

  begin
    v_amount_num := v_amount_str::numeric;
  exception when others then
    raise exception 'validation';
  end;

  if v_amount_num <= 0 then
    raise exception 'validation';
  end if;

  v_currency_code := upper(trim(coalesce(p_currency_code, '')));
  if v_currency_code !~ '^[A-Z]{3}$' then
    raise exception 'validation';
  end if;

  perform 1
  from public.currencies c
  where c.code = v_currency_code;

  if not found then
    raise exception 'validation';
  end if;

  if p_occurred_at is null then
    raise exception 'validation';
  end if;

  perform 1
  from public.categories c
  where c.id = p_category_id
    and c.is_active = true;

  if not found then
    raise exception 'validation';
  end if;

  v_description := nullif(trim(coalesce(p_description, '')), '');
  v_is_shared := coalesce(p_is_shared, false);

  if v_is_shared then
    v_author_user_id := null;
  else
    v_author_user_id := coalesce(p_author_user_id, p_user_id);
    perform 1
    from public.trip_members tm
    where tm.trip_id = p_trip_id
      and tm.user_id = v_author_user_id;

    if not found then
      raise exception 'validation';
    end if;
  end if;

  insert into public.transactions (
    trip_id,
    title,
    amount_str,
    amount_num,
    currency_code,
    occurred_at,
    category_id,
    description,
    author_user_id,
    is_shared,
    created_by
  )
  values (
    p_trip_id,
    v_title,
    v_amount_str,
    v_amount_num,
    v_currency_code,
    p_occurred_at,
    p_category_id,
    v_description,
    v_author_user_id,
    v_is_shared,
    p_user_id
  )
  returning * into v_tx;

  update public.trips
  set updated_at = now()
  where id = p_trip_id;

  return jsonb_build_object(
    'transaction',
    jsonb_build_object(
      'id', v_tx.id,
      'trip_id', v_tx.trip_id,
      'title', v_tx.title,
      'amount', v_tx.amount_str,
      'currency_code', v_tx.currency_code,
      'occurred_at', v_tx.occurred_at,
      'category_id', v_tx.category_id,
      'description', v_tx.description,
      'author_user_id', v_tx.author_user_id,
      'is_shared', v_tx.is_shared,
      'created_by', v_tx.created_by,
      'created_at', v_tx.created_at,
      'updated_at', v_tx.updated_at
    ),
    'trip_total', public.rpc_trip_total_spent(p_user_id, p_trip_id)
  );
end;
$$;

create or replace function public.rpc_tx_update(
  p_user_id uuid,
  p_trip_id uuid,
  p_tx_id uuid,
  p_title text,
  p_amount_str text,
  p_currency_code text,
  p_occurred_at timestamptz,
  p_category_id int,
  p_description text,
  p_author_user_id uuid,
  p_is_shared boolean
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_title text;
  v_amount_str text;
  v_amount_num numeric;
  v_currency_code text;
  v_description text;
  v_is_shared boolean;
  v_author_user_id uuid;
  v_tx public.transactions%rowtype;
begin
  perform public.rpc_require_active_profile(p_user_id);
  perform public.rpc_require_trip_membership(p_user_id, p_trip_id);

  v_title := trim(coalesce(p_title, ''));
  if char_length(v_title) < 1 or char_length(v_title) > 64 then
    raise exception 'validation';
  end if;

  v_amount_str := trim(coalesce(p_amount_str, ''));
  if v_amount_str !~ '^[0-9]+([.][0-9]+)?$' then
    raise exception 'validation';
  end if;

  begin
    v_amount_num := v_amount_str::numeric;
  exception when others then
    raise exception 'validation';
  end;

  if v_amount_num <= 0 then
    raise exception 'validation';
  end if;

  v_currency_code := upper(trim(coalesce(p_currency_code, '')));
  if v_currency_code !~ '^[A-Z]{3}$' then
    raise exception 'validation';
  end if;

  perform 1
  from public.currencies c
  where c.code = v_currency_code;

  if not found then
    raise exception 'validation';
  end if;

  if p_occurred_at is null then
    raise exception 'validation';
  end if;

  perform 1
  from public.categories c
  where c.id = p_category_id
    and c.is_active = true;

  if not found then
    raise exception 'validation';
  end if;

  v_description := nullif(trim(coalesce(p_description, '')), '');
  v_is_shared := coalesce(p_is_shared, false);

  if v_is_shared then
    v_author_user_id := null;
  else
    v_author_user_id := coalesce(p_author_user_id, p_user_id);
    perform 1
    from public.trip_members tm
    where tm.trip_id = p_trip_id
      and tm.user_id = v_author_user_id;

    if not found then
      raise exception 'validation';
    end if;
  end if;

  update public.transactions tx
  set
    title = v_title,
    amount_str = v_amount_str,
    amount_num = v_amount_num,
    currency_code = v_currency_code,
    occurred_at = p_occurred_at,
    category_id = p_category_id,
    description = v_description,
    author_user_id = v_author_user_id,
    is_shared = v_is_shared
  where tx.id = p_tx_id
    and tx.trip_id = p_trip_id
  returning tx.* into v_tx;

  if v_tx.id is null then
    raise exception 'not_found';
  end if;

  update public.trips
  set updated_at = now()
  where id = p_trip_id;

  return jsonb_build_object(
    'transaction',
    jsonb_build_object(
      'id', v_tx.id,
      'trip_id', v_tx.trip_id,
      'title', v_tx.title,
      'amount', v_tx.amount_str,
      'currency_code', v_tx.currency_code,
      'occurred_at', v_tx.occurred_at,
      'category_id', v_tx.category_id,
      'description', v_tx.description,
      'author_user_id', v_tx.author_user_id,
      'is_shared', v_tx.is_shared,
      'created_by', v_tx.created_by,
      'created_at', v_tx.created_at,
      'updated_at', v_tx.updated_at
    ),
    'trip_total', public.rpc_trip_total_spent(p_user_id, p_trip_id)
  );
end;
$$;

create or replace function public.rpc_tx_delete(
  p_user_id uuid,
  p_trip_id uuid,
  p_tx_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_deleted_id uuid;
begin
  perform public.rpc_require_active_profile(p_user_id);
  perform public.rpc_require_trip_membership(p_user_id, p_trip_id);

  delete from public.transactions tx
  where tx.id = p_tx_id
    and tx.trip_id = p_trip_id
  returning tx.id into v_deleted_id;

  if v_deleted_id is null then
    raise exception 'not_found';
  end if;

  update public.trips
  set updated_at = now()
  where id = p_trip_id;

  return jsonb_build_object(
    'ok', true,
    'trip_total', public.rpc_trip_total_spent(p_user_id, p_trip_id)
  );
end;
$$;

grant execute on function public.rpc_trip_total_spent(uuid, uuid)
  to authenticated, service_role;
grant execute on function public.rpc_trip_item_json(uuid, uuid)
  to authenticated, service_role;
grant execute on function public.rpc_tx_list(uuid, uuid, int, timestamptz, uuid)
  to authenticated, service_role;
grant execute on function public.rpc_tx_create(
  uuid,
  uuid,
  text,
  text,
  text,
  timestamptz,
  int,
  text,
  uuid,
  boolean
) to authenticated, service_role;
grant execute on function public.rpc_tx_update(
  uuid,
  uuid,
  uuid,
  text,
  text,
  text,
  timestamptz,
  int,
  text,
  uuid,
  boolean
) to authenticated, service_role;
grant execute on function public.rpc_tx_delete(uuid, uuid, uuid)
  to authenticated, service_role;
