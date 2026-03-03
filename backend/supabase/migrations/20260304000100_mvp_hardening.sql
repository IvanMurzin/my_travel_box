do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'profiles_name_len_chk'
      and conrelid = 'public.profiles'::regclass
  ) then
    alter table public.profiles
      add constraint profiles_name_len_chk
      check (char_length(trim(name)) >= 1 and char_length(trim(name)) <= 64);
  end if;
end;
$$;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'trips_name_len_chk'
      and conrelid = 'public.trips'::regclass
  ) then
    alter table public.trips
      add constraint trips_name_len_chk
      check (char_length(trim(name)) >= 1 and char_length(trim(name)) <= 64);
  end if;
end;
$$;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'trips_base_currency_code_chk'
      and conrelid = 'public.trips'::regclass
  ) then
    alter table public.trips
      add constraint trips_base_currency_code_chk
      check (upper(trim(base_currency_code)) ~ '^[A-Z]{3}$');
  end if;
end;
$$;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'trips_invite_code_len_chk'
      and conrelid = 'public.trips'::regclass
  ) then
    alter table public.trips
      add constraint trips_invite_code_len_chk
      check (char_length(trim(invite_code)) between 6 and 12);
  end if;
end;
$$;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'transactions_amount_num_positive_chk'
      and conrelid = 'public.transactions'::regclass
  ) then
    alter table public.transactions
      add constraint transactions_amount_num_positive_chk
      check (amount_num > 0);
  end if;
end;
$$;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'transactions_amount_str_numeric_chk'
      and conrelid = 'public.transactions'::regclass
  ) then
    alter table public.transactions
      add constraint transactions_amount_str_numeric_chk
      check (
        case
          when amount_str ~ '^[0-9]+(\.[0-9]+)?$' then (amount_str::numeric > 0)
          else false
        end
      );
  end if;
end;
$$;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'transactions_shared_author_chk'
      and conrelid = 'public.transactions'::regclass
  ) then
    alter table public.transactions
      add constraint transactions_shared_author_chk
      check ((not is_shared) or author_user_id is null);
  end if;
end;
$$;

alter table public.trips enable row level security;
alter table public.trip_members enable row level security;
alter table public.transactions enable row level security;

revoke all on table public.trips from anon, authenticated;
revoke all on table public.trip_members from anon, authenticated;
revoke all on table public.transactions from anon, authenticated;

create or replace function public.rpc_account_delete(p_user_id uuid)
returns json
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_trip_id uuid;
begin
  perform public.rpc_me(p_user_id);

  for v_trip_id in
    select tm.trip_id
    from public.trip_members tm
    where tm.user_id = p_user_id
  loop
    perform public.rpc_trips_leave(p_user_id, v_trip_id);
  end loop;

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

grant execute on function public.rpc_account_delete(uuid) to authenticated, service_role;
