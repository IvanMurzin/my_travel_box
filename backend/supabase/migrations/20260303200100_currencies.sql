create table if not exists public.currencies (
  code text primary key,
  name text not null,
  usd_rate_str text not null,
  usd_rate_num numeric not null,
  rank int not null,
  updated_at timestamptz not null default now()
);

create index if not exists currencies_rank_idx on public.currencies (rank asc);
create index if not exists currencies_updated_at_idx on public.currencies (updated_at desc);

drop trigger if exists currencies_set_updated_at on public.currencies;

create trigger currencies_set_updated_at
before update on public.currencies
for each row
execute function public.set_updated_at();
