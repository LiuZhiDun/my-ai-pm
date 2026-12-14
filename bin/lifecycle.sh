#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Lifecycle state machine: status / next / start / check / advance
# Usage: bash bin/lifecycle.sh <command> [change-id]
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CHANGES="$ROOT/changes"
PHASES=(map-discover map-design map-plan map-build map-review map-test map-release map-operate map-retro)

die() { printf 'ERROR: %s\n' "$1" >&2; exit 2; }

latest_change() {
  local d
  d=$(ls -1dt "$CHANGES"/[0-9][0-9][0-9][0-9]-*/ 2>/dev/null | head -1)
  [ -n "$d" ] && basename "$d"
}

phase_index() {
  local i
  for i in "${!PHASES[@]}"; do
    if [ "${PHASES[$i]}" = "$1" ]; then echo $((i + 1)); return; fi
  done
  echo 0
}

read_phase() {
  sed -n 's/.*"phase"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$CHANGES/$1/state.json" | head -1
}

# Infer the stage from the furthest non-empty artifact directory (used when state.json is missing).
infer_phase() {
  local id="$1" d name n best="" bestn=0
  [ -d "$CHANGES/$id" ] || { printf '%s' "${PHASES[0]}"; return 0; }
  for d in "$CHANGES/$id"/*/; do
    [ -d "$d" ] || continue
    name=$(basename "$d")
    n=$(phase_index "$name")
    if [ "$n" -gt "$bestn" ] && [ -n "$(ls -A "$d" 2>/dev/null)" ]; then
      best="$name"; bestn=$n
    fi
  done
  if [ -n "$best" ]; then printf '%s' "$best"; else printf '%s' "${PHASES[0]}"; fi
}

resolve_change() {
  local id="${1:-}"
  if [ -z "$id" ]; then id=$(latest_change); fi
  if [ -z "$id" ]; then die "no change in progress; run: bash bin/lifecycle.sh start <id>"; fi
  if [ ! -f "$CHANGES/$id/state.json" ]; then die "changes/$id/state.json not found; run: bash bin/lifecycle.sh adopt $id"; fi
  printf '%s' "$id"
}

current_phase() {
  local id="$1" phase n
  phase=$(read_phase "$id")
  n=$(phase_index "$phase")
  if [ "$n" -eq 0 ]; then die "changes/$id/state.json has invalid phase: ${phase:-empty}"; fi
  printf '%s' "$phase"
}

# Artifact directories for later phases than the recorded one mean the state is stale.
check_stale() {
  local id="$1" phase="$2" n m
  n=$(phase_index "$phase")
  for ((m = n + 1; m <= ${#PHASES[@]}; m++)); do
    if [ -n "$(ls -A "$CHANGES/$id/${PHASES[$((m - 1))]}" 2>/dev/null)" ]; then
      printf 'FAIL [STALE_STATE] [E_STALE] change=%s phase=%s has artifacts in %s\n' "$id" "$phase" "${PHASES[$((m - 1))]}"
      printf 'fix: finish %s first (bash bin/lifecycle.sh next %s), or remove changes/%s/%s\n' "$phase" "$id" "$id" "${PHASES[$((m - 1))]}"
      return 1
    fi
  done
  return 0
}

cmd_status() {
  local id phase
  echo "suite: skills/SUITE.md"
  echo "entry: skills/map-lifecycle/SKILL.md"
  id=$(latest_change)
  if [ -z "$id" ]; then
    echo "NO_CHANGE"
    echo "start: bash bin/lifecycle.sh start $(date +%F)-my-change"
    return 0
  fi
  if [ ! -f "$CHANGES/$id/state.json" ]; then
    phase=$(infer_phase "$id")
    echo "change: $id"
    echo "phase:  $phase (inferred from artifacts)"
    echo "WARN [E_STATE] changes/$id/state.json is missing"
    echo "fix:   bash bin/lifecycle.sh adopt $id"
    return 0
  fi
  phase=$(current_phase "$id")
  echo "change: $id"
  echo "phase:  $phase"
  check_stale "$id" "$phase" || return 1
  echo "next:   bash bin/lifecycle.sh next $id"
}

cmd_next() {
  local id phase n
  id=$(resolve_change "${1:-}") || return 1
  phase=$(current_phase "$id")
  check_stale "$id" "$phase" || return 1
  n=$(phase_index "$phase")
  echo "phase: $phase"
  echo "skill: skills/$phase/SKILL.md"
  if [ -n "$(ls "$ROOT/skills/$phase"/gates/check-*.sh 2>/dev/null)" ]; then
    echo "check: bash bin/lifecycle.sh check $id"
  fi
  if [ "$n" -lt "${#PHASES[@]}" ]; then
    echo "after: bash bin/lifecycle.sh advance $id"
  fi
}

cmd_start() {
  local id="${1:-}"
  [ -n "$id" ] || die "usage: bash bin/lifecycle.sh start <id>"
  printf '%s' "$id" | grep -qE '^[a-z0-9][a-z0-9-]*$' || die "id must use lowercase letters, digits and hyphens: $id"
  if [ -e "$CHANGES/$id" ]; then die "changes/$id already exists"; fi
  mkdir -p "$CHANGES/$id"
  printf '{\n  "id": "%s",\n  "phase": "%s",\n  "updated": "%s"\n}\n' \
    "$id" "${PHASES[0]}" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$CHANGES/$id/state.json"
  echo "created changes/$id (phase ${PHASES[0]})"
  echo "next: bash bin/lifecycle.sh next $id"
}

run_gate() {
  local id="$1" phase="$2" gate
  gate=$(ls "$ROOT/skills/$phase"/gates/check-*.sh 2>/dev/null | head -1)
  if [ -z "$gate" ]; then die "no check-*.sh under skills/$phase/gates/"; fi
  bash "$gate" "$CHANGES/$id"
}

cmd_check() {
  local id phase rc
  id=$(resolve_change "${1:-}") || return 1
  phase=$(current_phase "$id")
  check_stale "$id" "$phase" || return 1
  echo "check: $phase"
  run_gate "$id" "$phase"
  rc=$?
  if [ "$rc" -eq 0 ]; then
    echo "PASS $phase"
  else
    echo "FAIL $phase (exit $rc)"
  fi
  return "$rc"
}

cmd_advance() {
  local id phase n next t
  id=$(resolve_change "${1:-}") || return 1
  phase=$(current_phase "$id")
  check_stale "$id" "$phase" || return 1
  if ! run_gate "$id" "$phase"; then
    echo "gate failed, cannot advance: $phase" >&2
    return 1
  fi
  n=$(phase_index "$phase")
  if [ "$n" -ge "${#PHASES[@]}" ]; then
    echo "already at last phase $phase; archive changes/$id manually after wrap-up"
    return 0
  fi
  next="${PHASES[$n]}"
  t=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  sed -i "s/\"phase\"[[:space:]]*:[[:space:]]*\"[^\"]*\"/\"phase\": \"$next\"/" "$CHANGES/$id/state.json"
  sed -i "s/\"updated\"[[:space:]]*:[[:space:]]*\"[^\"]*\"/\"updated\": \"$t\"/" "$CHANGES/$id/state.json"
  echo "advanced: $phase -> $next"
  echo "next: bash bin/lifecycle.sh next $id"
}

cmd_adopt() {
  local id="${1:-}" phase
  [ -n "$id" ] || id=$(latest_change)
  [ -n "$id" ] || die "usage: bash bin/lifecycle.sh adopt <id> [phase]"
  [ -d "$CHANGES/$id" ] || die "changes/$id not found"
  [ ! -f "$CHANGES/$id/state.json" ] || die "changes/$id/state.json already exists"
  phase="${2:-$(infer_phase "$id")}"
  [ "$(phase_index "$phase")" -gt 0 ] || die "invalid phase: $phase"
  printf '{\n  "id": "%s",\n  "phase": "%s",\n  "updated": "%s"\n}\n' \
    "$id" "$phase" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$CHANGES/$id/state.json"
  echo "adopted changes/$id (phase $phase)"
  echo "next: bash bin/lifecycle.sh next $id"
}

main() {
  local cmd="${1:-}"
  shift || true
  case "$cmd" in
    status) cmd_status ;;
    next) cmd_next "${1:-}" ;;
    start) cmd_start "${1:-}" ;;
    check) cmd_check "${1:-}" ;;
    advance) cmd_advance "${1:-}" ;;
    adopt) cmd_adopt "${1:-}" "${2:-}" ;;
    *) echo "usage: bash bin/lifecycle.sh {status|next|start|check|advance|adopt} [change-id]" >&2; exit 2 ;;
  esac
}

main "$@"
