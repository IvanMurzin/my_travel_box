create table if not exists public.categories (
  id int primary key,
  title text not null,
  sort_order int not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists categories_set_updated_at on public.categories;

create trigger categories_set_updated_at
before update on public.categories
for each row
execute function public.set_updated_at();

insert into public.categories (id, title, sort_order, is_active)
values
  (1, 'Проживание', 10, true),
  (2, 'Еда (кафе/рестораны)', 20, true),
  (3, 'Еда (супермаркет/продукты)', 30, true),
  (4, 'Транспорт (городской)', 40, true),
  (5, 'Транспорт (такси/райдшеринг)', 50, true),
  (6, 'Транспорт (межгород/поезда/автобусы)', 60, true),
  (7, 'Авиабилеты', 70, true),
  (8, 'Топливо / аренда авто', 80, true),
  (9, 'Связь / интернет / SIM', 90, true),
  (10, 'Развлечения', 100, true),
  (11, 'Экскурсии / туры', 110, true),
  (12, 'Музеи / культурные места', 120, true),
  (13, 'Шоппинг (одежда/вещи)', 130, true),
  (14, 'Сувениры / подарки', 140, true),
  (15, 'Здоровье / аптека', 150, true),
  (16, 'Страховка', 160, true),
  (17, 'Визы / сборы / документы', 170, true),
  (18, 'Комиссии / банкоматы / обмен валют', 180, true),
  (19, 'Подписки / сервисы', 190, true),
  (20, 'Другое', 200, true)
on conflict (id) do update
set
  title = excluded.title,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active,
  updated_at = now();
