#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# map-retro gate: nine postmortem sections, action statuses, UTC timeline, handoff.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
. "$ROOT/skills/_shared/gate-lib.sh"

CH="${1:-}"
[ -n "$CH" ] || { echo "usage: $0 <change-dir>" >&2; exit 2; }
D="$CH/map-retro"
gl_file "$D/next-cycle-input.md" || gl_finish

pm=$(ls "$D"/postmortem-*.md 2>/dev/null | head -1)
if [ -z "$pm" ]; then
  gl_err E_FILE "missing postmortem-*.md"
  gl_finish
fi

for s in Summary Impact "Root cause" Trigger Response Detection "Action items" Lessons Timeline; do
  gl_section "$pm" "$s"
done

actions=$(gl_section_body "$pm" "Action items" | grep -E '^\|')
done_rows=$(printf '%s\n' "$actions" | grep -c 'DONE')
todo_rows=$(printf '%s\n' "$actions" | grep -c 'TODO')
[ "$done_rows" -ge 1 ] || gl_err E_ACTION "action items need at least 1 DONE row"
[ "$todo_rows" -ge 1 ] || gl_err E_ACTION "action items need at least 1 TODO row"

tlines=$(gl_section_body "$pm" Timeline | grep -cE '[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}Z')
[ "$tlines" -ge 2 ] || gl_err E_TIMELINE "Timeline needs at least 2 UTC timestamps (YYYY-MM-DDTHH:MMZ)"

grep -qF "$(basename "$pm")" "$D/next-cycle-input.md" \
  || gl_err E_HANDOFF "next-cycle-input.md does not reference $(basename "$pm")"

rc=$(ls "$D"/retro-*.md 2>/dev/null | head -1)
[ -n "$rc" ] || gl_err E_FILE "missing retro-*.md"

gl_finish
