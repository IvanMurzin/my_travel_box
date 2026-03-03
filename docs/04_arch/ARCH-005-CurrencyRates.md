# ARCH-005 — Currency Rates (OpenExchangeRates + cron)

## 1) Источник

* OpenExchangeRates API (ключ хранится в secrets/env).

## 2) Обновление

* Edge Function: `refresh_rates`

  * вызывает OpenExchangeRates
  * upsert в `currencies` (code, name, usd_rate, rank, updated_at)
* Запуск: 1 раз в час через cron.

Supabase поддерживает план: `pg_cron + pg_net` для периодического вызова Edge Functions. ([Supabase][3])

## 3) Безопасность refresh_rates

* `refresh_rates` **без user auth**, но защищена секретом:

  * header: `x-refresh-secret: <value>`
  * secret лежит в `backend/.env` и Supabase secrets

## 4) Ручной прогон (инициализация)

* Скрипт `refresh_rates_once.sh`:

  * берёт URL функции и секрет из env
  * вызывает edge function curl'ом
  * нужен для первичной инициализации (и ручного "проверить прямо сейчас").

## 5) Клиентское потребление

* client вызывает `getCurrencies`:

  * 1 раз при старте приложения
  * дальше раз в минуту (в cubit, без локального кеша)
