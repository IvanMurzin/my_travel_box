# FEAT-0007 — Analytics (Server Aggregates + Period Filter + Category Drilldown)

## TL;DR

Сделать аналитику **быстрой** и **не требующей фетча всех транзакций**:

* Бэкенд считает агрегаты **на сервере** (total + breakdown по категориям) в валюте путешествия, по текущим курсам (MVP принцип).
* Клиент показывает:

  * период (пресеты 7д / 30д / Всё / Кастом)
  * total за период
  * распределение по категориям (сумма + %)
  * тап по категории → список транзакций этой категории (cursor pagination) в bottom sheet

---

## Dependencies

* FEAT-0001 DS
* FEAT-0002 Foundation (SupabaseService + envelope)
* FEAT-0003 Auth
* FEAT-0004 Meta (categories + currencies)
* FEAT-0005 Trips (trip view)
* FEAT-0006 Transactions (tx_list + cursor) — **в FEAT-0007 добавляем фильтры в tx_list, см. ниже**

---

## Scope

### In

**Backend**

* RPC `rpc_tx_analytics` (membership-check, range defaulting, group by category)
* Edge function `tx_analytics`
* Расширение `tx_list` (RPC + edge + client) чтобы поддерживать фильтр `categoryId` и диапазон `from/to` (для drilldown)
* Индексы для аналитики (если не добавлены в FEAT-0006)

**Client**

* feature `analytics` (domain/data/presentation)
* Analytics UI в TripView табе
* Period picker (DSChip)
* Category list + простой bar/progress UI (без новых deps)
* Category drilldown sheet (tx list filtered) с infinite scroll

### Out

* Любые сложные графики/библиотеки (никаких новых deps)
* Исторические курсы
* Детализация “кто тратил” (не важно в MVP)

---

## Hard Constraints

* Не добавлять dependencies.
* Без комментариев.
* Без widget-функций.
* UI только DS* и DSTokens.
* Клиент не вызывает RPC/таблицы напрямую — только Edge Functions.
* Деньги:

  * Flutter: `Decimal`
  * API: `string`
  * DB: `numeric + text`

---

# Backend Spec

## 1) RPC: `rpc_tx_analytics`

Файл: `backend/supabase/migrations/<ts>_analytics_rpc.sql`

### Signature

`rpc_tx_analytics(p_user_id uuid, p_trip_id uuid, p_from timestamptz, p_to timestamptz) returns jsonb`

### Membership-check (обязателен)

`exists (select 1 from trip_members where trip_id=p_trip_id and user_id=p_user_id)` иначе `forbidden`.

### Range defaulting (важно для UX)

* Если `p_from is null` → взять `min(occurred_at)` по trip
* Если `p_to is null` → взять `max(occurred_at)` по trip
* Если транзакций нет:

  * вернуть `total_spent="0"`, `items=[]`, `from=null`, `to=null`

### Aggregation (MVP, по текущим курсам)

* `amount_usd = amount_num * txCurrency.usd_rate_num`
* `amount_trip = amount_usd / tripCurrency.usd_rate_num`
* `total_trip = sum(amount_trip)`
* `by_category_trip = sum(amount_trip) group by category_id`

Percent:

* `percent = (category_amount / total_trip) * 100`
* отдаём как string (decimal), округление до 2 знаков на сервере.

### Response shape

```json
{
  "trip_id":"uuid",
  "currency_code":"USD",
  "from":"2026-03-01T00:00:00Z|null",
  "to":"2026-03-31T23:59:59Z|null",
  "total_spent":"1234.56",
  "items":[
    { "category_id": 2, "amount":"250.00", "percent":"20.25" }
  ]
}
```

Сортировка items:

* `amount desc`, затем `category_id asc`

## 2) Edge Function: `tx_analytics`

Путь: `backend/supabase/functions/tx_analytics/index.ts`

### Auth

* verify_jwt=false
* авторизация внутри: `requireUser(req)` обязательно

### Request

```json
{
  "tripId":"uuid",
  "from":"2026-03-01T00:00:00Z|null",
  "to":"2026-03-31T23:59:59Z|null"
}
```

