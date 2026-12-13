#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Validates skills/*/SKILL.md: frontmatter, name, status, sections, length, active rules.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

fail=0
for dir in skills/*/; do
  case "$dir" in
    skills/_*) continue ;;
  esac
  f="$dir/SKILL.md"
  [ -f "$f" ] || continue
  name=$(basename "$dir")
  front=$(awk 'NR==1 && $0 != "---" { exit } NR>1 && $0 == "---" { exit } NR>1 { print }' "$f")
  if [ -z "$front" ]; then
    echo "FAIL [E_FRONTMATTER] $f has no YAML frontmatter" >&2
    fail=1
    continue
  fi
  fname=$(printf '%s\n' "$front" | sed -n 's/^name:[[:space:]]*//p' | head -1 | tr -d '"')
  desc=$(printf '%s\n' "$front" | sed -n 's/^description:[[:space:]]*//p' | head -1 | tr -d '"')
  status=$(printf '%s\n' "$front" | sed -n 's/^[[:space:]]*status:[[:space:]]*//p' | head -1 | tr -d '"')
  [ "$fname" = "$name" ] || { echo "FAIL [E_NAME] $f name=$fname does not match directory $name" >&2; fail=1; }
  [ -n "$desc" ] || { echo "FAIL [E_DESC] $f has no description" >&2; fail=1; }
  if [ "$(printf '%s' "$desc" | wc -c)" -gt 1024 ]; then
    echo "FAIL [E_DESC] $f description exceeds 1024 characters" >&2
    fail=1
  fi
  case "$status" in
    draft|active) ;;
    *) echo "FAIL [E_STATUS] $f status must be draft|active (got: ${status:-empty})" >&2; fail=1 ;;
  esac
  for s in Trigger Input Steps Criteria Counter-examples Self-check Changelog; do
    grep -qE "^##[[:space:]]+$s([[:space:]]|$)" "$f" || { echo "FAIL [E_SECTION] $f missing '## $s'" >&2; fail=1; }
  done
  lines=$(wc -l < "$f")
  [ "$lines" -le 500 ] || { echo "FAIL [E_TOO_LONG] $f has $lines lines, limit is 500" >&2; fail=1; }
  if [ "$status" = active ]; then
    body=$(awk '/^##[[:space:]]+Self-check/{f=1;next} /^##[[:space:]]/{f=0} f' "$f")
    [ -n "$(printf '%s' "$body" | tr -d '[:space:]')" ] || { echo "FAIL [E_SELFCHECK] $f is active but Self-check is empty" >&2; fail=1; }
    ls "$dir"gates/*.sh >/dev/null 2>&1 || { echo "FAIL [E_GATE] $f is active but has no gates/*.sh" >&2; fail=1; }
  fi
done

# Hygiene: no CR bytes in text files, no bash syntax errors.
while IFS= read -r f; do
  if grep -q $'\r' "$f" 2>/dev/null; then
    echo "FAIL [E_CRLF] $f contains CR bytes" >&2
    fail=1
  fi
done < <(find . -path ./.git -prune -o -type f \( -name '*.md' -o -name '*.sh' -o -name '*.json' -o -name '*.yml' -o -name '*.yaml' -o -name '.gitattributes' \) -print)
while IFS= read -r f; do
  bash -n "$f" || { echo "FAIL [E_SYNTAX] $f has a bash syntax error" >&2; fail=1; }
done < <(find . -path ./.git -prune -o -type f -name '*.sh' -print)

[ "$fail" -eq 0 ] && echo "OK check-skill-structure"
exit "$fail"
