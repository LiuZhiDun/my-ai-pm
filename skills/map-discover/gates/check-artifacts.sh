#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# map-discover gate: problem statement with seven sections and real evidence.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
. "$ROOT/skills/_shared/gate-lib.sh"

CH="${1:-}"
[ -n "$CH" ] || { echo "usage: $0 <change-dir>" >&2; exit 2; }
D="$CH/map-discover"
F="$D/problem-statement.md"
gl_file "$F" || gl_finish

for s in Customer Problem "Existing alternatives" Differentiation Evidence "Success criteria" Non-goals; do
  gl_section "$F" "$s"
done

ev=$(gl_section_body "$F" Evidence)
printf '%s\n' "$ev" | grep -q 'https\?://' || gl_err E_EVIDENCE "Evidence needs at least one http(s) link"

ng=$(gl_section_body "$F" Non-goals)
gl_nonempty "$ng" "Non-goals"

for s in Customer Problem "Success criteria"; do
  gl_section_body "$F" "$s" | grep -qiE 'all users|all scenarios|everyone' \
    && gl_err E_TOO_BROAD "$s is too broad (all users / everyone)"
done

gl_finish
