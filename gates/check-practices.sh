#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Practice library gate: required docs and links, rule shape and IDs, pack metadata and stage checklists.
set -uo pipefail

usage() {
  printf 'usage: bash gates/check-practices.sh [--root DIR]\n'
}

root=""
while [ $# -gt 0 ]; do
  case "$1" in
    --root)
      [ $# -ge 2 ] || { printf 'FAIL [E_PRACTICE_FILE] --root needs a directory\n' >&2; exit 2; }
      root=$2
      shift 2
      ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done

if [ -z "$root" ]; then
  root=$(cd "$(dirname "$0")/.." && pwd) || exit 2
else
  root=$(cd "$root" 2>/dev/null && pwd) || {
    printf 'FAIL [E_PRACTICE_FILE] --root directory does not exist\n' >&2
    exit 2
  }
fi

fail=0
err() {
  printf 'FAIL [%s] %s\n' "$1" "$2" >&2
  fail=1
}

# Every stage has one detailed guide; coding is the shared cross-cutting guide.
guides=(coding discover design plan build review test release operate retro)

missing_guides=""
for name in "${guides[@]}"; do
  rel="docs/practices/universal/$name.md"
  if [ ! -f "$root/$rel" ]; then
    err E_PRACTICE_FILE "$rel is missing; add the required stage guide at that path"
    missing_guides="$missing_guides $name"
  fi
done

rel="docs/practices/README.md"
if [ ! -f "$root/$rel" ]; then
  err E_PRACTICE_FILE "$rel is missing; add the practice hub that links every guide and pack"
fi
packs=(python typescript-javascript _template)
for name in "${packs[@]}"; do
  rel="docs/practices/packs/$name.md"
  if [ ! -f "$root/$rel" ]; then
    err E_PRACTICE_FILE "$rel is missing; add the required pack or template at that path"
  fi
done

# Hub links are checked against the canonical relative paths. Optional ./ and
# an in-page fragment are accepted so ordinary Markdown linking styles work.
hub="$root/docs/practices/README.md"
if [ -f "$hub" ]; then
  for name in "${guides[@]}"; do
    [ -f "$root/docs/practices/universal/$name.md" ] || continue
    grep -qE "\]\((\\./)?universal/$name\.md(#[^)]*)?\)" "$hub" \
      || err E_PRACTICE_INDEX "docs/practices/README.md does not link universal/$name.md; add that relative Markdown link to the hub"
  done
  for name in "${packs[@]}"; do
    [ -f "$root/docs/practices/packs/$name.md" ] || continue
    grep -qE "\]\((\\./)?packs/$name\.md(#[^)]*)?\)" "$hub" \
      || err E_PRACTICE_INDEX "docs/practices/README.md does not link packs/$name.md; add that relative Markdown link to the hub"
  done
  # Any additional real pack must also be discoverable from the hub.
  for f in "$root"/docs/practices/packs/*.md; do
    [ -f "$f" ] || continue
    name=$(basename "$f" .md)
    case " ${packs[*]} " in
      *" $name "*) continue ;;
    esac
    grep -qE "\]\((\\./)?packs/$name\.md(#[^)]*)?\)" "$hub" \
      || err E_PRACTICE_INDEX "docs/practices/README.md does not link packs/$name.md; link the new pack from the hub"
  done
fi

check_pack() {
  f=$1
  rel=${f#"$root/"}
  meta=()
  while IFS= read -r line; do
    meta+=("$line")
    [ "${#meta[@]}" -eq 4 ] && break
  done < <(awk '/^##[[:space:]]/{exit} /^- /{print; n++; if (n == 4) exit}' "$f")
  keys=(pack status applies-when source)
  for i in 0 1 2 3; do
    key=${keys[$i]}
    line=${meta[$i]:-}
    if ! printf '%s\n' "$line" | grep -qE "^- $key:[[:space:]]*[^[:space:]]"; then
      err E_PRACTICE_PACK "$rel must have '- $key: <non-empty>' as bullet $((i + 1)); restore the four required metadata bullets in order"
    fi
  done
  pack_value=$(printf '%s\n' "${meta[0]:-}" | sed -nE 's/^- pack:[[:space:]]*([^[:space:]]+).*/\1/p')
  expected=$(basename "$f" .md)
  if [ -n "$pack_value" ] && [ "$pack_value" != "$expected" ]; then
    err E_PRACTICE_PACK "$rel declares pack '$pack_value' but its file name is '$expected.md'; make the id match the file name"
  fi
  status_value=$(printf '%s\n' "${meta[1]:-}" | sed -nE 's/^- status:[[:space:]]*([^[:space:]]+).*/\1/p')
  if [ -n "$status_value" ] && [ "$status_value" != seed ] && [ "$status_value" != stable ]; then
    err E_PRACTICE_PACK "$rel status is '$status_value'; use seed or stable"
  fi
}

