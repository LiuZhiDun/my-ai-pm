#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# map-design gate: six sections, at least two alternatives with trade-offs, ADR status and consequences.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
. "$ROOT/skills/_shared/gate-lib.sh"

CH="${1:-}"
[ -n "$CH" ] || { echo "usage: $0 <change-dir>" >&2; exit 2; }
D="$CH/map-design"
F="$D/design.md"
gl_file "$F" || gl_finish

for s in "Background and scope" Goals "Non-goals" Approach Alternatives "Cross-cutting concerns"; do
  gl_section "$F" "$s"
done

alts=$(gl_section_body "$F" Alternatives)
[ "$(printf '%s\n' "$alts" | grep -cE '^### ')" -ge 2 ] || gl_err E_ALT "Alternatives needs at least 2 entries (### ...)"
printf '%s\n' "$alts" | grep -qiE 'trade-?off|cost|drawback' || gl_err E_ALT "Alternatives must state a trade-off or cost"

found=0
for a in "$D"/adr/*.md; do
  [ -e "$a" ] || continue
  found=1
  grep -qE '^Status:[[:space:]]*(proposed|accepted|rejected|deprecated|superseded)' "$a" \
    || gl_err E_ADR "$a has a missing or invalid Status"
  for sec in Context Decision Consequences; do
    body=$(gl_section_body "$a" "$sec")
    [ -n "$(printf '%s' "$body" | tr -d '[:space:]')" ] || gl_err E_ADR "$a has an empty $sec section"
  done
done
[ "$found" -eq 1 ] || gl_err E_ADR "missing ADR: $D/adr/NNN-*.md"

gl_finish
