#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Regression checks for gates that once rejected valid input or lost their error code.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

fail=0
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/change/08-operate"
printf '%s\n' 'alerts:' '  - name: indented-alert' '    condition: c' '    runbook: r.md' > "$tmp/change/08-operate/alerts.yaml"
printf '%s\n' '# SLO' '- service: demo' '- sli_numerator: ok' '- sli_denominator: total' '- target: 99%' '- window: 30d' > "$tmp/change/08-operate/slo.md"
printf '%s\n' '# Budget' '- freeze_threshold: exhausted' '- freeze_scope: features' '- escalation: owner' '- review_date: 2027-01-01' > "$tmp/change/08-operate/error-budget-policy.md"

if ! out=$(bash skills/08-operate/gates/check-artifacts.sh "$tmp/change" 2>&1); then
  printf 'FAIL [E_ALERT] indented alerts rejected:\n%s\n' "$out" >&2
  fail=1
fi

printf '%s\n' 'alerts:' '  - name: no-runbook' '    condition: c' > "$tmp/change/08-operate/alerts.yaml"
if out=$(bash skills/08-operate/gates/check-artifacts.sh "$tmp/change" 2>&1); then
  printf 'FAIL [E_ALERT] alert without runbook passed\n' >&2
  fail=1
else
  case "$out" in
    *E_ALERT*) ;;
    *) printf 'FAIL [E_ALERT] missing stable code: %s\n' "$out" >&2; fail=1 ;;
  esac
fi

stale_id="zz-regression-$(date +%s)"
mkdir -p "changes/$stale_id/02-design"
printf '{"id": "%s", "phase": "01-discover", "updated": "2026-12-13T00:00:00Z"}\n' "$stale_id" > "changes/$stale_id/state.json"
printf 'junk\n' > "changes/$stale_id/02-design/design.md"
if out=$(bash bin/lifecycle.sh check "$stale_id" 2>&1); then
  printf 'FAIL [E_STALE] stale change passed\n' >&2
  fail=1
else
  case "$out" in
    *E_STALE*) ;;
    *) printf 'FAIL [E_STALE] missing stable code: %s\n' "$out" >&2; fail=1 ;;
  esac
fi
rm -rf "changes/$stale_id"

[ "$fail" -eq 0 ] && echo "OK check-gate-regressions"
exit "$fail"
