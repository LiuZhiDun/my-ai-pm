#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# map-test gate: criteria per case, unit/e2e balance, junit without failures.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
. "$ROOT/skills/_shared/gate-lib.sh"

CH="${1:-}"
[ -n "$CH" ] || { echo "usage: $0 <change-dir>" >&2; exit 2; }
T="$CH/map-test/test.md"
J="$CH/map-test/junit.xml"
gl_file "$T" || gl_finish
gl_file "$J"

cases=$(grep -cE '^### TC-' "$T")
[ "$cases" -ge 2 ] || gl_err E_TC "at least 2 test cases (### TC-) are required"

bads=$(awk '
  /^### TC-/ { if (blk && !c) print id; blk = 1; id = $0; c = 0; next }
  /^- Criteria:/ { c = 1 }
  END { if (blk && !c) print id }
' "$T")
[ -z "$bads" ] || gl_err E_TC "cases missing '- Criteria:': $bads"

unit=$(grep -cE '^- Level: *unit' "$T")
e2e=$(grep -cE '^- Level: *e2e' "$T")
[ "$unit" -ge 1 ] || gl_err E_LEVEL "at least 1 unit case is required"
[ "$e2e" -ge 1 ] || gl_err E_LEVEL "at least 1 e2e case is required"
[ "$e2e" -le "$unit" ] || gl_err E_LEVEL "e2e cases cannot outnumber unit cases"

suite=$(grep -m1 '<testsuite' "$J" || true)
[ -n "$suite" ] || gl_err E_JUNIT "junit.xml has no <testsuite>"
printf '%s' "$suite" | grep -qE 'failures="0"' || gl_err E_JUNIT "junit.xml needs failures=\"0\""
printf '%s' "$suite" | grep -qE 'errors="0"' || gl_err E_JUNIT "junit.xml needs errors=\"0\""
grep -qE '<(failure|error)([[:space:]>])' "$J" && gl_err E_JUNIT "junit.xml contains failure or error elements"

gl_finish
