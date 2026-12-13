#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# 08-operate gate: SLO, error-budget policy, alerts with runbooks.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
. "$ROOT/skills/_shared/gate-lib.sh"

CH="${1:-}"
[ -n "$CH" ] || { echo "usage: $0 <change-dir>" >&2; exit 2; }
S="$CH/08-operate/slo.md"
B="$CH/08-operate/error-budget-policy.md"
A="$CH/08-operate/alerts.yaml"
gl_file "$S" || gl_finish
gl_file "$B"
gl_file "$A"

for k in service sli_numerator sli_denominator target window; do
  gl_field "$S" "$k"
done
for k in freeze_threshold freeze_scope escalation review_date; do
  gl_field "$B" "$k"
done

alerts=$(grep -cE '^[[:space:]]*-[[:space:]]+name:' "$A")
runbooks=$(grep -c 'runbook:' "$A")
[ "$alerts" -ge 1 ] || gl_err E_ALERT "alerts.yaml needs at least 1 alert"
[ "$alerts" -eq "$runbooks" ] || gl_err E_ALERT "every alert needs a runbook (name=$alerts runbook=$runbooks)"

gl_finish
