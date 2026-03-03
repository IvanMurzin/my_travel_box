# FEAT-0002 — Foundation (Client Core + Backend Skeleton)

## TL;DR

Поднять **базовую инфраструктуру** проекта так, чтобы любые следующие фичи реализовывались “по рельсам”:

* клиент: env → DI → routing → auth bootstrap → tab shell → единый SupabaseService для Edge Functions (envelope + errors + logging)
* бэкенд: структура `backend/supabase`, общие утилиты для Edge Functions (auth/secret/envelope), deploy-скрипты каркаса

После Feat-2 приложение должно запускаться, показывать **placeholder** экраны по роутам, иметь **рабочий bootstrap**, и иметь **готовый сервис вызова edge functions** (пока без бизнес-функций).

---

## Scope

### Входит

**Client (Flutter)**

* `AppConfig` из `.config.dev.json` через `--dart-define-from-file`
* `core/` инфраструктура: logger, types(Result/Failure), api(SupabaseService), routing(go_router), di(get_it+injectable)
* `presentation/app` (или аналогичный feature): bootstrap + shell с 3 табами + заглушки страниц (Trips/Current/Profile) + заглушки Auth (Login/Signup)
* интеграция Design System (Feat-1): `DSTheme` + `DSScaffold` + DS-компоненты на всех заглушках

**Backend skeleton**

* `/backend` структура + `supabase_deploy.sh` каркас + `refresh_rates_once.sh` каркас (без финальной логики крон-джобы)
* `backend/supabase/functions/_shared/*` общие хелперы: envelope, auth-check (внутри), secret-check
* `backend/supabase/config.toml`: `verify_jwt = false` (единый подход как в ARCH)

### Не входит

* Реальные фичи Trips/Transactions/Analytics
* Реальные миграции таблиц (можно оставить на Feat-3/4, если так удобнее)
* Реальная реализация `refresh_rates` (это отдельная фича, но каркас утилит уже готов)

---

## Constraints (обязательные)

* **Не добавлять зависимости**.
* **Без комментариев в коде**.
* **Без widget-функций**: каждый виджет — отдельный class + файл.
* Строгие границы слоёв из твоего architecture skill.
* Клиент не обращается к таблицам/RPC напрямую — только Edge Functions.

---

## Deliverables (файлы/структура)

### 1) Client: `lib/core/**`

Создать/заполнить (если уже есть — привести к единому виду):

**Config**

* `lib/core/config/app_config.dart`

  * читает compile-time переменные из dart-define (из `.config.dev.json`)
  * минимум: `supabaseUrl`, `supabaseAnonKey`, `envName`

**Types**

* `lib/core/types/result.dart` (если уже есть — используем)
* `lib/core/types/failure.dart` (если уже есть — используем)
* `lib/core/types/app_error_code.dart` (enum/const строковые коды)

**Logger**

* `lib/core/logger/app_logger.dart`

  * единая точка логирования (без print)
  * логировать запросы/ответы **без токенов/секретов**

**API**

* `lib/core/api/api_envelope.dart`

  * модель `{ data, error, meta }` (generic)
  * `ApiError { code, message }`
  * `ApiMeta { requestId?, nextCursor?, ... }`
* `lib/core/api/supabase_service.dart`

  * обёртка над `supabase_flutter` для вызовов Edge Functions
  * единый метод `call<T>`:

    * автоматически подставляет auth header (из supabase session)
    * принимает: `functionName`, `method`, `query`, `body`
    * парсит envelope
    * маппит ошибки в `Failure`
* `lib/core/api/supabase_functions.dart`

  * константы имён функций (строки), чтобы дальше не хардкодить

**DI**

* `lib/core/di/di.dart` (bootstrap get_it)
* `lib/core/di/di.config.dart` (generated, не трогаем руками)
* `lib/core/di/register_module.dart` (только если нужно для внешних типов)

**Routing**

* `lib/core/routing/app_router.dart`

  * go_router конфиг
  * маршруты: auth + shell tabs
* `lib/core/routing/app_routes.dart`

  * route names/paths константами

### 2) Client: `lib/presentation/app/**` (foundation UI)

Создать фичу “app” как композиционный корень UI:

* `lib/presentation/app/page/app_bootstrap_page.dart`

  * решает куда вести пользователя при старте:

    * если нет session → login
    * если session есть → main shell (tabs)

* `lib/presentation/app/bloc/app_bootstrap_cubit.dart`

* `lib/presentation/app/bloc/app_bootstrap_state.dart` (freezed)

