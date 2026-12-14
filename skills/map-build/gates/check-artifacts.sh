#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# map-build gate: build record fields and commit id format.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
. "$ROOT/skills/_shared/gate-lib.sh"

CH="${1:-}"
[ -n "$CH" ] || { echo "usage: $0 <change-dir>" >&2; exit 2; }
F="$CH/map-build/build.md"
gl_file "$F" || gl_finish

for k in commit lockfile "Build command" "release id"; do
  gl_field "$F" "$k"
done

commit=$(sed -n 's/^- commit: *//p' "$F" | head -1)
printf '%s' "$commit" | grep -qE '^([0-9a-f]{40}|HEAD)$' \
  || gl_err E_COMMIT "commit must be a 40 char sha or HEAD: ${commit:-empty}"
if [ -n "$commit" ] && [ "$commit" != HEAD ]; then
  git -C "$ROOT" rev-parse --verify --quiet "${commit}^{commit}" >/dev/null 2>&1 \
    || gl_err E_COMMIT "commit does not exist in this repository: $commit"
fi

lockfile=$(sed -n 's/^- lockfile: *//p' "$F" | head -1)
if [ "$lockfile" != none ]; then
  [ -e "$ROOT/$lockfile" ] || gl_err E_FILE "lockfile does not exist in the repository: $lockfile"
fi

gl_finish
