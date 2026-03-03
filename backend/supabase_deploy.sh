#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/supabase"

if [[ -z "${SUPABASE_PROJECT_REF:-}" ]]; then
  echo "SUPABASE_PROJECT_REF is required"
  exit 1
fi

supabase login
supabase link --project-ref "$SUPABASE_PROJECT_REF"
supabase db push
supabase functions deploy ping --no-verify-jwt
supabase functions deploy refresh_rates --no-verify-jwt

if [[ -n "${REFRESH_RATES_SECRET:-}" ]]; then
  supabase secrets set REFRESH_RATES_SECRET="$REFRESH_RATES_SECRET"
fi
