#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -f "$SCRIPT_DIR/.env" ]]; then
  set -a
  source "$SCRIPT_DIR/.env"
  set +a
fi

cd "$SCRIPT_DIR/supabase"

if [[ -z "${SUPABASE_PROJECT_REF:-}" ]]; then
  echo "SUPABASE_PROJECT_REF is required"
  exit 1
fi

supabase link --project-ref "$SUPABASE_PROJECT_REF"
supabase db push

if [[ -n "${REFRESH_RATES_SECRET:-}" ]]; then
  supabase secrets set REFRESH_RATES_SECRET="$REFRESH_RATES_SECRET"
fi

supabase functions deploy ping --no-verify-jwt
supabase functions deploy refresh_rates --no-verify-jwt
supabase functions deploy me --no-verify-jwt
supabase functions deploy profile_update --no-verify-jwt
supabase functions deploy account_delete --no-verify-jwt
supabase functions deploy getCategories --no-verify-jwt
supabase functions deploy getCurrencies --no-verify-jwt
