# FEAT-0004 — Meta (Categories + Currencies) + Rates Refresh (OpenExchangeRates)

## TL;DR

Сделать полностью рабочие “справочники” приложения:

* **Категории** (фиксированный список, обязательны для транзакций): таблица + seed + edge function `getCategories`
* **Валюты + курсы**: таблица `currencies`, обновление через edge function `refresh_rates` (секретом), выдача через `getCurrencies`
* **Клиентский Meta слой**: единый `MetaCubit` (в памяти), который:

  * загружает категории один раз после логина
  * загружает валюты при старте и **рефрешит раз в минуту**
* **Пикеры**: bottom sheet для выбора валюты/категории (поиск + список; валюты сортируются по rank)

Edge Functions используют единый envelope `{ data, error, meta }`, JWT verify на платформе выключен, проверка auth делается внутри функций. Supabase поддерживает per-function `verify_jwt=false` через `supabase/config.toml`. ([Supabase][1])

---

## Dependencies

* FEAT-0001 (DS components в `core_ui`)
* FEAT-0002 (SupabaseService + envelope + shared backend utils)
* FEAT-0003 (Auth + Profile + requireUser(req))

---

## Scope

### In

**Backend**

* migrations: `categories`, `currencies` (+ индексы)
* seed категорий
* RPC:

  * `rpc_get_categories(p_user_id uuid)`
  * `rpc_get_currencies(p_user_id uuid)`
  * `rpc_upsert_currencies(p_secret text, p_rows jsonb)` (или аналог)
* Edge Functions:

  * `getCategories` (auth required)
  * `getCurrencies` (auth required)
  * `refresh_rates` (NO auth, secret required)
* Скрипт `refresh_rates_once.sh` (curl с секретом)

**Client**

* domain/data/presentation для feature `meta`
* `MetaCubit` (categories + currencies; currencies periodic refresh)
* bottom sheets:

  * `CurrencyPickerSheet` (search + rank sort)
  * `CategoryPickerSheet` (search + sort_order)

### Out

* Любая аналитика/конвертация в UI (кроме пикеров)
* Локальный кеш на диск (только в памяти, как ты сказал)
* Исторические курсы

---

## Hard Constraints

* Не добавлять зависимости.
* Без комментариев в коде.
* Без widget-функций (каждый виджет — отдельный class + файл).
* Клиент не обращается к таблицам/RPC напрямую — только Edge Functions.
* Деньги/курсы:

  * Flutter: `Decimal`
  * API: строки
  * DB: точные типы (`numeric`) + строковое поле для отдачи наружу

---

## Data Semantics (важно, чтобы всё считалось одинаково)

### `usd_rate`

В таблице `currencies.usd_rate_*` хранится:

* **USD per 1 unit of currency** (то есть “сколько USD стоит 1 единица валюты”)
* Пример:

  * USD: `usd_rate = 1`
  * Если OpenExchangeRates отдаёт `rates["EUR"] = 0.91` (это “1 USD = 0.91 EUR”), то:

    * `usd_rate(EUR) = 1 / 0.91 = 1.0989…`

OpenExchangeRates `/latest.json` возвращает “conversion rates” относительно USD и `/currencies.json` — названия валют. ([Open Exchange Rates][2])

---

## Backend Spec

### 1) Migrations

#### A) `categories`

Файл: `backend/supabase/migrations/<ts>_categories.sql`

Таблица:

* `id int primary key`
* `title text not null`
* `sort_order int not null`
* `is_active boolean not null default true`
* `created_at timestamptz not null default now()`
* `updated_at timestamptz not null default now()`

Seed (фиксированный список из PRD-002, sort_order = 10,20,30…):

1. Проживание
2. Еда (кафе/рестораны)
3. Еда (супермаркет/продукты)
4. Транспорт (городской)
5. Транспорт (такси/райдшеринг)
6. Транспорт (межгород/поезда/автобусы)
7. Авиабилеты
8. Топливо / аренда авто
9. Связь / интернет / SIM
10. Развлечения
11. Экскурсии / туры
12. Музеи / культурные места
13. Шоппинг (одежда/вещи)
14. Сувениры / подарки
15. Здоровье / аптека
16. Страховка
17. Визы / сборы / документы
18. Комиссии / банкоматы / обмен валют
19. Подписки / сервисы
20. Другое

#### B) `currencies`

Файл: `backend/supabase/migrations/<ts>_currencies.sql`

Таблица:

* `code text primary key` (ISO 4217)
* `name text not null`
* `usd_rate_str text not null`
* `usd_rate_num numeric not null`
* `rank int not null`
* `updated_at timestamptz not null default now()`

Индексы:

* `rank asc`
* `updated_at desc`

