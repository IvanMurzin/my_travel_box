# FEAT-0003 — Auth + Profile (Supabase Auth + Edge Functions)

## TL;DR

Сделать полностью рабочие:

* **Login / Signup** (email+password, Google OAuth, Apple OAuth)
* **Bootstrap** после авторизации: получить `me` (профиль + activeTripId) и применить theme/locale
* **Profile screen**: имя, почта, theme (system/default + manual), locale (system/default + manual), logout, delete account
* **Backend**: `profiles` + edge functions `me`, `profile_update`, `account_delete` (verify_jwt off, проверка внутри)

Агент должен реализовать end-to-end, не задавая вопросов.

---

## Scope

### In

**Client**

* Реальные формы Login/Signup (DS UI)
* OAuth Google/Apple через `supabase_flutter`
* Реальный `ProfilePage` (DS UI)
* Theme/Locale применение из профиля
* Logout + Delete account

**Backend**

* migration: `profiles`
* RPC: `rpc_me`, `rpc_profile_update`, `rpc_account_delete`
* Edge Functions: `me`, `profile_update`, `account_delete`
* `account_delete`: помечает профиль “deleted user” и удаляет auth user (через admin)

### Out

* Trips/Join/Create/Transactions/Analytics (это следующие фичи)
* Reset password (не делаем)
* Deep link join по коду (не делаем; OAuth callback — технический)

---

## Hard Constraints

* Не добавлять зависимости.
* Без комментариев в коде.
* Без widget-функций (каждый виджет отдельным классом/файлом).
* Строго по слоям (presentation → domain → data; DS только через `core_ui`).
* Клиент **не** вызывает RPC/таблицы напрямую, только Edge Functions.
* Envelope ответов единый `{ data, error, meta }`.

---

## User Flow Coverage

Согласно `FLOW-001` и `FLOW-005`:

* `AUTH_LOGIN` → `AUTH_SIGNUP`
* После успешной авторизации: `AppBootstrapPage` решает куда вести
* `PROFILE`: theme/locale, logout, delete account

---

## Backend Spec

### 1) Migration: `profiles`

Файл: `backend/supabase/migrations/<timestamp>_profiles.sql`

Требования:

* Профиль всегда существует для каждого user, но допускаем lazy-create (через `rpc_me`).
* При delete account: профиль остаётся как “Deleted user” (чтобы не ломать ссылки).

Минимальные поля:

* `id uuid primary key` (равен `auth.users.id`)
* `name text not null`
* `theme_mode text null` (values: `system|dark|light`)
* `locale text null` (например `system|en|ru|de` — точный список на клиенте)
* `active_trip_id uuid null` (пока просто поле, Trips фича заполнит FK/валидацию)
* `is_deleted boolean not null default false`
* `deleted_at timestamptz null`
* `created_at timestamptz not null default now()`
* `updated_at timestamptz not null default now()`

Триггер `updated_at` обязателен (общий util если уже есть).

### 2) RPC signatures (Postgres)

Файл: `backend/supabase/migrations/<timestamp>_profiles_rpc.sql`

* `rpc_me(p_user_id uuid) returns json`

  * Upsert/insert профиля если его нет:

    * `name` берём из `auth.users.raw_user_meta_data.full_name` если есть, иначе `'User'`
  * Возвращает JSON:

    ```json
    {
      "id": "uuid",
      "name": "string",
      "email": "string",
      "theme_mode": "system|dark|light|null",
      "locale": "system|..|null",
      "active_trip_id": "uuid|null",
      "is_deleted": false
    }
    ```
  * `email` читаем из `auth.users.email`.

* `rpc_profile_update(p_user_id uuid, p_name text, p_theme_mode text, p_locale text) returns json`

  * Обновляет только переданные поля (null = не менять).
  * Возвращает профиль в том же формате, что `rpc_me`.

* `rpc_account_delete(p_user_id uuid) returns json`

  * Делает:

    * `profiles.is_deleted=true`
    * `profiles.name='Deleted user'`
    * `profiles.active_trip_id=null`
    * `profiles.deleted_at=now()`
  * Возвращает `{ "ok": true }`
  * Удаление `auth.users` делаем **в Edge Function**, не в SQL.

### 3) Edge Functions (verify_jwt off, auth внутри)

Файлы:

* `backend/supabase/functions/me/index.ts`
* `backend/supabase/functions/profile_update/index.ts`
* `backend/supabase/functions/account_delete/index.ts`

