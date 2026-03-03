# ARCH-001 — Client Architecture (Flutter)

## 1) Слои и запреты (канон)

Слои и правила **как в твоём skill-доке** (Ring Kings Luck Architecture). Ключевое:

* `lib/domain/**`: entities (freezed, без json), repo contracts, usecases (если реально нужны)
* `lib/data/**`: dto (freezed+json), mappers, repo implementations, сетевой слой только через core
* `lib/presentation/**`: pages/widgets/bloc(cubit), никаких DTO/HTTP/таблиц
* `lib/core/**`: DI, routing(go_router), logger, api wrappers, types (Result/Failure)
* `lib/core_ui/**`: дизайн-система (tokens + DS components), независимая от фич

## 2) Feature map (минимум для MVP)

Рекомендуемые features (одинаково в domain/data/presentation):

* `auth` — login/signup, session state, profile bootstrap
* `profile` — preferences, logout, delete account, join/create entry points
* `trips` — list, set active, archive/delete, settings, invite/members
* `transactions` — list (cursor paging), create/edit/delete (bottom sheet), month grouping
* `analytics` — агрегаты по категориям/периоду (всё приходит готовым)
* `meta` — currencies + categories

## 3) Деньги и Decimal

* Везде в domain entities суммы/рейты = `Decimal`.
* На границах сети (DTO) суммы/рейты = **String**.
* Mapper отвечает за:

  * `String -> Decimal` (в client)
  * `Decimal -> String` (на отправку)

## 4) Paging: infinite scroll + cursor

* Список транзакций грузится постранично через cursor pagination.
* UI правило:

  * initial load (loading)
  * appended load (loadingMore)
  * error (показать "повторить" на нижней части списка)
* Сортировка: `occurred_at desc, id desc`.
* Cursor — строка (opaque), хранится в cubit state.

## 5) Networking: только Edge Functions

В `lib/core/api/` (или аналог) делаем единый клиент:

* `SupabaseService` (обёртка над `supabase_flutter`):

  * логирование запросов/ответов (без токенов/секретов)
  * нормализация ошибок
  * единый envelope распаковки

Формат вызова (идея):

* `_service.call(method, DSFunctions.txList, body/query)`
* имена функций держим в enum/const: `SupabaseFunctions.*`

## 6) Auth на клиенте

* `supabase_flutter` используется "как по умолчанию" (storage/refresh тоже по умолчанию).
* При старте: bootstrap flow → получить `me` (profile + activeTripId) → роутинг в нужный экран.

## 7) Routing

* `go_router` уже есть.
* Deep link не нужен в MVP (join только вручную).

## 8) UI / DS enforcement

* Любой экран = `DSScaffold`.
* Любой контрол = DS*.
* В фичах запрещены прямые `Color/TextStyle/EdgeInsets/Duration`.
