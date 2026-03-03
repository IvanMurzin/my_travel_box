# FEAT-0006 — Transactions (CRUD + Cursor Pagination + Month Grouping + Totals refresh)

## TL;DR

Реализовать транзакции “по взрослому”:

* CRUD транзакций через **Edge Functions → RPC**
* `tx_list` с **cursor pagination** для infinite scroll
* UI: **bottom sheet add/edit**, контекстное меню delete, группировка списка **по месяцам**
* После create/update/delete сервер возвращает **обновлённый totalSpent** для путешествия (в валюте trip), чтобы UI обновлялся мгновенно
* Все суммы на клиенте `Decimal`, на API **строки**, в БД **numeric + string**

---

## Dependencies

* FEAT-0001 DS (DS* компоненты)
* FEAT-0002 Foundation (SupabaseService + envelope + Failure mapping)
* FEAT-0003 Auth (profiles + requireUser)
* FEAT-0004 Meta (currencies + categories + пикеры)
* FEAT-0005 Trips (trip_members, trip view shell, members list + author picker)

---

## Scope

### In

**Backend**

* migrations: `transactions` (+ индексы)
* RPC:

  * `rpc_tx_list` (cursor pagination)
  * `rpc_tx_create`
  * `rpc_tx_update`
  * `rpc_tx_delete`
  * `rpc_trip_total_spent` (helper)
* Edge Functions:

  * `tx_list`
  * `tx_create`
  * `tx_update`
  * `tx_delete`
* Обновить RPC/функции Trips (из FEAT-0005), чтобы `total_spent` теперь считался реально из `transactions`

**Client**

* feature `transactions` (domain/data/presentation)
* `TxListCubit` с infinite scroll (cursor)
* bottom sheets add/edit + context menu delete
* month grouping в UI
* интеграция с trip header total:

  * **без cubit-в-cubit**: обновление TripCubit через `BlocListener` в UI

### Out

* аналитика (это FEAT-0007)
* split bill / доли (нет)
* локальный кеш транзакций (нет)

---

## Hard Constraints

* Не добавлять dependencies.
* Без комментариев.
* Без widget-функций.
* UI только DS* и DSTokens.
* Клиент не вызывает RPC/таблицы напрямую — только Edge Functions.
* Деньги:

  * Flutter: `Decimal`
  * Edge API: `string`
  * DB: `numeric` + `text` (наружу всегда text)

---

## Key Decisions (фиксируем)

1. **Список транзакций** показывает **оригинальную сумму и валюту** (amount + currency_code).
2. **Total spent** путешествия считается на сервере в валюте путешествия по текущим курсам (MVP принцип) и приходит как string.
3. **Группировка по месяцам** в UI — по `occurred_at.toLocal()` (самое простое без новых зависимостей).

---

# Backend Spec

## 1) Migration: `transactions`

Файл: `backend/supabase/migrations/<ts>_transactions.sql`

Таблица `transactions`:

* `id uuid primary key default gen_random_uuid()`
* `trip_id uuid not null references trips(id) on delete cascade`
* `title text not null`
* `amount_str text not null`
* `amount_num numeric not null`
* `currency_code text not null references currencies(code)`
* `occurred_at timestamptz not null`
* `category_id int not null references categories(id)`
* `description text null`
* `author_user_id uuid null references profiles(id)`
* `is_shared boolean not null default false`
* `created_by uuid not null references profiles(id)`
* `created_at timestamptz not null default now()`
* `updated_at timestamptz not null default now()`

Правила консистентности:

* `amount_num = amount_str::numeric` (обеспечить в RPC insert/update; можно добавить CHECK, но достаточно контролировать в RPC)
* Если `is_shared = true` → `author_user_id is null`

Индексы:

* `create index on transactions(trip_id, occurred_at desc, id desc)`
* `create index on transactions(trip_id, category_id, occurred_at desc)`
* `create index on transactions(trip_id, created_by, occurred_at desc)`

## 2) RPC

Файл: `backend/supabase/migrations/<ts>_transactions_rpc.sql`

### Общие правила

* Все RPC принимают `p_user_id uuid`
* Перед любыми действиями: membership-check

  * `exists (select 1 from trip_members where trip_id = p_trip_id and user_id = p_user_id)`
  * иначе ошибка `forbidden`

### Helper: `rpc_trip_total_spent(p_user_id uuid, p_trip_id uuid) returns jsonb`

