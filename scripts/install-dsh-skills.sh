#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# Install this suite's skills into a DSH skills directory.
#
# Usage:
#   bash scripts/install-dsh-skills.sh
#   bash scripts/install-dsh-skills.sh --target DIR
#   DSH_SKILLS_DIR=/path/to/skills bash scripts/install-dsh-skills.sh
#
# Default target: $DSH_SKILLS_DIR, else <home>/.dsh/skills (the DSH user skills
# root), where <home> is the WSL home or the Windows profile when the DSH
# desktop app runs on Windows. The script copies one directory per skill and
# appends a "Suite location" note so a globally installed skill still points at
# this repository for bin/ and gates/ commands. It also copies the suite MIT
# license to LICENSE.lifecycle-suite and notes it in every installed SKILL.md.
# Re-running is safe.

set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
src_dir="$repo_root/skills"
note_marker='<!-- dsh-install -->'

die() { printf 'install-dsh-skills: %s\n' "$*" >&2; exit 1; }

usage() {
  sed -n '5,15p' "$0" | sed 's/^# \{0,1\}//'
}

target=""
while [ $# -gt 0 ]; do
  case "$1" in
    --target)
      [ $# -ge 2 ] || die "--target needs a directory"
      target=$2
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      die "unknown argument: $1"
      ;;
  esac
done

if [ -z "$target" ]; then
  if [ -n "${DSH_SKILLS_DIR:-}" ]; then
    target=$DSH_SKILLS_DIR
  elif [ -d "$HOME/.dsh" ]; then
    target="$HOME/.dsh/skills"
  elif [ -d /mnt/c/Users ] && command -v cmd.exe >/dev/null 2>&1; then
    win_home=$(cmd.exe /c echo %USERPROFILE% 2>/dev/null | tr -d '\r' || true)
    if [ -n "$win_home" ] && command -v wslpath >/dev/null 2>&1; then
      target="$(wslpath "$win_home")/.dsh/skills"
    fi
  fi
fi
[ -n "$target" ] || die "cannot determine a DSH skills directory; set DSH_SKILLS_DIR or pass --target"
[ -d "$src_dir" ] || die "missing skills directory: $src_dir"

mkdir -p "$target"
cp "$repo_root/LICENSE" "$target/LICENSE.lifecycle-suite"
count=0
for skill_path in "$src_dir"/*/; do
  name=$(basename "$skill_path")
  case "$name" in _*) continue ;; esac
  [ -f "$skill_path/SKILL.md" ] || die "missing SKILL.md: $skill_path"
  mkdir -p "$target/$name"
  cp "$skill_path/SKILL.md" "$target/$name/SKILL.md"
  if ! grep -qF "$note_marker" "$target/$name/SKILL.md"; then
    cat >> "$target/$name/SKILL.md" <<EOF

$note_marker
## Suite location

The scripts these steps call (\`bin/lifecycle.sh\`, \`gates/*.sh\`) live in the lifecycle suite repository, not in this skill directory. Run them from there; resolve \`docs/\`, \`gates/\` and \`bin/\` paths against the same suite root:

\`$repo_root\`
EOF
  fi
  if ! grep -qF 'LICENSE.lifecycle-suite' "$target/$name/SKILL.md"; then
    cat >> "$target/$name/SKILL.md" <<EOF

## License

The lifecycle suite skills are distributed under the MIT License. Copyright (c) 2026 LiuZhiDun.
The license text is in \`LICENSE.lifecycle-suite\` in the installed skills directory (\`$target\`); the source repository copy is \`$repo_root/LICENSE\`.
EOF
  fi
  count=$((count + 1))
done
legacy="00-lifecycle 01-discover 02-design 03-plan 04-build 05-review 06-test 07-release 08-operate 09-retro"
for name in $legacy; do
  if [ -d "$target/$name" ]; then
    rm -rf "$target/$name"
    printf 'removed legacy skill directory %s\n' "$name"
  fi
done
[ "$count" -gt 0 ] || die "no skills found under $src_dir"
printf 'installed %d skill(s) into %s\n' "$count" "$target"
