#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Meta gate: every E_* code emitted by gates or the lifecycle is documented.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

doc="docs/LIFECYCLE.md"
used=$(grep -rhoE 'E_[A-Z_]+' bin skills/*/gates gates/*.sh 2>/dev/null | sort -u)
missing=""
for code in $used; do
  grep -q "\`$code\`" "$doc" || missing="$missing $code"
done

if [ -n "$missing" ]; then
  printf 'FAIL [E_DOC] undocumented error codes:%s\n' "$missing" >&2
  printf 'fix: add the code and its trigger to %s\n' "$doc" >&2
  exit 1
fi

echo "OK check-error-codes"