Возвращает total spent в валюте trip:

```json
{ "total_spent": "123.45", "currency_code": "USD" }
```

Формула (MVP, по текущим курсам):

* для каждой транзакции:

  * `amount_usd = amount_num * txCurrency.usd_rate_num`
* `total_usd = sum(amount_usd)`
* `total_trip = total_usd / tripCurrency.usd_rate_num`
* вернуть `total_trip::text` (string) и `trip.base_currency_code`

Где:

* `txCurrency` = `currencies` по `transactions.currency_code`
* `tripCurrency` = `currencies` по `trips.base_currency_code`

### List: `rpc_tx_list`

Сигнатура:

* `rpc_tx_list(p_user_id uuid, p_trip_id uuid, p_limit int, p_cursor_occurred_at timestamptz, p_cursor_id uuid) returns jsonb`

Поведение:

* сортировка: `occurred_at desc, id desc`
* если cursor null → первая страница
* если cursor задан:

  * выбрать записи “строго после” cursor в этом порядке:
  * `(occurred_at < cursor_occurred_at) OR (occurred_at = cursor_occurred_at AND id < cursor_id)`

Возврат:

```json
{
  "items": [
    {
      "id":"uuid",
      "trip_id":"uuid",
      "title":"Coffee",
      "amount":"12.50",
      "currency_code":"EUR",
      "occurred_at":"2026-03-03T12:00:00Z",
      "category_id":2,
      "description":null,
      "author_user_id":"uuid|null",
      "is_shared":false,
      "created_by":"uuid",
      "created_at":"...",
      "updated_at":"..."
    }
  ],
  "next_cursor_occurred_at":"2026-02-01T10:00:00Z|null",
  "next_cursor_id":"uuid|null"
}
```

### Create: `rpc_tx_create`

Сигнатура:

* `rpc_tx_create(p_user_id uuid, p_trip_id uuid, p_title text, p_amount_str text, p_currency_code text, p_occurred_at timestamptz, p_category_id int, p_description text, p_author_user_id uuid, p_is_shared boolean) returns jsonb`

Поведение:

* валидации:

  * title trim 1..64
  * amount_str — decimal string, > 0
  * currency_code существует в currencies
  * category_id существует и активна
  * если is_shared=true → author_user_id=null
* insert с:

  * `amount_str = p_amount_str`
  * `amount_num = p_amount_str::numeric`
  * `created_by = p_user_id`
* вернуть:

```json
{
  "transaction": { ...same shape as list item... },
  "trip_total": { "total_spent":"...", "currency_code":"..." }
}
```

`trip_total` берём из `rpc_trip_total_spent`.

### Update: `rpc_tx_update`

Сигнатура:

* `rpc_tx_update(p_user_id uuid, p_trip_id uuid, p_tx_id uuid, p_title text, p_amount_str text, p_currency_code text, p_occurred_at timestamptz, p_category_id int, p_description text, p_author_user_id uuid, p_is_shared boolean) returns jsonb`

Поведение:

* membership-check
* update полей (все обязательные поля приходят полностью, без partial update)
* `amount_num = p_amount_str::numeric`
* вернуть `{ transaction, trip_total }`

### Delete: `rpc_tx_delete`

Сигнатура:

* `rpc_tx_delete(p_user_id uuid, p_trip_id uuid, p_tx_id uuid) returns jsonb`

Поведение:

* membership-check
* delete row
* вернуть `{ ok:true, trip_total }`

## 3) Cursor encoding (Edge layer, opaque)

Cursor наружу — **строка**, клиент не парсит.
Формат: base64url(JSON):

```json
{ "occurredAt": "2026-03-03T12:00:00Z", "id":"uuid" }
```

* `tx_list` принимает `cursor` (string|null)
* Edge function декодит → передаёт в RPC `cursor_occurred_at` и `cursor_id`
* Из RPC получает `next_cursor_occurred_at/id` → энкодит в cursor string или null

## 4) Edge Functions

Файлы:

* `backend/supabase/functions/tx_list/index.ts`
* `backend/supabase/functions/tx_create/index.ts`
* `backend/supabase/functions/tx_update/index.ts`
* `backend/supabase/functions/tx_delete/index.ts`

Общие правила:

* verify_jwt=false, auth внутри через `requireUser(req)`
* envelope `{ data, error, meta }`
* валидации на входе (edge), затем RPC

