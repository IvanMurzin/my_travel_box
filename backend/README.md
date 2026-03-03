# Backend Deploy Guide

## Required secrets

Set these in Supabase Edge Functions secrets:

- `REFRESH_RATES_SECRET`
- `OPENEXCHANGERATES_APP_ID`
- `SUPABASE_SERVICE_ROLE_KEY`

`SUPABASE_URL` and `SUPABASE_ANON_KEY` are provided by Supabase automatically in Edge runtime.

Local `backend/.env` should include at least:

- `SUPABASE_PROJECT_REF`
- `SUPABASE_PROJECT_URL`
- `REFRESH_RATES_SECRET`
- `OPENEXCHANGERATES_APP_ID`

## OAuth provider setup

Configure both providers in Supabase Auth:

1. Enable Google provider and add client id/secret.
2. Enable Apple provider and add key id/team id/private key.
3. Add redirect URL for mobile callback: `io.supabase.flutter://login-callback/`.
4. In Android app settings, keep custom scheme handling enabled for the same redirect URL.

## Manual steps

Create hourly cron in SQL Editor:

```sql
select cron.schedule(
  'refresh-rates-hourly',
  '0 * * * *',
  $$
  select net.http_post(
    url := 'https://<project-ref>.supabase.co/functions/v1/refresh_rates',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-refresh-secret', '<REFRESH_RATES_SECRET>'
    ),
    body := '{}'::jsonb
  );
  $$
);
```

Replace `<project-ref>` and `<REFRESH_RATES_SECRET>`.

## Deploy steps

1. Run `backend/supabase_deploy.sh`.
2. Run `backend/refresh_rates_once.sh`.
3. Verify currencies endpoint:

```bash
curl -sS -X POST "$SUPABASE_PROJECT_URL/functions/v1/getCurrencies" \
  -H "Authorization: Bearer <ACCESS_TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{}'
```

Expect `data.items` sorted by rank and recent `updated_at` values.
