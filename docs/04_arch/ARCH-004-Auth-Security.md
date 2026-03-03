# ARCH-004 — Auth & Security (verify_jwt OFF)

## 1) Почему verify_jwt OFF

Supabase отмечает, что "Verify JWT" — исторически контролировался флагом verify_jwt и может конфликтовать с новой системой JWT Signing Keys; рекомендуется отключать и проверять JWT внутри функции. ([Supabase][1])

## 2) Как проверяем пользователя внутри Edge Function

* Из `Authorization: Bearer <token>` извлекаем токен.
* Проверяем claims через `supabase.auth.getClaims()` (или рекомендованный хелпер Supabase).
* Получаем `user_id` из claims.
* Любая функция (кроме refresh_rates) падает с 401 если нет валидного пользователя.

## 3) Проверка доступа к trip (membership)

Ты сказал "не очень понял, сделай чисто и правильно" — фиксирую правильное и простое:

**Единое правило:**

* Любая операция над trip/tx требует membership: `exists(trip_members where trip_id = ? and user_id = ?)`

Где реализуем:

* В RPC (предпочтительно), чтобы не дублировать во всех edge functions.
* Edge function передаёт `user_id` в RPC, RPC делает membership-check и либо возвращает данные, либо кидает ошибку (которую edge function превращает в envelope error).

## 4) Конфиг функций

Для деплоя правильная точка управления — `supabase/config.toml` (per-function `verify_jwt = false`). Флаг `--no-verify-jwt` в CLI относится к локальному `serve`, а для прод-конфига используется config.toml. ([Supabase][2])
