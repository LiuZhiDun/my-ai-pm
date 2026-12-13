#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Open-source compliance: LICENSE, script SPDX headers, external link registry, secret scan.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

fail=0
grep -q 'MIT License' LICENSE || { echo "FAIL [E_LICENSE] LICENSE is not MIT" >&2; fail=1; }

while IFS= read -r f; do
  head -3 "$f" | grep -q 'SPDX-License-Identifier: MIT' || { echo "FAIL [E_SPDX] $f has no SPDX header" >&2; fail=1; }
done < <(find . -path ./.git -prune -o -type f -name '*.sh' -print)

while IFS= read -r url; do
  [ -n "$url" ] || continue
  grep -qF "$url" docs/ATTRIBUTION.md || { echo "FAIL [E_ATTRIBUTION] external link not registered: $url" >&2; fail=1; }
done < <(find . -path ./.git -prune -o -path ./examples -prune -o -path ./docs -prune -o -type f -name '*.md' -print \
  | grep -vE '^\./gates/' \
  | xargs -r grep -hoE 'https?://[^ )>`"]+' | sed 's/[.,;:]$//' | sort -u)

hits=$(grep -rnE 'ghp_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}|/home/[a-z0-9_-]+/|/Users/[a-z0-9_-]+/' \
  --include='*.md' --include='*.sh' --include='*.json' . --exclude-dir=.git --exclude-dir=gates || true)
if [ -n "$hits" ]; then
  echo "FAIL [E_SECRET] suspected secret or absolute personal path:" >&2
  printf '%s\n' "$hits" >&2
  fail=1
fi

[ "$fail" -eq 0 ] && echo "OK check-open-source"
exit "$fail"
