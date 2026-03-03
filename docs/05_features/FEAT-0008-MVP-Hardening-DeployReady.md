# FEAT-0008 — MVP Hardening + Deploy Ready

## TL;DR

Довести проект до состояния **“ключи → deploy → run”**:

* backend: финальные миграции/индексы/constraints, политика “deleted user” без мусора, RLS stance, стабильные error codes, README “что руками”
* scripts: `supabase_deploy.sh` и `refresh_rates_once.sh` доведены до рабочего состояния
* client: финальные empty/error states по флоу, стабильный bootstrap, отключение DSPreview из release, финальная полировка UX

После Feat-8 MVP должен быть готов к релизной сборке: останется только добавить ключи и задеплоить Supabase.

---

## Dependencies

* FEAT-0001..FEAT-0007 завершены
* Architecture docs: `ARCH-000..009`
* Flow docs: `FLOW-000..005`
* Design docs: `DES-000..004`

---

## Scope

### In

**Backend**

* Проверка и финализация схемы БД:

  * все foreign keys корректны
  * каскады delete корректны
  * индексы под list/paging/analytics есть
  * constraints/validation на уровне БД где нужно
* Политика удаления пользователя:

  * профиль становится deleted user
  * ссылки в транзакциях/участниках не ломаются
  * мусор не остаётся (трип удаляется если 0 участников — уже в trips_leave)
* Error codes стабилизированы и одинаковы во всех edge functions
* README “manual steps” (cron + oauth providers + secrets)
* RLS stance: включить защиту как страховку (опционально) без ломания функций

**Scripts**

* `backend/supabase_deploy.sh` реально пушит:

  * migrations
  * functions
  * (опционально) secrets через CLI (если ты хочешь; иначе в README вручную)
* `backend/refresh_rates_once.sh` реально работает по env

**Client**

* Все экраны/шиты имеют loading/empty/error states
* Стабильный bootstrap (не зацикливается)
* “DSPreviewPage” доступен только в debug (или скрыт)
* Логи без секретов, без спама
* Финальная проверка “сырых” UI значений в фичах (не DS)

### Out

* Публикация в сторы, маркетинг, iOS поддержка
* Полная оффлайн-поддержка

---

## Hard Constraints

* Не добавлять dependencies.
* Без комментариев.
* Без widget-функций.
* UI только DS* и DSTokens.
* Все денежные значения: client Decimal, API string.

---

# Backend Hardening

## 1) Schema sanity checklist (must pass)

### A) Constraints

* `profiles.name` max 64
* `trips.name` max 64
* `trips.base_currency_code` length 3
* `trips.invite_code` unique, length 6..12
* `transactions.amount_num > 0`
* `transactions.amount_str` должен каститься в numeric (обеспечивается RPC, плюс CHECK при желании)
* `transactions.is_shared = true` ⇒ `author_user_id is null`

### B) Indices (must exist)

* `trip_members(user_id)`
* `trips(invite_code)` unique
* `transactions(trip_id, occurred_at desc, id desc)` (paging)
* `transactions(trip_id, category_id, occurred_at desc)` (analytics + drilldown)
* `currencies(rank asc)`
* `currencies(updated_at desc)`

### C) Cascades (must be correct)

* delete trip ⇒ cascade delete:

  * trip_members
  * transactions
* delete auth user (account_delete) ⇒ **не** ломает данные:

  * profile остаётся (deleted user)
  * transactions.created_by / author_user_id:

    * created_by должен ссылаться на profiles (не auth.users)
    * author_user_id nullable

Рекомендация:

* На `profiles.id` FK из `transactions.created_by` и `author_user_id` — OK, т.к. profile не удаляем.

## 2) Deleted user policy (final)

Edge `account_delete` делает:

* `profiles.is_deleted=true`
* `profiles.name='Deleted user'`
* `profiles.active_trip_id=null`
* `profiles.theme_mode=null`
* `profiles.locale=null`
* auth user удаляется через admin
* membership:

  * пользователь **покидает все trip_members** (чтобы не “висел” участником)
  * если после ухода trip остался без участников → trip удаляется (как в trips_leave)