### Response (envelope)

* `data` = RPC json
* `error` null / `{code,message}`
* `meta` можно пустой

## 3) Расширение `tx_list` для drilldown (обязательная часть FEAT-0007)

Чтобы тап по категории показывал транзакции быстро и без фетча всего:

### Изменение Edge API `tx_list`

Request расширяется (все поля опциональны, кроме tripId/limit):

```json
{
  "tripId":"uuid",
  "limit":30,
  "cursor":"string|null",
  "categoryId": 2|null,
  "from":"ISO|null",
  "to":"ISO|null"
}
```

### Изменение RPC `rpc_tx_list`

Сигнатура становится:
`rpc_tx_list(p_user_id uuid, p_trip_id uuid, p_limit int, p_cursor_occurred_at timestamptz, p_cursor_id uuid, p_category_id int, p_from timestamptz, p_to timestamptz) returns jsonb`

Фильтры:

* если `p_category_id is not null` → `category_id = p_category_id`
* если `p_from is not null` → `occurred_at >= p_from`
* если `p_to is not null` → `occurred_at <= p_to`

Cursor логика остаётся прежней.

Edge function `tx_list`:

* декодит cursor
* прокидывает фильтры в RPC
* энкодит nextCursor обратно

## 4) Индексы (если ещё не сделали)

Убедиться, что есть:

* `transactions(trip_id, occurred_at desc, id desc)`
* `transactions(trip_id, category_id, occurred_at desc)` — важно для category drilldown

---

# Client Spec (Flutter)

## 1) Domain: `analytics`

Папки:

* `lib/domain/analytics/entity/`
* `lib/domain/analytics/repository/`

### Entities

`analytics_summary_entity.dart`

* `tripId: String`
* `currencyCode: String`
* `from: DateTime?`
* `to: DateTime?`
* `totalSpent: Decimal`
* `items: List<AnalyticsCategoryItemEntity>`

`analytics_category_item_entity.dart`

* `categoryId: int`
* `amount: Decimal`
* `percent: Decimal`

### Repo contract

`lib/domain/analytics/repository/i_analytics_repository.dart`

* `Future<Result<AnalyticsSummaryEntity>> get({required String tripId, DateTime? from, DateTime? to})`

## 2) Data: `analytics`

Папки:

* `lib/data/analytics/dto/`
* `lib/data/analytics/mapper/`
* `lib/data/analytics/repository/`

DTO:

* `analytics_summary_dto.dart` (freezed+json)
* `analytics_item_dto.dart`

Mapper:

* amount/percent: `Decimal.parse(string)`

Repository:

* вызывает edge function `tx_analytics` через `SupabaseService.call`

Обновить `lib/core/api/supabase_functions.dart`:

* добавить `tx_analytics`

## 3) Presentation: Analytics UI in Trip tab

### A) Cubit

Файлы:

* `lib/presentation/analytics/bloc/analytics_cubit.dart`
* `lib/presentation/analytics/bloc/analytics_state.dart`

State (freezed):

* `status`: loading | success | empty | error
* `tripId: String`
* `preset`: enum `AnalyticsPreset { last7, last30, all, custom }`
* `from: DateTime?`
* `to: DateTime?`
* `summary: AnalyticsSummaryEntity?`
* `errorMessage: String?`

Поведение:

* `loadInitial(tripId)`:

  * вызывает repo.get(tripId, from:null, to:null)
  * сервер возвращает resolved from/to (или null если нет tx)
  * если нет tx → state empty
* `setPreset(preset)`:

  * last7/last30 вычисляет from/to на клиенте относительно `DateTime.now()` и вызывает get
  * all → from/to null
  * custom → ждёт выбора дат, затем get
* При каждом успехе хранит summary.

### B) UI компоненты (DS only)

Файлы:

* `lib/presentation/analytics/widget/analytics_tab.dart`
* `lib/presentation/analytics/widget/analytics_period_chips.dart`
* `lib/presentation/analytics/widget/analytics_category_row.dart`
* `lib/presentation/analytics/widget/analytics_empty_state.dart`

