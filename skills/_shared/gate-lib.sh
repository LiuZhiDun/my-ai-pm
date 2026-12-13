#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Shared helpers for stage gates. Only provides check tools; verdicts live in each gate.
set -uo pipefail

GL_FAIL=0
gl_err() { printf 'FAIL [%s] %s\n' "$1" "$2" >&2; GL_FAIL=1; }

gl_file() {
  if [ ! -f "$1" ]; then gl_err E_FILE "missing file: $1"; return 1; fi
}

gl_section() {
  grep -qE "^##[[:space:]]+$2([[:space:]]|$)" "$1" || gl_err E_SECTION "$1 missing section '## $2'"
}

gl_section_body() {
  awk -v s="$2" '
    /^##[[:space:]]/ { inb = ($0 ~ ("^##[[:space:]]+" s "([[:space:]]|$)")); next }
    inb { print }
  ' "$1"
}

gl_nonempty() {
  [ -n "$(printf '%s' "$1" | tr -d '[:space:]')" ] || gl_err E_EMPTY "$2 is empty"
}

# Requires a non-empty "- key: value" field.
gl_field() {
  grep -qE "^-[[:space:]]+$2:[[:space:]]*[^[:space:]]" "$1" || gl_err E_FIELD "$1 missing or empty field: $2"
}

gl_finish() {
  if [ "$GL_FAIL" -eq 0 ]; then
    printf 'OK %s\n' "$(basename "$(dirname "$(dirname "$0")")")"
  fi
  exit "$GL_FAIL"
}
