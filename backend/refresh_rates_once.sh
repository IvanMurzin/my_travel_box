#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -f "$SCRIPT_DIR/.env" ]]; then
  set -a
  source "$SCRIPT_DIR/.env"
  set +a
fi

: "${SUPABASE_PROJECT_URL:?SUPABASE_PROJECT_URL is required}"
: "${REFRESH_RATES_SECRET:?REFRESH_RATES_SECRET is required}"

response="$(curl -sS -w $'\n%{http_code}' -X POST \
  "$SUPABASE_PROJECT_URL/functions/v1/refresh_rates" \
  -H "x-refresh-secret: $REFRESH_RATES_SECRET" \
  -H "Content-Type: application/json" \
  -d '{}')"

status="${response##*$'\n'}"
body="${response%$'\n'*}"
updated="$(printf '%s' "$body" | sed -n 's/.*"updated"[[:space:]]*:[[:space:]]*\([0-9][0-9]*\).*/\1/p' | head -n1)"

echo "HTTP status: $status"

if [[ "$status" =~ ^2[0-9][0-9]$ ]]; then
  if [[ -n "$updated" ]]; then
    echo "Updated currencies: $updated"
  else
    echo "Updated currencies: unknown"
  fi
  exit 0
fi

echo "Request failed"
echo "$body"
exit 1