UI:

* Верх: `AnalyticsPeriodChips` (DSChip)

  * 7д, 30д, Всё, Кастом
  * кастом → date range picker (Material стандартный, обёрнутый в DS flow)
* Блок total:

  * DSCard с крупным числом (DSTypography.display)
  * валюта из summary.currencyCode
* Breakdown list:

  * список `AnalyticsCategoryRow`:

    * title: название категории (из MetaCubit categories по categoryId)
    * trailing: amount + percent
    * bar: простая “полоса” (Container) шириной = percent (без новых deps)

Сопоставление categoryId → title:

* через `MetaCubit` (app-scope)
* если category не найдена → показывать `“Категория #<id>”`

### C) Drilldown: transactions by category (bottom sheet)

Тап по `AnalyticsCategoryRow`:

* открывает `CategoryTransactionsSheet` (DSBottomSheet)

Файлы:

* `lib/presentation/analytics/widget/category_transactions_sheet.dart`
* `lib/presentation/analytics/bloc/category_tx_cubit.dart`
* `lib/presentation/analytics/bloc/category_tx_state.dart`

`CategoryTxCubit` использует `ITransactionsRepository.list(...)` с фильтрами:

* tripId
* categoryId
* from/to = текущий диапазон аналитики (если есть)
* limit 30 + cursor infinite scroll

Важно: не ломаем FEAT-0006 API — просто расширяем list входные параметры.

## 4) Изменения в Transactions domain (для фильтров)

Чтобы не плодить отдельный репозиторий, расширяем контракты FEAT-0006:

### Domain change

`ITransactionsRepository.list` получает доп. optional параметры:

* `int? categoryId`
* `DateTime? from`
* `DateTime? to`

### Data change

`tx_list` request дополняется полями `categoryId/from/to` (если не null).

Transactions tab (основной список) вызывает `list(..., categoryId:null, from:null, to:null)` — поведение прежнее.

---

# API Contracts

## `tx_analytics`

Request:

```json
{ "tripId":"...", "from":null, "to":null }
```

Response:

```json
{
  "data":{
    "trip_id":"...",
    "currency_code":"USD",
    "from":"2026-03-01T00:00:00Z",
    "to":"2026-03-31T23:59:59Z",
    "total_spent":"1234.56",
    "items":[{"category_id":2,"amount":"250.00","percent":"20.25"}]
  },
  "error":null,
  "meta":{}
}
```

## `tx_list` (расширенный)

Request:

```json
{ "tripId":"...", "limit":30, "cursor":null, "categoryId":2, "from":"...", "to":"..." }
```

Response: как в FEAT-0006, `meta.nextCursor`.

---

# Acceptance Criteria (DoD)

1. Analytics tab:

   * initial load вызывает `tx_analytics(tripId, null, null)`
   * показывает total + breakdown
   * если нет транзакций → empty state
2. Period picker:

   * 7д/30д/всё/кастом работают, каждый меняет данные
3. Breakdown:

   * суммы/проценты корректно отображаются (Decimal)
   * категории мапятся через MetaCubit
4. Drilldown:

   * тап по категории открывает bottom sheet со списком транзакций этой категории
   * список с infinite scroll (cursor) работает
   * учитывает выбранный период (from/to)
5. Backend:

   * `rpc_tx_analytics` membership-check обязателен
   * `tx_analytics` требует auth внутри
   * `tx_list` поддерживает categoryId/from/to без регрессий
6. Никаких новых зависимостей.
7. UI строго DS*, без “сырых” стилей.

---

# Testing Plan (smoke)

* В trip добавить 10–20 транзакций в 5 категориях
* Открыть Analytics:

  * total совпадает с ожидаемым (примерно; курсы текущие)
  * breakdown сортируется по сумме
* Переключить 7д/30д/всё → числа меняются
* Custom range → числа меняются
* Тап по категории → открыть sheet → листается 2+ страницы без дублей/пропусков
* Сломать сеть → analytics error state + retry работает

