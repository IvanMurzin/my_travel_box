# ARCH-008 — Deploy (Supabase, без локального docker)

## 1) Правила

* Не используем локальный Supabase через docker.
* Всё управляется через Supabase Dashboard + `supabase cli`.

## 2) Что лежит в `backend/supabase`

* migrations (schema + seed categories)
* edge functions
* config.toml
* README с пунктами "что нельзя запушить CLI" (cron job, etc.)

## 3) supabase_deploy.sh

Скрипт должен:

* логин/линк к проекту
* пушить миграции
* деплоить edge functions
* выставлять secrets (если ты так хочешь, либо вручную один раз)

## 4) Cron

Cron job для hourly refresh ты создаёшь вручную в dashboard/SQL editor (как ты и сказал).
Для отладки pg_cron у Supabase есть отдельный гайд. ([Supabase][4])
