#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# map-plan gate: stories with acceptance and estimates, milestones with dates, existing ADR refs.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
. "$ROOT/skills/_shared/gate-lib.sh"

CH="${1:-}"
[ -n "$CH" ] || { echo "usage: $0 <change-dir>" >&2; exit 2; }
D="$CH/map-plan"
F="$D/stories.md"
M="$D/milestones.md"
gl_file "$F" || gl_finish
gl_file "$M"

stories=$(grep -cE '^### STORY-' "$F")
[ "$stories" -ge 1 ] || gl_err E_STORY "at least one '### STORY-' block is required"

bad=$(awk '
  /^### STORY-/ { if (blk && (!a || !e)) print id; blk = 1; id = $0; a = 0; e = 0; next }
  /^- Acceptance:/ { a = 1 }
  /^- Estimate:/ { e = 1 }
  END { if (blk && (!a || !e)) print id }
' "$F")
[ -z "$bad" ] || gl_err E_STORY "stories missing '- Acceptance:' or '- Estimate:': $bad"

over=$(sed -n 's/^- Estimate:[[:space:]]*\([0-9][0-9]*\)d.*/\1/p' "$F" | awk '$1 > 14' | head -1)
[ -z "$over" ] || gl_err E_ESTIMATE "a story estimates more than 14 days"

grep -qE '^(#+[[:space:]]*.*|- .*)[0-9]{4}-[0-9]{2}-[0-9]{2}' "$M" \
  || gl_err E_DATE "milestones.md needs a dated milestone line (## M1 - YYYY-MM-DD)"

for ref in $(grep -oE 'ADR-[0-9]{3}' "$F" | sort -u); do
  num=$(printf '%s' "$ref" | sed 's/ADR-//')
  adr_dir="$D/../map-design/adr"
  ok_ref=0
  for cand in "$adr_dir/$num"-*.md "$adr_dir/0$num"-*.md; do
    [ -e "$cand" ] && ok_ref=1 && break
  done
  [ "$ok_ref" -eq 1 ] || gl_err E_ADRREF "referenced $ref has no map-design/adr/$num-*.md (or 0$num-*.md)"
done

gl_finish
