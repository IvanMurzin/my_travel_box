# FEAT-0005 — Trips (Create/Join/List/Active/Archive/Delete/Settings/Invite/Members/Leave)

## TL;DR

Реализовать полный жизненный цикл путешествий:

* создать путешествие (name, base currency, dates?, description?, timezone)
* join по коду (ввод кода)
* список путешествий (карточки с total spent, long-press actions)
* активное путешествие (activeTripId хранится в `profiles.active_trip_id`)
* архивировать/разархивировать, удалить
* настройки путешествия (редактирование)
* invite: показать код + копировать
* участники: список + кнопка “Покинуть”
* Current tab:

  * если нет путешествий/active → empty state с 2 CTA (create/join)
  * если есть active → открываем `TRIP_VIEW`

Trips API и totals должны быть быстрыми: список trips возвращает **totalSpent** и **currencyCode** для карточек, чтобы клиент не считал сам.

---

## Dependencies

* FEAT-0001 DS
* FEAT-0002 Foundation (SupabaseService/envelope/DI/routing/shell placeholders)
* FEAT-0003 Auth+Profile (profiles + me)
* FEAT-0004 Meta (currencies/categories)

---

## Scope

### In

**Backend**

* migrations: `trips`, `trip_members`
* invite_code generation
* RPC: trips CRUD + membership checks + totals aggregation
* Edge Functions: `trips_*` + `trip_members`
* totals: возвращаются в `trips_list` и `trip_get` (чтобы карточки и header были быстрыми)

**Client**

* Trips list page + toggle “Показать архивные”
* Current tab page: empty state / active trip redirect
* Trip view shell: header total + кнопка add tx (пока может быть заглушка до FEAT-0006) + tabs (Transactions/Analytics, пока заглушки)
* Trip settings page (edit trip)
* Trip invite/members page (code copy + list + leave)
* join/create entry points: Current empty, Profile, Trips list
* Long press menus: trip actions

### Out

* Transactions CRUD (FEAT-0006)
* Analytics screen real (FEAT-0007) — здесь только заглушка таба
* Deep link join

---

## Hard Constraints

* Не добавлять зависимости.
* Без комментариев.
* Без widget-функций.
* UI только DS* и DSTokens.
* Клиент не ходит в таблицы/RPC — только Edge Functions.
* Денежные значения: client Decimal, API string.

---

## Backend Spec

### 1) Migrations

#### A) `trips`

Файл: `backend/supabase/migrations/<ts>_trips.sql`

Поля:

* `id uuid primary key default gen_random_uuid()`
* `name text not null`
* `base_currency_code text not null` (FK не обязателен в MVP)
* `starts_at timestamptz null`
* `ends_at timestamptz null`
* `description text null`
* `timezone text not null` (IANA)
* `invite_code text not null unique`
* `created_by uuid not null references profiles(id)`
* `is_archived boolean not null default false`
* `created_at timestamptz not null default now()`
* `updated_at timestamptz not null default now()`

Индексы:

* `(created_by)`
* `(is_archived)`
* `(invite_code)` unique already

Invite code:

* генерируется сервером (RPC) как 8–10 символов `A-Z0-9`, без похожих `0/O`, `1/I` (детерминизм не нужен, нужна уникальность)
* при коллизии — перегенерить

#### B) `trip_members`

Файл: `backend/supabase/migrations/<ts>_trip_members.sql`

Поля:

* `trip_id uuid not null references trips(id) on delete cascade`
* `user_id uuid not null references profiles(id)`
* `joined_at timestamptz not null default now()`
  PK/unique:
* `primary key (trip_id, user_id)`

Индекс:

* `(user_id)` для списка “мои поездки”

---

### 2) RPC (SQL)

Файл: `backend/supabase/migrations/<ts>_trips_rpc.sql`

#### Общие правила

* Все RPC принимают `p_user_id uuid` и внутри проверяют:

  * профиль не deleted (`profiles.is_deleted=false`) иначе ошибка `forbidden`
* Membership-check:

  * для операций над trip: `exists trip_members(trip_id, user_id)`
  * кроме `trips_create` и `trips_join_by_code` (там создаём membership)

