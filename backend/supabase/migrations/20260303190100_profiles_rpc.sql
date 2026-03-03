create or replace function public.rpc_me(p_user_id uuid)
returns json
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_profile public.profiles%rowtype;
  v_email text;
  v_name text;
begin
  select
    u.email,
    coalesce(nullif(trim(u.raw_user_meta_data ->> 'full_name'), ''), 'User')
  into v_email, v_name
  from auth.users u
  where u.id = p_user_id;

  if v_email is null then
    raise exception 'User not found';
  end if;

  insert into public.profiles (id, name)
  values (p_user_id, v_name)
  on conflict (id) do nothing;

  select *
  into v_profile
  from public.profiles p
  where p.id = p_user_id;

  return json_build_object(
    'id', v_profile.id,
    'name', v_profile.name,
    'email', v_email,
    'activeTripId', v_profile.active_trip_id,
    'isDeleted', v_profile.is_deleted
  );
end;
$$;

create or replace function public.rpc_profile_update(
  p_user_id uuid,
  p_name text
)
returns json
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if p_name is not null and (char_length(trim(p_name)) < 1 or char_length(trim(p_name)) > 64) then
    raise exception 'Invalid name';
  end if;

  perform public.rpc_me(p_user_id);

  update public.profiles
  set name = case when p_name is null then name else trim(p_name) end
  where id = p_user_id;

  return public.rpc_me(p_user_id);
end;
$$;

create or replace function public.rpc_account_delete(p_user_id uuid)
returns json
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  perform public.rpc_me(p_user_id);

  update public.profiles
  set
    is_deleted = true,
    name = 'Deleted user',
    active_trip_id = null,
    deleted_at = now()
  where id = p_user_id;

  return json_build_object('ok', true);
end;
$$;

grant execute on function public.rpc_me(uuid) to authenticated, service_role;
grant execute on function public.rpc_profile_update(uuid, text)
  to authenticated, service_role;
grant execute on function public.rpc_account_delete(uuid) to authenticated, service_role;
