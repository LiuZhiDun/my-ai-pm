#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# map-review gate: author != reviewer, risk level, verdict, two reviewers for high risk.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
. "$ROOT/skills/_shared/gate-lib.sh"

CH="${1:-}"
[ -n "$CH" ] || { echo "usage: $0 <change-dir>" >&2; exit 2; }
F="$CH/map-review/review.md"
gl_file "$F" || gl_finish

for k in Author Reviewer Risk Verdict; do
  gl_field "$F" "$k"
done

author=$(sed -n 's/^- Author: *//p' "$F" | head -1)
reviewers=$(sed -n 's/^- Reviewer: *//p' "$F" | head -1)

names=$(printf '%s' "$reviewers" | tr ',' '\n' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | grep -v '^$')
printf '%s\n' "$names" | grep -qxF "$author" && gl_err E_SELF_APPROVE "the author cannot review their own change"
reviewer_count=$(printf '%s\n' "$names" | grep -c '[^[:space:]]')

risk=$(sed -n 's/^- Risk: *//p' "$F" | head -1)
case "$risk" in
  low|medium|high) ;;
  *) gl_err E_RISK "risk must be low|medium|high: ${risk:-empty}" ;;
esac

if [ "$risk" = high ]; then
  [ "$reviewer_count" -ge 2 ] || gl_err E_HIGH_RISK "high risk requires at least 2 reviewers"
fi

verdict=$(sed -n 's/^- Verdict: *//p' "$F" | head -1)
case "$verdict" in
  approved) ;;
  changes-requested) gl_err E_VERDICT "verdict is changes-requested: fix the findings and re-review before advancing" ;;
  *) gl_err E_VERDICT "verdict must be approved|changes-requested: ${verdict:-empty}" ;;
esac

gl_finish