#### Money/totals

Для totals используем таблицу `transactions` (которая появится в FEAT-0006).
Но FEAT-0005 должен быть готов до транзакций, значит:

* totals можно вернуть как `"0"` до появления `transactions`, но контракт уже фиксируем.
* после FEAT-0006 totals автоматически заработают.

Рекомендуемый контракт totals:

* `total_spent: text` (string decimal)
* `total_currency_code: text` = `base_currency_code`

#### `rpc_trips_list(p_user_id uuid, p_include_archived boolean) returns jsonb`

Возвращает список путешествий, где user член:

* join trips ← trip_members
* фильтр по `is_archived` если include_archived=false
* сортировка:

  * active trip first (если совпадает с profiles.active_trip_id)
  * затем `updated_at desc`

Response:

```json
{
  "items": [
    {
      "id":"uuid",
      "name":"string",
      "base_currency_code":"USD",
      "starts_at":null,
      "ends_at":null,
      "description":null,
      "timezone":"Europe/Berlin",
      "invite_code":"ABCD1234",
      "created_by":"uuid",
      "is_archived":false,
      "total_spent":"0",
      "total_currency_code":"USD",
      "members_count":1,
      "updated_at":"..."
    }
  ],
  "active_trip_id":"uuid|null"
}
```

#### `rpc_trips_create(p_user_id uuid, p_name text, p_base_currency_code text, p_starts_at timestamptz, p_ends_at timestamptz, p_description text, p_timezone text) returns jsonb`

* Создаёт trip, добавляет membership (создатель)
* Если у профиля `active_trip_id is null` → установить новый trip активным
* Всегда возвращает объект trip (как в list item) + `active_trip_id`

#### `rpc_trips_update(p_user_id uuid, p_trip_id uuid, p_name text, p_base_currency_code text, p_starts_at timestamptz, p_ends_at timestamptz, p_description text, p_timezone text) returns jsonb`

* Требует membership
* Обновляет переданные поля (null = не менять)
* Возвращает trip object

#### `rpc_trips_archive_toggle(p_user_id uuid, p_trip_id uuid, p_is_archived boolean) returns jsonb`

* Требует membership
* Меняет `is_archived`
* Если архивируем active trip:

  * `profiles.active_trip_id = null`
* Возвращает `{ ok:true, active_trip_id:<uuid|null> }`

#### `rpc_trips_delete(p_user_id uuid, p_trip_id uuid) returns jsonb`

* Требует membership
* Physical delete trip (cascade members/transactions)
* Если удалили active trip → `profiles.active_trip_id=null`
* Возвращает `{ ok:true, active_trip_id:<uuid|null> }`

#### `rpc_trips_set_active(p_user_id uuid, p_trip_id uuid) returns jsonb`

* Требует membership
* `profiles.active_trip_id = p_trip_id`
* Возвращает `{ ok:true, active_trip_id:"uuid" }`

#### `rpc_trips_join_by_code(p_user_id uuid, p_invite_code text) returns jsonb`

* Находит trip по invite_code
* Вставляет membership (если уже есть — no-op)
* `profiles.active_trip_id = trip_id`
* Возвращает trip object + active_trip_id

#### `rpc_trips_leave(p_user_id uuid, p_trip_id uuid) returns jsonb`

* Удаляет membership
* Если уходящий был последним участником → trip удаляется (чтобы не оставлять мусор)
* Если уходящий был active → `profiles.active_trip_id=null`
* Возвращает `{ ok:true, active_trip_id:<uuid|null>, trip_deleted:<bool> }`

#### `rpc_trip_members(p_user_id uuid, p_trip_id uuid) returns jsonb`

* Требует membership
* Возвращает:

```json
{ "items":[ { "user_id":"uuid", "name":"string", "is_creator":true|false } ] }
```

---

### 3) Edge Functions

Все функции: verify_jwt=false, auth внутри через `requireUser(req)`, envelope.

Имена и файлы:

