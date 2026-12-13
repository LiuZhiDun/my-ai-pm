#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Unified preflight — run before declaring work done.
# Checks: gates, clean working tree, optional deployment sync (PREFLIGHT_SYNC_TARGET).
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

fail=0

echo "== gates =="
if [ -f gates/all.sh ]; then
  bash gates/all.sh || fail=1
else
  echo "SKIP: no gates/all.sh in this repository"
fi

echo "== working tree =="
if [ -n "$(git status --short 2>/dev/null)" ]; then
  echo "FAIL: working tree not clean"
  git status --short
  fail=1
else
  echo "OK"
fi

echo "== deployment sync =="
target="${PREFLIGHT_SYNC_TARGET:-}"
if [ -z "$target" ]; then
  echo "SKIP: PREFLIGHT_SYNC_TARGET not set"
elif [ ! -d "$target" ]; then
  echo "SKIP: PREFLIGHT_SYNC_TARGET is not a directory: $target"
elif [ -z "$(git -C "$target" rev-parse HEAD 2>/dev/null)" ]; then
  echo "SKIP: PREFLIGHT_SYNC_TARGET is not a git checkout: $target"
else
  here="$(git rev-parse HEAD)"
  there="$(git -C "$target" rev-parse HEAD)"
  if [ "$here" != "$there" ]; then
    echo "FAIL: deployment copy out of sync"
    echo "  repo:    $here"
    echo "  target:  $there"
    fail=1
  else
    echo "OK: $there"
  fi
fi

echo "== reminder =="
echo "If you changed runtime assets or host integration, reload/rebuild them before testing."

if [ "$fail" -eq 0 ]; then
  echo
  echo "OK preflight"
  exit 0
fi
echo
echo "FAIL preflight"
exit 1