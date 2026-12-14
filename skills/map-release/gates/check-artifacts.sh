#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# map-release gate: semver, date, canary, rollback and changelog.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
. "$ROOT/skills/_shared/gate-lib.sh"

CH="${1:-}"
[ -n "$CH" ] || { echo "usage: $0 <change-dir>" >&2; exit 2; }
F="$CH/map-release/release.json"
C="$CH/map-release/CHANGELOG.md"
gl_file "$F" || gl_finish
gl_file "$C"

version=$(sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$F" | head -1)
printf '%s' "$version" | grep -qE '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-[0-9A-Za-z.-]+)?$' \
  || gl_err E_SEMVER "version is not SemVer 2.0.0: ${version:-empty}"

for k in version date bump canary rollback; do
  grep -q "\"$k\"" "$F" || gl_err E_FIELD "release.json is missing $k"
done

bump=$(sed -n 's/.*"bump"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$F" | head -1)
case "$bump" in
  major|minor|patch) ;;
  *) gl_err E_SEMVER "bump must be major|minor|patch: ${bump:-empty}" ;;
esac

date=$(sed -n 's/.*"date"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$F" | head -1)
printf '%s' "$date" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' || gl_err E_DATE "date must be YYYY-MM-DD: ${date:-empty}"
[ "$(date -d "$date" +%F 2>/dev/null)" = "$date" ] || gl_err E_DATE "date is not a real calendar date: ${date:-empty}"

object_keys() {
  awk -v key="$1" '
    $0 ~ "\"" key "\"[[:space:]]*:" { inb = 1 }
    inb { print }
    inb && /}/ { exit }
  ' "$F"
}
canary=$(object_keys canary)
for k in percent duration metric threshold; do
  printf '%s' "$canary" | grep -q "\"$k\"" || gl_err E_CANARY "canary is missing $k"
done
rollback=$(object_keys rollback)
for k in trigger action owner; do
  printf '%s' "$rollback" | grep -q "\"$k\"" || gl_err E_ROLLBACK "rollback is missing $k"
done

grep -qF "## [$version]" "$C" || gl_err E_CHANGELOG "CHANGELOG.md is missing the '## [$version]' section"

gl_finish