* `backend/supabase/functions/trips_list/index.ts` → RPC `rpc_trips_list`
* `backend/supabase/functions/trips_create/index.ts` → RPC `rpc_trips_create`
* `backend/supabase/functions/trips_update/index.ts` → RPC `rpc_trips_update`
* `backend/supabase/functions/trips_archive_toggle/index.ts` → RPC `rpc_trips_archive_toggle`
* `backend/supabase/functions/trips_delete/index.ts` → RPC `rpc_trips_delete`
* `backend/supabase/functions/trips_set_active/index.ts` → RPC `rpc_trips_set_active`
* `backend/supabase/functions/trips_join_by_code/index.ts` → RPC `rpc_trips_join_by_code`
* `backend/supabase/functions/trips_leave/index.ts` → RPC `rpc_trips_leave`
* `backend/supabase/functions/trip_members/index.ts` → RPC `rpc_trip_members`

Request/Response:

* Все request body — JSON.
* Все response — envelope.

Валидации (edge):

* `name`: trim, 1..64
* `base_currency_code`: 3 letters
* `timezone`: non-empty string
* `invite_code`: trim, upper, length 6..12

---

## Client Spec

### 1) Domain (`trips`)

Папки:

* `lib/domain/trips/entity/`
* `lib/domain/trips/repository/`

Entities:

* `trip_entity.dart`:

  * `id: String`
  * `name: String`
  * `baseCurrencyCode: String`
  * `startsAt: DateTime?`
  * `endsAt: DateTime?`
  * `description: String?`
  * `timezone: String`
  * `inviteCode: String`
  * `createdBy: String`
  * `isArchived: bool`
  * `totalSpent: Decimal`
  * `totalCurrencyCode: String`
  * `membersCount: int`
  * `updatedAt: DateTime`

* `trip_member_entity.dart`:

  * `userId: String`
  * `name: String`
  * `isCreator: bool`

Repo contract `i_trips_repository.dart`:

* `Future<Result<List<TripEntity>>> list({required bool includeArchived})`
* `Future<Result<TripEntity>> create(CreateTripInput input)`
* `Future<Result<TripEntity>> update(UpdateTripInput input)`
* `Future<Result<void>> archiveToggle({required String tripId, required bool isArchived})`
* `Future<Result<void>> delete({required String tripId})`
* `Future<Result<void>> setActive({required String tripId})`
* `Future<Result<TripEntity>> joinByCode({required String code})`
* `Future<Result<void>> leave({required String tripId})`
* `Future<Result<List<TripMemberEntity>>> members({required String tripId})`

Inputs (domain):

* `create_trip_input.dart`
* `update_trip_input.dart`

### 2) Data (`trips`)

DTOs (freezed+json) + mappers Decimal from string:

* `trip_dto.dart` (total_spent string)
* `trip_member_dto.dart`

Repo `TripsRepository` вызывает edge functions через `SupabaseService`:

* `trips_list` etc.

### 3) Presentation

#### A) Trips list

Файлы:

* `lib/presentation/trips/page/trips_list_page.dart`
* `lib/presentation/trips/bloc/trips_list_cubit.dart`
* `lib/presentation/trips/bloc/trips_list_state.dart`
* `lib/presentation/trips/widget/trip_card.dart`
* `lib/presentation/trips/widget/trips_archive_toggle.dart`
* `lib/presentation/trips/widget/trip_context_sheet.dart`

UI:

* `DSScaffold` + `DSAppBar(title="Мои путешествия")`
* Toggle: “Показать архивные” (DSChip/DSSelect)
* Список карточек (DSCard + DSListItem):

  * title: trip.name
  * subtitle: dates if set
  * trailing: totalSpent + currencyCode
  * badge/marker: если trip активный (из profile.activeTripId)
* Long press on card → `TripContextSheet` (DSBottomSheet):

  * Open
  * Make active
  * Archive/Unarchive
  * Delete (confirm dialog)

#### B) Current tab

Файлы:

* `lib/presentation/current/page/current_page.dart`
* `lib/presentation/current/bloc/current_cubit.dart`
* `lib/presentation/current/bloc/current_state.dart`

Поведение:

* Если activeTripId null или список trips пуст → Empty state (2 CTA):

  * Create trip
  * Join by code
* Если activeTripId есть → открыть `TripPage(tripId=activeTripId)` (можно через routing или прямо вкладкой)

