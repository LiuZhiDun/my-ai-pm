#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# map-operate gate: SLO, error-budget policy, alerts with runbooks.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
. "$ROOT/skills/_shared/gate-lib.sh"

CH="${1:-}"
[ -n "$CH" ] || { echo "usage: $0 <change-dir>" >&2; exit 2; }
S="$CH/map-operate/slo.md"
B="$CH/map-operate/error-budget-policy.md"
A="$CH/map-operate/alerts.yaml"
gl_file "$S" || gl_finish
gl_file "$B"
gl_file "$A"

for k in service sli_numerator sli_denominator target window; do
  gl_field "$S" "$k" || gl_err E_SLO "slo.md is missing '$k'"
done
for k in freeze_threshold freeze_scope escalation review_date; do
  gl_field "$B" "$k" || gl_err E_BUDGET "error-budget-policy.md is missing '$k'"
done

target=$(sed -n 's/^- target:[[:space:]]*//p' "$S" | head -1)
printf '%s' "$target" | grep -qE '^[0-9]+(\.[0-9]+)?%$|^0(\.[0-9]+)?$|^1(\.0+)?$' \
  || gl_err E_SLO "target must look like 99% or 99.9%: ${target:-empty}"

review_date=$(sed -n 's/^- review_date:[[:space:]]*//p' "$B" | head -1)
printf '%s' "$review_date" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' \
  || gl_err E_BUDGET "review_date must be YYYY-MM-DD: ${review_date:-empty}"

alert_count=$(grep -cE '^[[:space:]]*-[[:space:]]+name:' "$A")
[ "$alert_count" -ge 1 ] || gl_err E_ALERT "alerts.yaml needs at least 1 alert"
unpaired=$(awk '
  function flush() { if (inb && !rb) print name }
  /^[[:space:]]*-[[:space:]]+name:/ { flush(); inb = 1; name = $0; rb = 0; next }
  inb && /runbook:/ { rb = 1 }
  END { flush() }
' "$A")
[ -z "$unpaired" ] || gl_err E_ALERT "alerts without runbook: $unpaired"

gl_finish
