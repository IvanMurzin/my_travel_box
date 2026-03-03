#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -f "$SCRIPT_DIR/.env" ]]; then
  set -a
  source "$SCRIPT_DIR/.env"
  set +a
fi

: "${SUPABASE_URL:?SUPABASE_URL is required}"
: "${SUPABASE_ANON_KEY:?SUPABASE_ANON_KEY is required}"
: "${REFRESH_RATES_SECRET:?REFRESH_RATES_SECRET is required}"

curl -sS -X POST \
  "$SUPABASE_URL/functions/v1/refresh_rates" \
  -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
  -H "x-refresh-secret: $REFRESH_RATES_SECRET" \
  -H "Content-Type: application/json" \
  -d '{}'

echo
