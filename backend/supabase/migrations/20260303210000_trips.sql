create table if not exists public.trips (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  base_currency_code text not null,
  starts_at timestamptz null,
  ends_at timestamptz null,
  description text null,
  timezone text not null,
  invite_code text not null unique,
  created_by uuid not null references public.profiles(id),
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists trips_created_by_idx on public.trips (created_by);
create index if not exists trips_is_archived_idx on public.trips (is_archived);

create unique index if not exists trips_invite_code_uidx on public.trips (invite_code);

drop trigger if exists trips_set_updated_at on public.trips;

create trigger trips_set_updated_at
before update on public.trips
for each row
execute function public.set_updated_at();

create or replace function public.generate_trip_invite_code()
returns text
language plpgsql
set search_path = public
as $$
declare
  v_alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  v_code text;
  v_attempt int := 0;
  v_index int;
begin
  loop
    v_code := '';

    for v_index in 1..8 loop
      v_code := v_code || substr(v_alphabet, 1 + floor(random() * length(v_alphabet))::int, 1);
    end loop;

    exit when not exists (
      select 1
      from public.trips t
      where t.invite_code = v_code
    );

    v_attempt := v_attempt + 1;
    if v_attempt > 50 then
      raise exception 'Failed to generate invite code';
    end if;
  end loop;

  return v_code;
end;
$$;