Каждая функция:

* использует `functions/_shared/*` из Feat-2:

  * envelope helpers `ok/fail`
  * `requireUser(req)` → userId
  * errors mapping

#### `me`

* Auth: обязателен
* Body: пусто
* DB: вызывает `rpc_me(userId)`
* Response: envelope с `data.profile`

#### `profile_update`

* Auth: обязателен
* Body:

  ```json
  { "name": "string|null", "themeMode": "system|dark|light|null", "locale": "string|null" }
  ```
* Валидировать:

  * `name` если передан: trim, min 1, max 64
  * `themeMode` если передан: только `system|dark|light`
* DB: `rpc_profile_update(userId, name?, themeMode?, locale?)`
* Response: envelope с `data.profile`

#### `account_delete`

* Auth: обязателен
* Body: пусто
* DB: `rpc_account_delete(userId)`
* Затем **удалить auth user** через admin API:

  * Требуется `SUPABASE_SERVICE_ROLE_KEY` в secrets (backend env).
* Response: `{ data: { ok: true } }`

### 4) Secrets / Env (backend)

В `backend/.env` (локально) + Supabase secrets:

* `SUPABASE_URL`
* `SUPABASE_SERVICE_ROLE_KEY` (только для edge functions)
* `ACCOUNT_DELETE_CONFIRM_SECRET` (не нужен)
* (OAuth keys настраиваются в Dashboard, не храним в repo)

### 5) Supabase config

`backend/supabase/config.toml`:

* Для функций `me`, `profile_update`, `account_delete` выставить `verify_jwt = false`.

---

## Client Spec (Flutter)

### 1) Config additions (compile-time)

`.config.dev.json` (gitignore), ожидаемые ключи:

* `supabaseUrl`
* `supabaseAnonKey`
* `envName`
* `oauthRedirectUrl` = `io.supabase.flutter://login-callback/` (фиксируем для Android)

`AppConfig` должен это поддерживать.

### 2) Domain layer

#### `lib/domain/profile/entity/profile_entity.dart`

Freezed entity:

* `id` (String)
* `name` (String)
* `email` (String)
* `themeMode` (enum `AppThemeMode` или nullable string)
* `locale` (String? / enum)
* `activeTripId` (String?)

#### Repo contracts

* `lib/domain/auth/repository/i_auth_repository.dart`

  * `Future<Result<void>> signInEmail(String email, String password)`
  * `Future<Result<void>> signUpEmail(String name, String email, String password)`
  * `Future<Result<void>> signInGoogle()`
  * `Future<Result<void>> signInApple()`
  * `Future<Result<void>> signOut()`

* `lib/domain/profile/repository/i_profile_repository.dart`

  * `Future<Result<ProfileEntity>> me()`
  * `Future<Result<ProfileEntity>> update({String? name, AppThemeMode? themeMode, String? locale})`
  * `Future<Result<void>> deleteAccount()`

Use cases:

* не обязательны для каждого вызова
* допускается `BootstrapUseCase` если нужно аккуратно: `me()` + apply theme/locale

### 3) Data layer

#### DTO

* `lib/data/profile/dto/profile_dto.dart` (freezed+json)

  * поля как в response `profile`
* `lib/data/profile/mapper/profile_mapper.dart` (DTO↔Entity)
* `lib/data/profile/repository/profile_repository.dart` implements `IProfileRepository`

  * вызывает edge functions: `me`, `profile_update`, `account_delete` через `SupabaseService`

Auth repo:

* `lib/data/auth/repository/auth_repository.dart` implements `IAuthRepository`

  * email/password через `supabase.auth.signInWithPassword` / `signUp`
  * OAuth:

    * `supabase.auth.signInWithOAuth(Provider.google, redirectTo: appConfig.oauthRedirectUrl)`
    * `supabase.auth.signInWithOAuth(Provider.apple, redirectTo: appConfig.oauthRedirectUrl)`
  * signOut: `supabase.auth.signOut()`

Важно:

* После успешного signup/signin cubit **не обязан** сам дергать `me`.
* `AppBootstrapCubit` обязан при `authorized` вызвать `profileRepository.me()` и применить preferences.

### 4) Presentation layer

#### Auth UI

Файлы:

* `lib/presentation/auth/page/login_page.dart`
* `lib/presentation/auth/page/signup_page.dart`
* `lib/presentation/auth/bloc/login_cubit.dart` + `login_state.dart` (freezed)
* `lib/presentation/auth/bloc/signup_cubit.dart` + `signup_state.dart`