#### C) Create / Join entry points

Bottom sheets:

* `lib/presentation/trips/widget/create_trip_sheet.dart`
* `lib/presentation/trips/widget/join_trip_sheet.dart`

CreateTripSheet:

* name
* base currency select → CurrencyPickerSheet (из FEAT-0004)
* dates optional (range picker)
* description optional
* timezone берём из `DateTime.now().timeZoneName` или лучше `flutter_native_timezone` нельзя (dep), значит:

  * simplest: использовать `DateTime.now().timeZoneOffset` нельзя для IANA
  * поэтому берём timezone из профиля/платформы?
    Решение MVP без deps: отправляем строку `"local"` + offset `+02:00` в отдельном поле нельзя (контракт уже в PRD).
    Чтобы не добавлять deps: используем `Platform.localeName`? не timezone.
    Поэтому фиксируем простое: **timezone = "UTC"** на MVP, и группировку по месяцам на клиенте делаем по локальному времени устройства.
    (Ты просил “самое простое решение выбери” — это оно без зависимостей.)

JoinTripSheet:

* code input
* submit

#### D) Trip view (просмотр путешествия)

Файлы:

* `lib/presentation/trips/page/trip_page.dart`
* `lib/presentation/trips/bloc/trip_cubit.dart`
* `lib/presentation/trips/bloc/trip_state.dart`
* `lib/presentation/trips/widget/trip_header.dart`
* `lib/presentation/trips/widget/trip_tabs.dart`

UI:

* AppBar: title trip.name, actions:

  * settings → `TripSettingsPage`
  * invite/members → `TripInvitePage`
* Header: totalSpent (Decimal) + currency
* Button “Добавить транзакцию” (пока открывает заглушку sheet “Coming in FEAT-0006”)
* Tabs: Transactions / Analytics (контент заглушка)

#### E) Settings

* `lib/presentation/trips/page/trip_settings_page.dart`
* редактирование полей, save без “unsaved changes confirm”
* currency select через CurrencyPickerSheet

#### F) Invite/Members

* `lib/presentation/trips/page/trip_invite_page.dart`
* код + copy (Clipboard API)
* список участников
* кнопка “Покинуть путешествие” (confirm dialog)

---

## Contracts (Edge API)

### `trips_list`

Request:

```json
{ "includeArchived": false }
```

Response: envelope `{ data: { items: [...], active_trip_id: "uuid|null" } }`

### `trips_create`

Request:

```json
{
  "name":"Rome 2026",
  "baseCurrencyCode":"USD",
  "startsAt":null,
  "endsAt":null,
  "description":null,
  "timezone":"UTC"
}
```

### `trips_join_by_code`

Request:

```json
{ "code":"ABCD1234" }
```

Other endpoints similar to RPC names.

---

## Acceptance Criteria (DoD)

1. Пользователь может:

   * создать путешествие → оно становится active → открывается trip view
   * присоединиться по коду → становится active → открывается trip view
2. Trips list:

   * показывает карточки с totals (пока могут быть "0" до FEAT-0006)
   * есть toggle “показать архивные”
   * long press меню работает: open/make active/archive/delete
3. Current tab:

   * без active trip → empty state с 2 CTA
   * с active trip → открывает trip view
4. Settings:

   * редактирование name/currency/dates/description сохраняется и отражается в UI
5. Invite/Members:

   * показывает код
   * copy работает
   * список участников отображается
   * leave работает и корректно сбрасывает activeTripId если нужно
6. Backend:

   * все edge functions требуют auth внутри, verify_jwt=false
   * membership-check реализован в RPC
7. Никаких новых зависимостей.
8. DS правила соблюдены.

---

## Testing Plan (smoke)

* Создать trip → увидеть в Trips list и в Current
* Join by code (вторым юзером) → members_count увеличился
* Сделать другой trip active → Current переключился
* Archive active trip → active сбросился → Current empty если больше нет
* Leave trip → исчез из списка; если последний — trip удалился

---

## Deployment Notes

* В Supabase Dashboard ничего дополнительного кроме обычного deploy не требуется.
* После FEAT-0006 totals в trips_list начнут отражать реальные суммы автоматически.
