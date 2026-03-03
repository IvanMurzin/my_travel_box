create or replace function public.rpc_get_categories(p_user_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  perform 1
  from auth.users u
  where u.id = p_user_id;

  if not found then
    raise exception 'User not found';
  end if;

  return jsonb_build_object(
    'items',
    coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'id', c.id,
            'title', c.title,
            'sort_order', c.sort_order,
            'is_active', c.is_active
          )
        )
        from (
          select id, title, sort_order, is_active
          from public.categories
          order by is_active desc, sort_order asc, id asc
        ) c
      ),
      '[]'::jsonb
    )
  );
end;
$$;

create or replace function public.rpc_get_currencies(p_user_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  perform 1
  from auth.users u
  where u.id = p_user_id;

  if not found then
    raise exception 'User not found';
  end if;

  return jsonb_build_object(
    'items',
    coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'code', c.code,
            'name', c.name,
            'usd_rate', c.usd_rate_str,
            'rank', c.rank,
            'updated_at', c.updated_at
          )
        )
        from (
          select code, name, usd_rate_str, rank, updated_at
          from public.currencies
          order by rank asc, code asc
        ) c
      ),
      '[]'::jsonb
    )
  );
end;
$$;

create or replace function public.rpc_upsert_currencies(
  p_secret text,
  p_rows jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_expected_secret text;
  v_count int;
begin
  v_expected_secret := nullif(current_setting('app.settings.refresh_rates_secret', true), '');

  if v_expected_secret is not null and p_secret is distinct from v_expected_secret then
    raise exception 'Invalid secret';
  end if;

  if p_rows is null or jsonb_typeof(p_rows) <> 'array' then
    raise exception 'Rows must be an array';
  end if;

  insert into public.currencies (code, name, usd_rate_str, usd_rate_num, rank)
  select
    upper(trim(r.code)),
    coalesce(nullif(trim(r.name), ''), upper(trim(r.code))),
    r.usd_rate_str,
    r.usd_rate_num,
    r.rank
  from jsonb_to_recordset(p_rows) as r(
    code text,
    name text,
    usd_rate_str text,
    usd_rate_num numeric,
    rank int
  )
  where
    r.code is not null and char_length(trim(r.code)) > 0 and
    r.usd_rate_str is not null and char_length(trim(r.usd_rate_str)) > 0 and
    r.usd_rate_num is not null and
    r.rank is not null
  on conflict (code) do update
  set
    name = excluded.name,
    usd_rate_str = excluded.usd_rate_str,
    usd_rate_num = excluded.usd_rate_num,
    rank = excluded.rank,
    updated_at = now();

  get diagnostics v_count = row_count;

  return jsonb_build_object('ok', true, 'count', v_count);
end;
$$;

grant execute on function public.rpc_get_categories(uuid)
  to authenticated, service_role;
grant execute on function public.rpc_get_currencies(uuid)
  to authenticated, service_role;
grant execute on function public.rpc_upsert_currencies(text, jsonb)
  to service_role;
