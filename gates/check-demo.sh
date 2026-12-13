#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Runs every stage gate against examples/demo-001 so the gates themselves stay usable.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

DEMO=examples/demo-001
[ -d "$DEMO" ] || { echo "FAIL [E_DEMO] missing $DEMO" >&2; exit 1; }

fail=0
for s in skills/0[1-9]-*/gates/check-*.sh; do
  [ -e "$s" ] || continue
  printf -- '-- %s\n' "$s"
  bash "$s" "$DEMO" || fail=1
done

[ "$fail" -eq 0 ] && echo "OK check-demo"
exit "$fail"
