#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# The README skills block must match the skills/ directory one to one.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

if ! grep -q '<!-- skills:start -->' README.md; then
  echo "FAIL [README_DRIFT] README.md has no <!-- skills:start --> marker" >&2
  exit 1
fi

fail=0
declared=$(awk '/<!-- skills:start -->/{f=1;next} /<!-- skills:end -->/{f=0} f' README.md \
  | grep -oE 'skills/[0-9]{2}-[a-z0-9-]+/' | sed 's|skills/||; s|/$||' | sort -u)
actual=$(for d in skills/*/; do
  case "$d" in skills/_*) continue ;; esac
  if [ -f "$d/SKILL.md" ]; then basename "$d"; fi
done | sort -u)

while IFS= read -r s; do
  [ -n "$s" ] || continue
  printf '%s\n' "$declared" | grep -qxF "$s" || { echo "FAIL [README_DRIFT] $s is not listed in README" >&2; fail=1; }
done <<< "$actual"

while IFS= read -r s; do
  [ -n "$s" ] || continue
  printf '%s\n' "$actual" | grep -qxF "$s" || { echo "FAIL [README_DRIFT] README lists unknown skill $s" >&2; fail=1; }
done <<< "$declared"

[ "$fail" -eq 0 ] && echo "OK check-catalog"
exit "$fail"
