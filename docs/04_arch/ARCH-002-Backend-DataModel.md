# ARCH-002 — Backend Data Model (Supabase Postgres)

## 0) Общие соглашения

* В каждой таблице: `id`, `created_at`, `updated_at`.
* Времена: храним как `timestamptz`.
* Суммы и курсы: **точные**, без float.

## 1) Таблицы

### `profiles`

* `id` (uuid, = auth.users.id)
* `name` (text)
* `active_trip_id` (uuid, nullable)
* `theme_mode` (text, nullable) — system/dark/light
* `locale` (text, nullable)

Удаление пользователя:

* профиль остаётся как "deleted user":

  * `name = 'Deleted user'` (или отдельный флаг `is_deleted = true`)
  * auth.user удаляется, но данные для чужих поездок не ломаем.

### `trips`

* `id` uuid
* `name` text
* `base_currency_code` text (например "USD")
* `starts_at` timestamptz nullable
* `ends_at` timestamptz nullable
* `description` text nullable
* `timezone` text (IANA, из девайса)
* `invite_code` text unique
* `created_by` uuid (profiles.id)
* `is_archived` boolean default false

Удаление trip: **physical delete** (каскадно удаляются memberships/transactions).

### `trip_members`

* `trip_id` uuid (FK trips)
* `user_id` uuid (FK profiles)
* `joined_at` timestamptz
* unique(trip_id, user_id)

### `transactions`

* `id` uuid
* `trip_id` uuid
* `title` text
* `amount_str` text  ← вход/выход как string
* `currency_code` text
* `occurred_at` timestamptz
* `category_id` int (или uuid, если хочешь)
* `description` text nullable
* `author_user_id` uuid nullable (если "совместно")
* `is_shared` boolean default false

Важно для аналитики:

* либо держим ещё `amount_num numeric` (generated/derived) для быстрых агрегаций,
* либо в RPC кастим `amount_str::numeric` (чуть дороже, но тоже ок на MVP).
  Рекомендация: хранить `amount_num numeric` для аналитики и индексов, а наружу отдавать string.

Индексы:

* `(trip_id, occurred_at desc, id desc)` для pagination
* `(trip_id, category_id, occurred_at)` для аналитики

### `currencies`

* `code` text PK (USD/EUR…)
* `name` text
* `usd_rate_str` text
* `usd_rate_num` numeric (рекомендовано для вычислений)
* `rank` int
* `updated_at` timestamptz

### `categories`

* `id` int PK
* `title` text
* `sort_order` int
* `is_active` boolean

## 2) RLS

Клиент к таблицам не ходит, но RLS можно включить как страховку.
Реальная защита всё равно через Edge Functions + membership checks.