UI rules:

* `DSScaffold` + `DSAppBar` (или без appbar, но DSScaffold обязателен)
* Поля: `DSTextField`
* Ошибки: текст под полем / `DSSnackbar`
* Кнопки: `DSButton` (primary для submit, secondary/ghost для OAuth)
* Loading: `DSButton` loading / `DSLoading`

Login actions:

* email/password submit
* Google OAuth
* Apple OAuth
* navigation: “Нет аккаунта? Создать” → signup

Signup:

* поля: name + email + password
* кнопка submit + Google/Apple
* после успеха: `context.go('/')` (в `AppBootstrapPage`), чтобы bootstrap отработал одинаково

#### Bootstrap integration

`AppBootstrapCubit` (из Feat-2) дополняется:

* при наличии session:

  * вызывает `profileRepository.me()`
  * сохраняет профиль в state (или в отдельный `ProfileCubit`)
  * применяет theme/locale

Theme/Locale application:

* В `core_ui/theme` добавить контроллер:

  * `DSThemeController` (например `ValueNotifier<ThemeMode>`)
  * public API: `setMode(AppThemeMode)`
* Locale аналогично (если уже есть механизм; иначе держим в core/presentation и прокидываем в `MaterialApp.locale`)

#### Profile UI

Файлы:

* `lib/presentation/profile/page/profile_page.dart`
* `lib/presentation/profile/bloc/profile_cubit.dart` + `profile_state.dart`

Отображение:

* Email (read-only)
* Name (read-only или редактируемый через отдельный sheet — MVP: read-only достаточно, но **обновление name должно быть доступно**; делаем простой `DSBottomSheet` “Edit name”)
* Theme: `System default + выбрать (dark/light)`
* Locale: `System default + выбрать`
* Actions:

  * Logout (confirm не нужен)
  * Delete account (confirm modal)

Поведение:

* При изменении theme/locale:

  * оптимистично применить локально
  * вызвать `profile_update`
  * при ошибке — откатить и показать ошибку

Delete account:

* confirm modal (`DSDialog`)
* вызвать `profileRepository.deleteAccount()`
* затем `authRepository.signOut()` (или session станет invalid)
* `context.go('/')`

---

## API Contracts (client ↔ edge functions)

Все ответы:

```json
{ "data": ..., "error": { "code": "...", "message": "..." } | null, "meta": { "requestId": "..."} | null }
```

### `me`

Response `data`:

```json
{ "profile": { "id":"", "name":"", "email":"", "theme_mode": "...", "locale":"...", "active_trip_id": null, "is_deleted": false } }
```

### `profile_update`

Request:

```json
{ "name": "Alice", "themeMode": "dark", "locale": "system" }
```

Response: как `me`.

### `account_delete`

Response:

```json
{ "ok": true }
```

Error codes (минимум):

* `unauthorized`
* `validation`
* `server`
* `network` (на клиенте)

---

## Acceptance Criteria (DoD)

1. Email/password login и signup работают.
2. Google OAuth и Apple OAuth кнопки работают на Android (через браузер + callback).
3. После любого успешного входа приложение проходит bootstrap и получает `me`.
4. Profile page показывает name/email и позволяет менять theme/locale.
5. Logout возвращает на login.
6. Delete account:

   * профиль становится Deleted user
   * auth user удаляется
   * клиент выходит и возвращается на login
7. Никаких новых зависимостей.
8. DS правила соблюдены: UI на DS*, без “сырых” стилей в фичах.
9. Код по слоям: presentation не импортирует data/DTO.

---

## Testing plan (smoke)

* Signup email/pass + name → app shell → profile отображает name/email
* Logout → login → login → app shell
* Google OAuth login → app shell → profile есть
* Theme переключить system→dark→light → UI меняется сразу, после перезапуска сохраняется (через `me`)
* Delete account → logout state → повторный login тем же email невозможен (ожидаемо)

---

## Deployment notes (для тебя)

В Supabase Dashboard вручную:

* включить providers Google/Apple (client id/secret)
* прописать redirect URL: `io.supabase.flutter://login-callback/`
* для Android добавить intent-filter на scheme `io.supabase.flutter` (в клиенте)

В `supabase_deploy.sh`:

* убедиться, что secrets (service role) выставлены до деплоя `account_delete`.
