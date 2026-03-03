create or replace function public.rpc_require_active_profile(p_user_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_profile public.profiles%rowtype;
begin
  perform public.rpc_me(p_user_id);

  select *
  into v_profile
  from public.profiles p
  where p.id = p_user_id;

  if not found or v_profile.is_deleted then
    raise exception 'forbidden';
  end if;

  return v_profile.active_trip_id;
end;
$$;

create or replace function public.rpc_require_trip_membership(
  p_user_id uuid,
  p_trip_id uuid
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  perform 1
  from public.trip_members tm
  where tm.trip_id = p_trip_id
    and tm.user_id = p_user_id;

  if not found then
    raise exception 'forbidden';
  end if;
end;
$$;

create or replace function public.rpc_trip_item_json(p_trip_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_trip record;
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
    'total_spent', '0',
    'total_currency_code', v_trip.base_currency_code,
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
          public.rpc_trip_item_json(t.id)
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
    'trip', public.rpc_trip_item_json(v_trip_id),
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

  return public.rpc_trip_item_json(p_trip_id);
end;
$$;

create or replace function public.rpc_trips_archive_toggle(
  p_user_id uuid,
  p_trip_id uuid,
  p_is_archived boolean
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
  perform public.rpc_require_trip_membership(p_user_id, p_trip_id);

  update public.trips
  set is_archived = coalesce(p_is_archived, false)
  where id = p_trip_id;

  if not found then
    raise exception 'not_found';
  end if;

  if coalesce(p_is_archived, false) and v_active_trip_id = p_trip_id then
    v_active_trip_id := null;
    update public.profiles
    set active_trip_id = null
    where id = p_user_id;
  end if;

  return jsonb_build_object(
    'ok', true,
    'active_trip_id', v_active_trip_id
  );
end;
$$;

create or replace function public.rpc_trips_delete(
  p_user_id uuid,
  p_trip_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_active_trip_id uuid;
  v_deleted_trip_id uuid;
begin
  v_active_trip_id := public.rpc_require_active_profile(p_user_id);
  perform public.rpc_require_trip_membership(p_user_id, p_trip_id);

  delete from public.trips
  where id = p_trip_id
  returning id into v_deleted_trip_id;

  if v_deleted_trip_id is null then
    raise exception 'not_found';
  end if;

  if v_active_trip_id = p_trip_id then
    v_active_trip_id := null;
    update public.profiles
    set active_trip_id = null
    where id = p_user_id;
  end if;

  return jsonb_build_object(
    'ok', true,
    'active_trip_id', v_active_trip_id
  );
end;
$$;

create or replace function public.rpc_trips_set_active(
  p_user_id uuid,
  p_trip_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_is_archived boolean;
begin
  perform public.rpc_require_active_profile(p_user_id);
  perform public.rpc_require_trip_membership(p_user_id, p_trip_id);

  select t.is_archived
  into v_is_archived
  from public.trips t
  where t.id = p_trip_id;

  if not found then
    raise exception 'not_found';
  end if;

  if v_is_archived then
    raise exception 'validation';
  end if;

  update public.profiles
  set active_trip_id = p_trip_id
  where id = p_user_id;

  return jsonb_build_object(
    'ok', true,
    'active_trip_id', p_trip_id
  );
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
    'trip', public.rpc_trip_item_json(v_trip_id),
    'active_trip_id', v_trip_id
  );
end;
$$;

create or replace function public.rpc_trips_leave(
  p_user_id uuid,
  p_trip_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_active_trip_id uuid;
  v_deleted_count int;
  v_members_count int;
  v_trip_deleted boolean := false;
begin
  v_active_trip_id := public.rpc_require_active_profile(p_user_id);

  delete from public.trip_members
  where trip_id = p_trip_id
    and user_id = p_user_id;

  get diagnostics v_deleted_count = row_count;

  if v_deleted_count = 0 then
    raise exception 'forbidden';
  end if;

  select count(*)::int
  into v_members_count
  from public.trip_members tm
  where tm.trip_id = p_trip_id;

  if v_members_count = 0 then
    delete from public.trips
    where id = p_trip_id;
    v_trip_deleted := true;
  else
    update public.trips
    set updated_at = now()
    where id = p_trip_id;
  end if;

  if v_active_trip_id = p_trip_id then
    v_active_trip_id := null;
    update public.profiles
    set active_trip_id = null
    where id = p_user_id;
  end if;

  return jsonb_build_object(
    'ok', true,
    'active_trip_id', v_active_trip_id,
    'trip_deleted', v_trip_deleted
  );
end;
$$;

create or replace function public.rpc_trip_members(
  p_user_id uuid,
  p_trip_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  perform public.rpc_require_active_profile(p_user_id);
  perform public.rpc_require_trip_membership(p_user_id, p_trip_id);

  return jsonb_build_object(
    'items',
    coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'user_id', tm.user_id,
            'name', p.name,
            'is_creator', (t.created_by = tm.user_id)
          )
          order by
            case when t.created_by = tm.user_id then 0 else 1 end,
            tm.joined_at asc,
            tm.user_id asc
        )
        from public.trip_members tm
        inner join public.profiles p
          on p.id = tm.user_id
        inner join public.trips t
          on t.id = tm.trip_id
        where tm.trip_id = p_trip_id
      ),
      '[]'::jsonb
    )
  );
end;
$$;

grant execute on function public.rpc_require_active_profile(uuid)
  to authenticated, service_role;
grant execute on function public.rpc_require_trip_membership(uuid, uuid)
  to authenticated, service_role;
grant execute on function public.rpc_trip_item_json(uuid)
  to authenticated, service_role;
grant execute on function public.rpc_trips_list(uuid, boolean)
  to authenticated, service_role;
grant execute on function public.rpc_trips_create(
  uuid,
  text,
  text,
  timestamptz,
  timestamptz,
  text,
  text
) to authenticated, service_role;
grant execute on function public.rpc_trips_update(
  uuid,
  uuid,
  text,
  text,
  timestamptz,
  timestamptz,
  text,
  text
) to authenticated, service_role;
grant execute on function public.rpc_trips_archive_toggle(uuid, uuid, boolean)
  to authenticated, service_role;
grant execute on function public.rpc_trips_delete(uuid, uuid)
  to authenticated, service_role;
grant execute on function public.rpc_trips_set_active(uuid, uuid)
  to authenticated, service_role;
grant execute on function public.rpc_trips_join_by_code(uuid, text)
  to authenticated, service_role;
grant execute on function public.rpc_trips_leave(uuid, uuid)
  to authenticated, service_role;
grant execute on function public.rpc_trip_members(uuid, uuid)
  to authenticated, service_role;