* `lib/presentation/app/page/app_shell_page.dart`

  * shell с `DSBottomNav` и nested navigation для 3 табов

Заглушки страниц (только DS UI):

* `lib/presentation/auth/page/login_page.dart`
* `lib/presentation/auth/page/signup_page.dart`
* `lib/presentation/trips/page/trips_list_page.dart`
* `lib/presentation/current/page/current_page.dart` (empty placeholder)
* `lib/presentation/profile/page/profile_page.dart`

Каждая страница:

* `DSScaffold`
* `DSAppBar`
* контент минимальный (title/описание), чтобы проверить стили

### 3) Client: интеграция DSTheme

В корневом `MaterialApp`:

* `theme: DSTheme.lightTheme` (можно базовый)
* `darkTheme: DSTheme.darkTheme`
* `themeMode: ThemeMode.dark` (dark-first)
* initial route → `AppBootstrapPage`

---

## Functional Specs (Client)

### A) AppConfig

* Значения приходят **только** через `--dart-define-from-file=.config.dev.json`
* Никакого runtime чтения файла
* `AppConfig` — immutable, доступен через DI

### B) ApiEnvelope

* Любая edge function должна соответствовать:

  * `data` (может быть null)
  * `error` (null или объект)
  * `meta` (null или объект)
* Парсинг должен быть безопасным:

  * если прилетел не-envelop — это `Failure.unexpected`

### C) SupabaseService.call

* Всегда добавляет:

  * `x-request-id` (генерим uuid на клиенте) в headers
* Всегда логирует:

  * method + function + статус + requestId
  * но не логирует headers с auth и не логирует body с чувствительными данными
* Error mapping (минимум):

  * 401 → `Failure.unauthorized`
  * 403 → `Failure.forbidden`
  * 404 → `Failure.notFound`
  * 422 → `Failure.validation`
  * 5xx → `Failure.server`
  * network/timeouts → `Failure.network`

### D) Bootstrap flow

`AppBootstrapCubit`:

* `loading`
* `unauthorized` → push auth stack
* `authorized` → shell tabs
* `error` (редкий) → показать DS error state + retry

Источник истины: supabase session “по умолчанию” (как ты сказал).

---

## Deliverables (Backend Skeleton)

### Структура

* `/backend/.env` (локально)

* `/backend/supabase/`

  * `config.toml` (verify_jwt=false где нужно)
  * `functions/`

    * `_shared/`

      * `envelope.ts`
      * `auth.ts`
      * `secret.ts`
      * `errors.ts`
      * `supabase.ts` (инициализация клиента внутри функций)
    * (папки функций пока можно оставить пустыми или добавить 1 demo)

* `/backend/supabase_deploy.sh`

  * каркас: login/link → push migrations → deploy functions → secrets (если делаете так)

* `/backend/refresh_rates_once.sh`

  * каркас: curl в `refresh_rates` с секретом из env

### Shared contracts (обязательные)

* **envelope.ts**

  * `ok(data, meta?)` → `{ data, error:null, meta }`
  * `fail(code, message, meta?)` → `{ data:null, error:{code,message}, meta }`
* **auth.ts**

  * `requireUser(req)` возвращает `userId` или кидает ошибку (401)
  * внутри проверка access token (как принято в проекте)
* **secret.ts**

  * `requireSecret(req, envSecret)` для `refresh_rates`
* **errors.ts**

  * единый mapper ошибок в `{code,message}`

---

## Acceptance Criteria (DoD)

1. Приложение запускается и проходит bootstrap:

   * без session → login
   * с session → shell tabs
2. `DSTheme` подключен, все placeholder экраны используют **только** DS компоненты.
3. `SupabaseService` умеет вызвать любую edge function и распарсить envelope.
4. Все ошибки проходят через единый `Failure`/Result пайп.
5. В репе появилась папка `backend/` с `supabase` skeleton + shared utils + deploy scripts каркас.
6. Никаких новых зависимостей.
7. Все виджеты — классы, без widget-функций, без комментариев.

---

## Testing Plan (минимум)

* Smoke run: старт приложения → экран логина
* Подставить валидную session (через supabase auth) → старт приложения → shell tabs
* Вызвать тестовую edge function (можно временно `ping`) через `SupabaseService.call` и убедиться, что envelope парсится и логируется requestId

---

## Notes (важные решения)

* Все денежные поля на клиенте будут `Decimal`, в API — строки. В Feat-2 достаточно заложить этот контракт в `ApiEnvelope`/DTO-подход, сами деньги появятся в фичах.
