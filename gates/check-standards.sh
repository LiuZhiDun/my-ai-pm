#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Standards baseline gate: seven non-empty domains and a design-skill reference.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

fail=0
F=docs/STANDARDS.md
if [ ! -f "$F" ]; then
  echo "FAIL [E_STANDARD] missing $F" >&2
  exit 1
fi

for d in coding security quality privacy opensource design crypto; do
  if ! grep -qE "^##[[:space:]]+$d[[:space:]]*$" "$F"; then
    echo "FAIL [E_STANDARD] $F missing domain heading '## $d'" >&2
    fail=1
    continue
  fi
  body=$(awk -v d="$d" '
    /^###[[:space:]]/ { inb = 0; next }
    /^##[[:space:]]/ {
      h=$0; sub(/^##[[:space:]]+/, "", h); sub(/[[:space:]]+$/, "", h)
      inb = (h == d); next
    }
    inb { print }
  ' "$F")
  if [ -z "$(printf '%s' "$body" | tr -d '[:space:]')" ]; then
    echo "FAIL [E_STANDARD] $F domain '$d' is empty" >&2
    fail=1
  fi
done

grep -q 'docs/STANDARDS.md' skills/map-design/SKILL.md \
  || { echo "FAIL [E_STANDARD] skills/map-design/SKILL.md does not reference docs/STANDARDS.md" >&2; fail=1; }

[ "$fail" -eq 0 ] && echo "OK check-standards"
exit "$fail"
