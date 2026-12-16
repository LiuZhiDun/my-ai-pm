#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# map-design gate: seven sections, at least two alternatives with trade-offs, ADR status and consequences.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
. "$ROOT/skills/_shared/gate-lib.sh"

CH="${1:-}"
[ -n "$CH" ] || { echo "usage: $0 <change-dir>" >&2; exit 2; }
D="$CH/map-design"
F="$D/design.md"
gl_file "$F" || gl_finish

for s in "Background and scope" Goals "Non-goals" Approach Alternatives "Cross-cutting concerns" "Standards baseline"; do
  gl_section "$F" "$s"
done

alts=$(gl_section_body "$F" Alternatives)
[ "$(printf '%s\n' "$alts" | grep -cE '^### ')" -ge 2 ] || gl_err E_ALT "Alternatives needs at least 2 entries (### ...)"
printf '%s\n' "$alts" | grep -qiE 'trade-?off|cost|drawback' || gl_err E_ALT "Alternatives must state a trade-off or cost"

baseline=$(gl_section_body "$F" "Standards baseline")
if ! err=$(printf '%s\n' "$baseline" | awk -F'|' '
  function trim(x) { gsub(/^[ \t]+/, "", x); gsub(/[ \t]+$/, "", x); return x }
  /^[ \t]*$/ { next }
  /^[ \t]*-[ \t]/ {
    if (NF != 4) { print "row must have four |-separated fields: " $0; bad=1; next }
    d=$1; sub(/^[ \t]*-[ \t]*/, "", d); d=trim(d)
    app=trim($2); std=trim($3); why=trim($4)
    if (d !~ /^(coding|security|quality|privacy|opensource|design|crypto)$/) { print "unknown domain: " d; bad=1; next }
    if (seen[d]++) { print "duplicate domain: " d; bad=1; next }
    if (app != "yes" && app != "no") { print "applies must be yes or no for " d; bad=1; next }
    if (app == "yes" && (std == "" || std == "-" || toupper(std) == "N/A")) { print "yes row needs a concrete standard: " d; bad=1; next }
    if (app == "no" && (why == "" || why == "-")) { print "no row needs a reason: " d; bad=1; next }
    count++; next
  }
  { print "unexpected line in Standards baseline: " $0; bad=1 }
  END {
    if (count != 7) { print "expected 7 domain rows, found " count; bad=1 }
    exit bad
  }
'); then
  gl_err E_STANDARD "Standards baseline: $err"
fi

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
