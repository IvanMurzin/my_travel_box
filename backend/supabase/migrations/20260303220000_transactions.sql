create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references public.trips(id) on delete cascade,
  title text not null,
  amount_str text not null,
  amount_num numeric not null,
  currency_code text not null references public.currencies(code),
  occurred_at timestamptz not null,
  category_id int not null references public.categories(id),
  description text null,
  author_user_id uuid null references public.profiles(id),
  is_shared boolean not null default false,
  created_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists transactions_trip_occurred_id_idx
  on public.transactions (trip_id, occurred_at desc, id desc);
create index if not exists transactions_trip_category_occurred_idx
  on public.transactions (trip_id, category_id, occurred_at desc);
create index if not exists transactions_trip_created_by_occurred_idx
  on public.transactions (trip_id, created_by, occurred_at desc);

drop trigger if exists transactions_set_updated_at on public.transactions;

create trigger transactions_set_updated_at
before update on public.transactions
for each row
execute function public.set_updated_at();