finish_rule() {
  [ "$in_rule" -eq 1 ] || return 0
  missing=""
  [ "$has_do" -eq 1 ] || missing="$missing Do"
  [ "$has_check" -eq 1 ] || missing="$missing Check"
  [ "$has_example" -eq 1 ] || missing="$missing Example-or-Counter-example"
  if [ -n "$missing" ]; then
    err E_PRACTICE_RULE "$rel rule '$id' is missing non-empty field(s):$missing; add a '- **Do:**', '- **Check:**' and one labeled example bullet with real content"
  fi
  in_rule=0
}

declare -A id_owner=()

check_guide() {
  f=$1
  rel=${f#"$root/"}
  rule_count=0
  in_rule=0
  id=""
  has_do=0
  has_check=0
  has_example=0
  while IFS= read -r line || [ -n "$line" ]; do
    if [[ "$line" =~ ^###[[:space:]] ]]; then
      finish_rule
      rule_count=$((rule_count + 1))
      if [[ "$line" =~ ^###[[:space:]]+([A-Z]+-[0-9]{2})[[:space:]]+[^[:space:]].*$ ]]; then
        id=${BASH_REMATCH[1]}
        in_rule=1
        has_do=0
        has_check=0
        has_example=0
        if [ -n "${id_owner[$id]:-}" ]; then
          err E_PRACTICE_ID "$rel repeats rule ID '$id' (already defined in ${id_owner[$id]}); make every rule ID globally unique"
        else
          id_owner[$id]=$rel
        fi
      else
        id=""
        in_rule=0
        err E_PRACTICE_ID "$rel has malformed rule heading '$line'; use '### PREFIX-01 Actionable title' with an uppercase prefix and two-digit number"
      fi
    elif [[ "$line" =~ ^##[[:space:]] ]]; then
      finish_rule
    elif [ "$in_rule" -eq 1 ]; then
      if [[ "$line" =~ ^-\ \*\*Do:\*\*[[:space:]]+[^[:space:]] ]]; then has_do=1; fi
      if [[ "$line" =~ ^-\ \*\*Check:\*\*[[:space:]]+[^[:space:]] ]]; then has_check=1; fi
      if [[ "$line" =~ ^-\ \*\*Example:\*\*[[:space:]]+[^[:space:]] ]]; then has_example=1; fi
      if [[ "$line" =~ ^-\ \*\*Counter-example:\*\*[[:space:]]+[^[:space:]] ]]; then has_example=1; fi
    fi
  done < "$f"
  finish_rule
  if [ "$rule_count" -eq 0 ]; then
    err E_PRACTICE_ID "$rel contains no rule headings; add at least one '### PREFIX-01 Actionable title' rule"
  fi
  last_h2=$(grep '^##[[:space:]]' "$f" | sed 's/[[:space:]]*$//' | tail -n 1)
  if [ "$last_h2" != "## Sources and ownership" ]; then
    err E_PRACTICE_RULE "$rel must end with '## Sources and ownership'; restore that closing section after its rules"
  else
    ownership=$(awk '/^##[[:space:]]+Sources and ownership/{found=1; next} found{print}' "$f" | tr -d '[:space:]')
    if [ -z "$ownership" ]; then
      err E_PRACTICE_RULE "$rel has an empty Sources and ownership section; state the original-synthesis provenance and MIT license"
    fi
  fi
}

for f in "$root"/docs/practices/universal/*.md; do
  [ -f "$f" ] || continue
  check_guide "$f"
done

for f in "$root"/docs/practices/packs/*.md; do
  [ -f "$f" ] || continue
  [ "$(basename "$f")" = _template.md ] && continue
  check_pack "$f"
  check_guide "$f"
done

# Every stage skill keeps 4-6 checks in its Local practices section. A check
# cites the guide rule's ID and exact title; build and review also point to coding.
stage_specs=(
  "map-discover:discover"
  "map-design:design"
  "map-plan:plan"
  "map-build:build"
  "map-review:review"
  "map-test:test"
  "map-release:release"
  "map-operate:operate"
  "map-retro:retro"
)
for spec in "${stage_specs[@]}"; do
  skill=${spec%%:*}
  guide=${spec##*:}
  rel="skills/$skill/SKILL.md"
  f="$root/$rel"
  if [ ! -f "$f" ]; then
    err E_PRACTICE_FILE "$rel is missing; restore the stage skill that points to docs/practices/universal/$guide.md"
    continue
  fi
  grep -qE '^##[[:space:]]+Local practices[[:space:]]*$' "$f" \
    || err E_PRACTICE_INDEX "$rel has no '## Local practices' section; restore the stage checklist heading"
  section=$(awk '/^##[[:space:]]+Local practices[[:space:]]*$/{inbody=1; next} inbody && /^##[[:space:]]/{exit} inbody{print}' "$f")
  printf '%s\n' "$section" | grep -qF "docs/practices/universal/$guide.md" \
    || err E_PRACTICE_INDEX "$rel does not point to its assigned guide docs/practices/universal/$guide.md; add that path to the checklist"
  allowed=("$guide")
  case "$skill" in
    map-build|map-review)
      allowed+=(coding)
      printf '%s\n' "$section" | grep -qF 'docs/practices/universal/coding.md' \
        || err E_PRACTICE_INDEX "$rel does not point to docs/practices/universal/coding.md; add the shared coding guide to its Local practices section" ;;
  esac
  check_count=0
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    check_count=$((check_count + 1))
    if [[ "$line" =~ ^-\ \*\*([A-Z]+-[0-9]{2})\ —\ (.*)\.\*\* ]]; then
      rule_id=${BASH_REMATCH[1]}
      rule_title=${BASH_REMATCH[2]}
      found=0
      for allowed_guide in "${allowed[@]}"; do
        if grep -qxF -- "### $rule_id $rule_title" "$root/docs/practices/universal/$allowed_guide.md" 2>/dev/null; then
          found=1
          break
        fi
      done
      if [ "$found" -eq 0 ]; then
        err E_PRACTICE_ID "$rel Local practices cites '$rule_id — $rule_title', which is not an exact rule heading in its linked guide(s); copy the guide's ID and title or fix the pointer"
      fi
    else
      err E_PRACTICE_ID "$rel has a malformed Local practices bullet '$line'; use '- **ID — Guide rule title.** Short action'"
    fi
  done < <(printf '%s\n' "$section" | grep -E '^- ' || true)
  if [ "$check_count" -lt 4 ] || [ "$check_count" -gt 6 ]; then
    err E_PRACTICE_INDEX "$rel Local practices has $check_count checks; include 4-6 checks that name valid rules from its guide"
  fi
done

# Every relative inline or reference-definition Markdown link in the library
# and stage skills must land on a file.
check_link_target() {
  local target=$1 file=$2 rel
  rel=${file#"$root/"}
  case "$target" in
    ''|'#'*|'/'*|http://*|https://*|mailto:*) return 0 ;;
  esac
  path=${target%%#*}
  path=${path%%\?*}
  [ -n "$path" ] || return 0
  candidate="$(dirname "$file")/$path"
  if [ ! -f "$candidate" ]; then
    err E_LINK "$rel links to '$target', but that relative path does not resolve to a file; fix the link or add the target"
  fi
}

resolve_link() {
  f=$1
  rel=${f#"$root/"}
  while IFS= read -r raw; do
    [ -n "$raw" ] || continue
    target=${raw#*](}
    target=${target%)}
    target=${target#<}
    target=${target%>}
    target=${target%%[[:space:]]*}
    check_link_target "$target" "$f"
  done < <(grep -oE '\[[^]]*\]\([^)]*\)' "$f" || true)
  while IFS= read -r raw; do
    label=${raw%%]:*}
    case "$label" in *'[^'*) continue ;; esac
    target=${raw#*\]:}
    target=${target#"${target%%[![:space:]]*}"}
    if [[ "$target" == '<'* ]]; then
      target=${target#>}
      target=${target%%>*}
    else
      target=${target%%[[:space:]]*}
    fi
    check_link_target "$target" "$f"
  done < <(grep -E '^[[:space:]]{0,3}\[[^]]+\]:' "$f" || true)
}

while IFS= read -r f; do
  [ -n "$f" ] && resolve_link "$f"
done < <(find "$root/docs/practices" -type f -name '*.md' -print 2>/dev/null | sort)

for f in "$root"/skills/map-*/SKILL.md; do
  [ -f "$f" ] || continue
  resolve_link "$f"
done

[ "$fail" -eq 0 ] && echo "OK check-practices"
exit "$fail"