### `tx_list`

Request:

```json
{ "tripId":"uuid", "limit": 30, "cursor": "string|null" }
```

Response:

* `data.items = [...]`
* `meta.nextCursor = "string|null"`

### `tx_create`

Request:

```json
{
  "tripId":"uuid",
  "title":"Coffee",
  "amount":"12.50",
  "currencyCode":"EUR",
  "occurredAt":"2026-03-03T12:00:00+01:00",
  "categoryId":2,
  "description":null,
  "authorUserId":"uuid|null",
  "isShared":false
}
```

Response:

* `data.transaction = {...}`
* `data.tripTotal = { total_spent:"...", currency_code:"..." }`

### `tx_update`

Request: как create + `txId`
Response: `{ transaction, tripTotal }`

### `tx_delete`

Request:

```json
{ "tripId":"uuid", "txId":"uuid" }
```

Response:

* `data.ok = true`
* `data.tripTotal = {...}`

## 5) Update Trips totals (из FEAT-0005)

Обновить `rpc_trips_list`, `rpc_trips_create`, `rpc_trips_update`, `rpc_trips_join_by_code` так, чтобы:

* `total_spent` и `total_currency_code` теперь вычислялись через `rpc_trip_total_spent`
* До транзакций это было "0", теперь должно стать реальным числом

---

# Client Spec (Flutter)

## 1) Domain (`transactions`)

Папки:

* `lib/domain/transactions/entity/`
* `lib/domain/transactions/repository/`

### Entity: `transaction_entity.dart`

* `id: String`
* `tripId: String`
* `title: String`
* `amount: Decimal`
* `currencyCode: String`
* `occurredAt: DateTime`
* `categoryId: int`
* `description: String?`
* `authorUserId: String?`
* `isShared: bool`
* `createdBy: String`
* `createdAt: DateTime`
* `updatedAt: DateTime`

### Repo contract: `i_transactions_repository.dart`

* `Future<Result<PagedTransactions>> list({required String tripId, required int limit, String? cursor})`
* `Future<Result<TxMutationResult>> create(CreateTxInput input)`
* `Future<Result<TxMutationResult>> update(UpdateTxInput input)`
* `Future<Result<TripTotal>> delete({required String tripId, required String txId})`

Value types:

* `paged_transactions.dart`

  * `items: List<TransactionEntity>`
  * `nextCursor: String?`
* `trip_total.dart`

  * `totalSpent: Decimal`
  * `currencyCode: String`
* `tx_mutation_result.dart`

  * `transaction: TransactionEntity`
  * `tripTotal: TripTotal`

Inputs:

* `create_tx_input.dart`
* `update_tx_input.dart`

## 2) Data (`transactions`)

Папки:

* `lib/data/transactions/dto/`
* `lib/data/transactions/mapper/`
* `lib/data/transactions/repository/`

DTO:

* `transaction_dto.dart` (freezed+json) — amount string, occurred_at string
* `trip_total_dto.dart`
* `tx_list_response_dto.dart` (items)
* `tx_mutation_response_dto.dart` (transaction + trip_total)

Mapper:

* `TransactionMapper.toEntity` → `Decimal.parse(dto.amount)`
* `TripTotalMapper.toEntity` → Decimal
* `occurredAt` parse ISO8601

Repository:

* вызывает edge functions:

  * `tx_list`, `tx_create`, `tx_update`, `tx_delete`
* забирает `meta.nextCursor` из envelope

Обновить `lib/core/api/supabase_functions.dart`:

* добавить имена: `tx_list`, `tx_create`, `tx_update`, `tx_delete`

## 3) Presentation (`transactions`)

### A) Tx list in Trip tab

Файлы:

* `lib/presentation/transactions/bloc/tx_list_cubit.dart`
* `lib/presentation/transactions/bloc/tx_list_state.dart`
* `lib/presentation/transactions/widget/tx_month_section.dart`
* `lib/presentation/transactions/widget/tx_list_item.dart`
* `lib/presentation/transactions/widget/tx_context_sheet.dart`

State (freezed) должен иметь:

* `status`: loading | success | empty | error
* `items: List<TransactionEntity>`
* `nextCursor: String?`
* `isLoadingMore: bool`
* `loadMoreError: String?`
* `tripTotal: TripTotal?` (последнее полученное с сервера после mutation)