> `usd_rate_str` нужен для стабильного API (строки), `usd_rate_num` — для быстрых вычислений на сервере.

---

### 2) RPC

Файл: `backend/supabase/migrations/<ts>_meta_rpc.sql`

#### `rpc_get_categories(p_user_id uuid) returns jsonb`

* Проверка: пользователь существует (минимум), membership не нужен
* Возвращает JSON:

```json
{
  "items": [
    { "id": 1, "title": "Проживание", "sort_order": 10, "is_active": true }
  ]
}
```

Сортировка: `is_active desc, sort_order asc, id asc`

#### `rpc_get_currencies(p_user_id uuid) returns jsonb`

* Возвращает:

```json
{
  "items": [
    { "code": "USD", "name": "United States Dollar", "usd_rate": "1", "rank": 1, "updated_at": "..." }
  ]
}
```

Где `usd_rate` = `usd_rate_str`.

Сортировка: `rank asc, code asc`

#### `rpc_upsert_currencies(p_secret text, p_rows jsonb) returns jsonb`

* p_secret сравнивается с секретом из DB settings (или передаётся только из edge function, которая уже проверила секрет)
* Делает upsert по `code`
* Возвращает `{ "ok": true, "count": <n> }`

> Допускается реализовать upsert напрямую внутри edge function без RPC, но предпочтение: edge function → RPC.

---

### 3) Edge Functions

#### Общие требования

* **verify_jwt = false** в `supabase/config.toml` для всех функций этого фичепака (и для тех, где auth обязателен тоже), дальше проверка делается внутри через `requireUser(req)`. ([Supabase][1])
* Envelope единый: `ok(data, meta?)` / `fail(code, message, meta?)`

#### `getCategories`

Путь: `backend/supabase/functions/getCategories/index.ts`

* Auth: **обязателен**
* Handler:

  1. `userId = requireUser(req)`
  2. call `rpc_get_categories(userId)`
  3. return `ok({ items })`

#### `getCurrencies`

Путь: `backend/supabase/functions/getCurrencies/index.ts`

* Auth: **обязателен**
* Handler:

  1. `userId = requireUser(req)`
  2. call `rpc_get_currencies(userId)`
  3. return `ok({ items })`

#### `refresh_rates`

Путь: `backend/supabase/functions/refresh_rates/index.ts`

* Auth: **НЕ требуется**
* Secret: **обязателен** header `x-refresh-secret`
* Handler:

  1. `requireSecret(req, REFRESH_RATES_SECRET)`
  2. Fetch OpenExchangeRates:

     * `GET https://openexchangerates.org/api/latest.json?app_id=...`
     * `GET https://openexchangerates.org/api/currencies.json?app_id=...` ([Open Exchange Rates][2])
  3. Сбор rows:

     * для каждого `code`:

       * `name` из currencies.json (если нет — fallback `code`)
       * `rate_from_api = rates[code]` (currency-per-USD)
       * `usd_rate_num = 1 / rate_from_api` (для USD rate_from_api может быть 1)
       * `usd_rate_str = decimal string` (без scientific notation)
  4. Rank:

     * OpenExchangeRates не отдаёт rank → делаем **детерминированный** rank сами:

       * `POPULAR = [USD, EUR, GBP, CHF, JPY, CNY, AUD, CAD, SEK, NOK, DKK, PLN, CZK, HUF, TRY, RUB, UAH, GEL, AED, SAR, INR, KRW, SGD, HKD, THB, IDR, VND, PHP, MYR, MXN, BRL, ARS, ZAR, ILS]`
       * если `code` в POPULAR → `rank = index+1`
       * иначе `rank = 1000 + alphabeticalIndexAmongOthers`
  5. Upsert через `rpc_upsert_currencies`
  6. return `ok({ ok: true, updated: count })`

Env/secrets (Supabase secrets + backend/.env):

* `OPENEXCHANGERATES_APP_ID`
* `REFRESH_RATES_SECRET`

---

### 4) Scripts

#### `backend/refresh_rates_once.sh`

* Берёт из env:

  * `SUPABASE_PROJECT_URL`
  * `REFRESH_RATES_SECRET`
* Делает:

  * `curl -X POST "$SUPABASE_PROJECT_URL/functions/v1/refresh_rates" -H "x-refresh-secret: $REFRESH_RATES_SECRET"`

> Скрипт должен работать локально без supabase docker.

---

## Client Spec (Flutter)

### 1) Domain: `meta`

Папки:

* `lib/domain/meta/entity/`
* `lib/domain/meta/repository/`

#### Entities

* `currency_entity.dart`

  * `code: String`
  * `name: String`
  * `usdRate: Decimal`
  * `rank: int`
  * `updatedAt: DateTime`
