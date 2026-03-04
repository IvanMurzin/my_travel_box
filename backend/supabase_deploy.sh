#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -f "$SCRIPT_DIR/.env" ]]; then
  set -a
  source "$SCRIPT_DIR/.env"
  set +a
fi

: "${SUPABASE_PROJECT_REF:?SUPABASE_PROJECT_REF is required}"

cd "$SCRIPT_DIR/supabase"

supabase link --project-ref "$SUPABASE_PROJECT_REF"
supabase db push

secret_args=()
if [[ -n "${REFRESH_RATES_SECRET:-}" ]]; then
  secret_args+=("REFRESH_RATES_SECRET=$REFRESH_RATES_SECRET")
fi
if [[ -n "${OPENEXCHANGERATES_APP_ID:-}" ]]; then
  secret_args+=("OPENEXCHANGERATES_APP_ID=$OPENEXCHANGERATES_APP_ID")
fi

if (( ${#secret_args[@]} > 0 )); then
  supabase secrets set "${secret_args[@]}"
fi

function_names=()
while IFS= read -r line; do
  function_names+=("$line")
done < <(
  find functions -mindepth 1 -maxdepth 1 -type d \
    -exec basename {} \; \
    | grep -v '^_shared$' \
    | sort
)

for function_name in "${function_names[@]}"; do
  supabase functions deploy "$function_name" --no-verify-jwt
done

echo
echo "Deploy checklist"
echo "- Verify secrets: REFRESH_RATES_SECRET, OPENEXCHANGERATES_APP_ID"
echo "- Verify OAuth providers are configured in Supabase Auth"
echo "- Configure pg_cron for refresh_rates (hourly)"
echo "- Run backend/refresh_rates_once.sh to warm currencies"
echo "- Verify functions/v1/getCurrencies returns sorted items"
