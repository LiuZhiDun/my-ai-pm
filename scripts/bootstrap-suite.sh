#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# Install the lifecycle suite into another repository.
#
# Usage:
#   bash scripts/bootstrap-suite.sh --target DIR [--force]
#
# Copies the runtime pieces a host repository needs:
#   bin/lifecycle.sh, skills/ (all map-* skills), docs/LIFECYCLE.md, docs/STANDARDS.md
# Appends a "changes/" ignore rule and an AGENTS.md section (idempotent).
# Existing files are left untouched unless --force is given.

set -euo pipefail

src=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
marker='<!-- lifecycle-suite -->'

die() { printf 'bootstrap-suite: %s\n' "$*" >&2; exit 1; }

usage() {
  sed -n '5,11p' "$0" | sed 's/^# \{0,1\}//'
}

target=""
force=0
while [ $# -gt 0 ]; do
  case "$1" in
    --target)
      [ $# -ge 2 ] || die "--target needs a directory"
      target=$2
      shift 2
      ;;
    --force) force=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done

[ -n "$target" ] || die "usage: bash scripts/bootstrap-suite.sh --target DIR [--force]"
[ -d "$target" ] || die "target directory does not exist: $target"
target=$(cd "$target" && pwd)
[ "$target" != "$src" ] || die "target is the suite repository itself; nothing to do"

copy_file() {
  local rel="$1" s d
  s="$src/$rel"
  d="$target/$rel"
  [ -e "$s" ] || return 0
  mkdir -p "$(dirname "$d")"
  if [ -e "$d" ]; then
    if cmp -s "$s" "$d"; then return 0; fi
    if [ "$force" -eq 1 ]; then
      cp "$s" "$d"
      printf 'updated %s\n' "$rel"
    else
      printf 'WARN: %s differs; left unchanged (use --force to overwrite)\n' "$rel"
    fi
    return 0
  fi
  cp "$s" "$d"
  printf 'added %s\n' "$rel"
}

copy_tree() {
  local rel="$1" f
  while IFS= read -r f; do
    copy_file "${f#"$src"/}"
  done < <(find "$src/$rel" -type f | sort)
}

copy_tree bin
copy_tree skills
copy_file docs/LIFECYCLE.md
copy_file docs/STANDARDS.md

gi="$target/.gitignore"
if [ ! -f "$gi" ]; then
  printf '# ---- lifecycle suite state (local) ----\nchanges/\n' > "$gi"
  printf 'added .gitignore (changes/)\n'
elif ! grep -qx 'changes/' "$gi"; then
  printf '\n# ---- lifecycle suite state (local) ----\nchanges/\n' >> "$gi"
  printf 'appended changes/ to .gitignore\n'
fi

agents="$target/AGENTS.md"
if [ ! -f "$agents" ] || ! grep -qF "$marker" "$agents"; then
  {
    printf '\n## Lifecycle suite (map-*)\n\n'
    printf '%s\n' "$marker"
    printf 'This repository runs the nine-stage lifecycle suite: rules in `docs/LIFECYCLE.md`, standards baseline in `docs/STANDARDS.md`, skills in `skills/map-*`.\n\n'
    printf '%s\n' '- Before any action run `bash bin/lifecycle.sh status`; with no change in progress use the printed `start` command, never invent artifacts.'
    printf '%s\n' '- A stage is done only when `bash bin/lifecycle.sh check <id>` exits 0; then run `advance`.' 
    printf '%s\n' '- Missing `changes/<id>/state.json`: `bash bin/lifecycle.sh adopt <id>` rebuilds it from existing artifacts.'
    printf '%s\n' '- The existing `scripts/preflight.sh` still gates hand-off: the suite decides the stage, preflight decides shippability; both must be green.'
  } >> "$agents"
  printf 'appended lifecycle section to AGENTS.md\n'
fi

printf 'suite installed into %s\n' "$target"
printf 'next: (cd %s && bash bin/lifecycle.sh status)\n' "$target"