* `category_entity.dart`

  * `id: int`
  * `title: String`
  * `sortOrder: int`
  * `isActive: bool`

#### Repository contract

`lib/domain/meta/repository/i_meta_repository.dart`

* `Future<Result<List<CurrencyEntity>>> getCurrencies()`
* `Future<Result<List<CategoryEntity>>> getCategories()`

---

### 2) Data: `meta`

Папки:

* `lib/data/meta/dto/`
* `lib/data/meta/mapper/`
* `lib/data/meta/repository/`

#### DTO

* `currency_dto.dart` (freezed+json)

  * `code, name, usd_rate (String), rank, updated_at (String)`
* `category_dto.dart`

  * `id, title, sort_order, is_active`

#### Mapper

* `CurrencyMapper.toEntity(dto)`:

  * `Decimal.parse(dto.usdRateString)`
* `CategoryMapper.toEntity(dto)`

#### Repository impl

`MetaRepository`:

* вызывает edge functions:

  * `getCategories`
  * `getCurrencies`
    через `SupabaseService.call`

Обязательные константы:

* `lib/core/api/supabase_functions.dart`:

  * `getCategories`
  * `getCurrencies`
  * `refresh_rates` (на клиенте не вызывается, но имя фиксируем)

---

### 3) Presentation: MetaCubit (app-scope)

Папки:

* `lib/presentation/meta/bloc/meta_cubit.dart`
* `lib/presentation/meta/bloc/meta_state.dart`

State (freezed) должен покрывать:

* `categoriesStatus`: loading/success/error
* `currenciesStatus`: loading/success/error/loadingMore не нужно (это справочник)
* `categories: List<CategoryEntity>`
* `currencies: List<CurrencyEntity>`
* `lastCurrenciesUpdatedAt: DateTime?`

Поведение:

* `loadOnAppStart()`:

  * `getCategories()` один раз
  * `getCurrencies()` сразу
  * стартует `Timer.periodic(Duration(minutes: 1))` → `refreshCurrencies()`
* Только в памяти (без local storage)
* Останавливается при dispose (на logout shell пересоздаётся заново)

Интеграция:

* `MetaCubit` провайдится на уровне `AppShellPage` (после bootstrap authorized).

---

### 4) UI: CurrencyPickerSheet / CategoryPickerSheet (BottomSheet)

Папки:

* `lib/presentation/meta/widget/currency_picker_sheet.dart`
* `lib/presentation/meta/widget/category_picker_sheet.dart`

#### CurrencyPickerSheet

Требования:

* UI только DS:

  * `DSBottomSheet`
  * `DSTextField` variant search
  * `DSListItem` rows
* Search:

  * фильтр по `code` или `name` (case-insensitive)
* Sort:

  * `rank asc`, затем `code asc`
* Return:

  * выбранную `CurrencyEntity`

#### CategoryPickerSheet

* аналогично
* сортировка: `sortOrder asc`
* фильтр по `title`
* возвращает `CategoryEntity`

---

## API Contracts (Edge → Client)

### `getCategories`

Response:

```json
{ "data": { "items": [ { "id": 1, "title": "...", "sort_order": 10, "is_active": true } ] }, "error": null, "meta": {} }
```

### `getCurrencies`

Response:

```json
{ "data": { "items": [ { "code": "EUR", "name": "Euro", "usd_rate": "1.0989010989", "rank": 2, "updated_at": "2026-03-03T..." } ] }, "error": null, "meta": {} }
```

---

## Acceptance Criteria (DoD)

1. После логина `MetaCubit` поднимается и:

   * категории загружены
   * валюты загружены
   * валюты рефрешатся раз в минуту (в памяти)
2. Currency picker открывается bottom sheet, имеет поиск, список отсортирован по rank.
3. Category picker открывается bottom sheet, имеет поиск, список отсортирован по sort_order.
4. `refresh_rates_once.sh` обновляет таблицу `currencies` (видно по `updated_at` и значениям `usd_rate`).
5. Все edge functions, кроме `refresh_rates`, требуют авторизацию внутри `requireUser`.
6. Никаких новых зависимостей.
7. Никаких “сырых” UI стилей вне `core_ui`.

---

## Testing Plan (smoke)

* Запустить backend deploy, затем `refresh_rates_once.sh` → убедиться, что currencies заполнены.
* В приложении:

  * зайти → открыть currency picker → убедиться, что USD/EUR/GBP сверху, поиск работает
  * открыть category picker → категории из seed, поиск работает
  * подождать 1–2 минуты → `MetaCubit` обновил currencies (lastUpdatedAt поменялся после ручного refresh)