Это гарантирует “нет мусора”.

## 3) Error code contract (единый)

Все edge functions обязаны возвращать `error.code` из фиксированного набора:

Auth/Access:

* `unauthorized`
* `forbidden`

Validation:

* `validation`

Not found:

* `not_found`

Server:

* `server_error`

Third party:

* `upstream_error` (openexchangerates)

Secret:

* `invalid_secret`

Edge functions должны маппить любые исключения на эти коды.

## 4) RLS stance (страховка)

Хотя клиент не ходит в таблицы напрямую, включить RLS на ключевых таблицах:

* trips, trip_members, transactions
  Политики можно минимальные:
* deny all (если обращения только через service role внутри edge functions)
  или
* allow authenticated select where membership (если RPC выполняется user-scoped)
  Выбор фиксируем так:
* Edge functions используют service role для DB calls → RLS не мешает. (Supabase best practice для server-side).
  Смысл: даже если кто-то попробует обойти и лезть в таблицы anon ключом — не сможет.

---

# Backend Scripts & Docs

## 1) `backend/supabase_deploy.sh` (final)

Script должен:

1. load env из `backend/.env`
2. `supabase link --project-ref ...`
3. `supabase db push`
4. `supabase functions deploy --no-verify-jwt` не использовать как главный механизм, а убедиться что `config.toml` включает verify_jwt=false; deploy командой стандартной
5. вывести в конце чеклист:

   * secrets set?
   * cron configured?

## 2) `backend/refresh_rates_once.sh` (final)

* читает `SUPABASE_PROJECT_URL` и `REFRESH_RATES_SECRET`
* POST на `/functions/v1/refresh_rates`
* выводит статус и количество обновлённых валют

## 3) `backend/README.md` (must exist)

Секции:

* Required secrets (service role, refresh secret, openexchangerates)
* OAuth provider setup (Google/Apple + redirect URL)
* Manual steps:

  * pg_cron schedule (раз в час)
* Deploy steps:

  * run supabase_deploy.sh
  * run refresh_rates_once.sh
  * verify via getCurrencies

---

# Client Hardening

## 1) Bootstrap robustness

* Если `me` вернул `is_deleted=true` → форс logout и показать “account deleted” (snackbar)
* Если сеть недоступна при старте:

  * показать error screen с retry
  * не зацикливаться

## 2) Empty/Error states (must match flows)

* Current tab:

  * no trips/active → empty + 2 CTA
* Trips list:

  * empty list → empty state + create/join CTA
* Trip view:

  * no tx → empty state + add tx CTA
* Transactions:

  * loadMore error inline retry
* Analytics:

  * empty when no tx
  * error + retry

## 3) DSPreview isolation

* `DSPreviewPage`:

  * доступен только в debug (через `assert` gate или `kDebugMode`)
  * не отображается в production routing
  * не влияет на MVP UX

## 4) Logging hygiene

* `SupabaseService` не логирует:

  * Authorization headers
  * anon key / service role
  * refresh secret
* Логи должны иметь requestId, functionName, status.

## 5) UI “no raw values” enforcement

Финальная проверка:

* ни в одном `lib/presentation/**` и `lib/domain/**` и `lib/data/**` нет:

  * `Color(`, `TextStyle(`, `EdgeInsets.`, `BorderRadius.`, `Duration(`
* исключение: внутри `lib/core_ui/**`

---

# Acceptance Criteria (DoD)

1. Backend deploy полностью воспроизводим:

   * migrations применяются
   * functions деплоятся
   * refresh_rates_once.sh обновляет currencies
2. Cron setup описан так, что его можно сделать без догадок.
3. OAuth setup описан так, что login через Google/Apple работает на Android.
4. Delete account не оставляет “висюков”:

   * user больше не member нигде
   * trips без участников удалены
   * profile помечен deleted user
5. Client:

   * все empty/error состояния на месте
   * bootstrap стабилен
   * DSPreview не мешает релизу
6. Никаких новых зависимостей.
7. DS и layered architecture правила соблюдены.