Поведение:

* initial load: `list(tripId, limit=30, cursor=null)`
* infinite scroll: когда дошли до низа и `nextCursor != null` и `!isLoadingMore` → loadMore
* ошибки:

  * initial error → full error state
  * loadMore error → показать inline retry снизу

### B) Month grouping

UI группирует `items` по `occurredAt.toLocal()`:

* ключ: `YYYY-MM`
* заголовок секции: `March 2026` (локаль из профиля/системы)

### C) Add/Edit bottom sheets

Файлы:

* `lib/presentation/transactions/widget/add_tx_sheet.dart`
* `lib/presentation/transactions/widget/edit_tx_sheet.dart`
* `lib/presentation/transactions/widget/author_picker_sheet.dart` (или reuse trip_members)

UI только DS:

* `DSBottomSheet`
* `DSTextField` (title, amount, description)
* `DSSelectField` для:

  * currency → `CurrencyPickerSheet` (FEAT-0004)
  * category → `CategoryPickerSheet` (FEAT-0004)
  * author → `AuthorPickerSheet` (участники + “Совместно”)

Правила полей:

* category обязательна
* amount обязательна (decimal)
* date default now, picker для изменения
* author default current user; “Совместно” = `isShared=true, authorUserId=null`

### D) Контекстное меню транзакции

Trigger: long press (как ты хотел)

* открыть `TxContextSheet`:

  * Edit → `EditTxSheet`
  * Delete → confirm dialog → delete

### E) Синхронизация totals без cubit-в-cubit

Запрещено дергать cubit из cubit. Поэтому:

* `TripPage` (или widget, где живёт TripCubit) добавляет:

  * `BlocListener<TxListCubit, TxListState>`
  * если `state.tripTotal != null` → вызвать метод TripCubit `setTotalSpent(state.tripTotal!)` (или `reloadTripSummary()`)

Это считается UI-level coordination и соответствует твоему правилу.

### F) Optimistic update

Поведение по мутациям (как ты выбрал):

* create:

  * после успешного ответа сервера вставить транзакцию в начало списка
  * обновить `tripTotal` из ответа
* update:

  * заменить элемент в списке
  * обновить `tripTotal`
* delete:

  * удалить элемент
  * обновить `tripTotal`

При ошибке:

* показать `DSSnackbar` + не менять список

---

# API Contracts Summary

## `tx_list`

Request:

```json
{ "tripId":"...", "limit":30, "cursor":null }
```

Response:

```json
{
  "data": { "items":[ ... ] },
  "error": null,
  "meta": { "nextCursor": "..." }
}
```

## `tx_create` / `tx_update`

Response:

```json
{
  "data": {
    "transaction": { ... },
    "tripTotal": { "total_spent":"123.45", "currency_code":"USD" }
  },
  "error": null,
  "meta": {}
}
```

## `tx_delete`

Response:

```json
{
  "data": {
    "ok": true,
    "tripTotal": { "total_spent":"120.00", "currency_code":"USD" }
  }
}
```

---

# Acceptance Criteria (DoD)

1. В Trip → Transactions таб:

   * первая страница грузится
   * infinite scroll подгружает страницы через cursor
   * есть loading / empty / error / loadMoreError
2. Add transaction:

   * bottom sheet, все поля работают (currency/category/author pickers)
   * после сохранения транзакция появляется в списке
   * totalSpent в header обновляется сразу (через listener)
3. Edit transaction:

   * изменение полей сохраняется, список и total обновляются
4. Delete transaction:

   * long press → delete → confirm → удалено, total обновлён
5. Backend:

   * membership-check на всех tx RPC
   * tx_list cursor корректен (без дублей/пропусков при stable sort)
   * Trips totals теперь реальные (RPC обновлены)
6. Никаких новых зависимостей.
7. UI строго DS*, без “сырых” стилей.

---

# Testing Plan (smoke)

* Создать trip, добавить 3–5 транзакций в разных валютах и категориях
* Убедиться: totalSpent меняется после каждого add/delete
* Добавить > 40 транзакций → проверить infinite scroll (2 страницы), отсутствие дублей
* Отредактировать транзакцию (amount/category/date) → список обновился, секция месяца при необходимости “переехала”
* Удалить транзакцию → исчезла, total пересчитался
* Второй участник (join) добавляет транзакцию → после reload списка видно

