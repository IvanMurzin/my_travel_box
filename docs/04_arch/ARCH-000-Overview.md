# ARCH-000 — Architecture Overview (Travel Spends)

## 1) High-level

Проект состоит из:

* **Flutter client** (Android MVP, iOS позже) с жёсткой layered архитектурой + feature-scoping.
* **Supabase backend** (DB + RPC + Edge Functions + Auth).
* Клиент **никогда** не ходит в таблицы/RPC напрямую — только **Edge Functions**.

## 2) Ключевые принципы

* UI строится **только** из `DS*` компонентов и `DSTokens` (см. `lib/core_ui`). Любые "сырые" стили запрещены.
* Чёткие границы слоёв: presentation → domain → data → core. `core_ui` изолирован.
* Все деньги/рейты:

  * **Flutter:** `Decimal`
  * **Server API:** строки
  * **DB:** точные типы/каст к numeric для агрегаций (без float/double).
* Аналитика считается **на бэке**, чтобы клиент не тянул огромные списки транзакций.
* Курсы валют:

  * обновление раз в час через cron + edge function refresh
  * клиент фетчит `getCurrencies` при старте и далее раз в минуту (в cubit, без локального кеша).

## 3) Репозиторий

* `.config.dev.json` (gitignore) — все env клиента, подключение через `--dart-define-from-file`.
* `/backend`

  * `.env`
  * `/supabase` (migrations, functions, config)
  * `supabase_deploy.sh`
  * `refresh_rates_once.sh` (ручной триггер обновления курсов)
