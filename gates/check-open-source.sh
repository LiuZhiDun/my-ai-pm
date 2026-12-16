#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Open-source compliance: LICENSE, SPDX headers, link registry, license propagation, secret scan.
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
done < <(find . -path ./.git -prune -o -path ./examples -prune -o -type f -name '*.md' -print \
  | grep -vE '^\./gates/' \
  | xargs -r grep -hoE 'https?://[^ )>`"]+' | sed 's/[.,;:]$//' | sort -u)

license_allowed() {
  case "$1" in
    "MIT"|"Apache-2.0"|"GPL-2.0-only"|"CC-BY-3.0"|"CC-BY-4.0"|"CC-BY-SA-4.0"|\
    "Community-Spec-1.0"|"Public domain"|"Public statute"|"EU legal act"|\
    "Own repository (MIT)"|"Referenced only (copyrighted)"|"Referenced only (unverified)")
      return 0 ;;
    *) return 1 ;;
  esac
}

while IFS='|' read -r _ source url lic used _; do
  if [ -z "${url:-}" ] || ! printf '%s' "$url" | grep -qE 'https?://'; then
    continue
  fi
  source=$(printf '%s' "$source" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  lic=$(printf '%s' "$lic" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  if [ -z "$lic" ] || ! license_allowed "$lic"; then
    echo "FAIL [E_ATTRIBUTION] attribution license class must use the controlled vocabulary: ${lic:-empty} (source: $source)" >&2
    fail=1
  fi
done < <(grep -E '^\|.*https?://' docs/ATTRIBUTION.md)

tmp=$(mktemp -d) || { echo "FAIL [E_LICENSE] cannot create temp dir" >&2; exit 1; }
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bootstrap-target"
printf 'adopter license\n' > "$tmp/bootstrap-target/LICENSE"
if bash scripts/bootstrap-suite.sh --target "$tmp/bootstrap-target" >/dev/null; then
  cmp -s LICENSE "$tmp/bootstrap-target/docs/LIFECYCLE-SUITE-LICENSE.txt" \
    || { echo "FAIL [E_LICENSE] bootstrap did not copy the suite LICENSE to docs/LIFECYCLE-SUITE-LICENSE.txt" >&2; fail=1; }
  grep -qx 'adopter license' "$tmp/bootstrap-target/LICENSE" \
    || { echo "FAIL [E_LICENSE] bootstrap changed the adopter LICENSE" >&2; fail=1; }
  grep -qF 'docs/LIFECYCLE-SUITE-LICENSE.txt' "$tmp/bootstrap-target/AGENTS.md" \
    || { echo "FAIL [E_LICENSE] bootstrap AGENTS.md does not reference docs/LIFECYCLE-SUITE-LICENSE.txt" >&2; fail=1; }
else
  echo "FAIL [E_LICENSE] bootstrap smoke test failed" >&2
  fail=1
fi

mkdir -p "$tmp/skills-target"
if bash scripts/install-dsh-skills.sh --target "$tmp/skills-target" >/dev/null; then
  cmp -s LICENSE "$tmp/skills-target/LICENSE.lifecycle-suite" \
    || { echo "FAIL [E_LICENSE] skill installer did not copy LICENSE.lifecycle-suite" >&2; fail=1; }
  for skill in "$tmp/skills-target"/*/SKILL.md; do
    grep -qF 'MIT' "$skill" && grep -qF 'Copyright (c) 2026 LiuZhiDun' "$skill" \
      && grep -qF 'LICENSE.lifecycle-suite' "$skill" \
      || { echo "FAIL [E_LICENSE] installed skill lacks the MIT license notice: $skill" >&2; fail=1; }
  done
else
  echo "FAIL [E_LICENSE] skill installer smoke test failed" >&2
  fail=1
fi

hits=$(grep -rnE 'ghp_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}|/home/[a-z0-9_-]+/|/Users/[a-z0-9_-]+/' \
  --include='*.md' --include='*.sh' --include='*.json' . --exclude-dir=.git --exclude-dir=gates || true)
if [ -n "$hits" ]; then
  echo "FAIL [E_SECRET] suspected secret or absolute personal path:" >&2
  printf '%s\n' "$hits" >&2
  fail=1
fi

[ "$fail" -eq 0 ] && echo "OK check-open-source"
exit "$fail"
