#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Repository self-check entry point: runs gates/check-*.sh in order.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

fail=0
for g in gates/check-*.sh; do
  [ -e "$g" ] || continue
  printf '\n== %s\n' "$g"
  bash "$g" || fail=1
done

if [ "$fail" -eq 0 ]; then
  echo
  echo "OK all"
else
  echo
  echo "FAIL all"
fi
exit "$fail"
