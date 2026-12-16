#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# GitHub workflow contract and offline release helper checks.
set -uo pipefail
ROOT="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
fail=0

fail_workflow() {
  echo "FAIL [E_WORKFLOW] $*" >&2
  fail=1
}

CI="$ROOT/.github/workflows/ci.yml"
REL="$ROOT/.github/workflows/release.yml"
[ -f "$CI" ] || fail_workflow "missing .github/workflows/ci.yml"
[ -f "$REL" ] || fail_workflow "missing .github/workflows/release.yml"

if [ -f "$CI" ]; then
  grep -qE '^  push:' "$CI" || fail_workflow "ci.yml must trigger on push"
  grep -qE '^  pull_request:' "$CI" || fail_workflow "ci.yml must trigger on pull_request"
  grep -qF 'bash gates/all.sh' "$CI" || fail_workflow "ci.yml must run bash gates/all.sh"
  grep -qE '^permissions:' "$CI" && grep -qE '^  contents: read' "$CI" \
    || fail_workflow "ci.yml must use read-only contents permissions"
fi

if [ -f "$REL" ]; then
  grep -qE '^  push:' "$REL" || fail_workflow "release.yml must trigger on push"
  grep -qE 'tags:' "$REL" || fail_workflow "release.yml must trigger on tags"
  grep -qE 'v\*' "$REL" || fail_workflow "release.yml tag filter must match v*"
  grep -qE '^permissions:' "$REL" && grep -qE '^  contents: write' "$REL" \
    || fail_workflow "release.yml must request contents: write"
  grep -qF 'actions/checkout@v4' "$REL" || fail_workflow "release.yml must use actions/checkout@v4"
  grep -qF 'bash scripts/preflight.sh' "$REL" \
    || fail_workflow "release.yml must run bash scripts/preflight.sh"
  grep -qF 'scripts/publish-release.sh' "$REL" \
    || fail_workflow "release.yml must call scripts/publish-release.sh"
  grep -qF 'GH_TOKEN' "$REL" && grep -qF 'github.token' "$REL" \
    || fail_workflow "release.yml must pass the built-in github.token as GH_TOKEN"
  if grep -qF 'pull_request_target' "$REL"; then
    fail_workflow "release.yml must not use pull_request_target"
  fi
fi

HELPER="$ROOT/scripts/publish-release.sh"
if [ ! -f "$HELPER" ]; then
  fail_workflow "missing scripts/publish-release.sh"
else
  tmp=$(mktemp -d) || { echo "FAIL [E_WORKFLOW] cannot create temp dir" >&2; exit 1; }
  trap 'rm -rf "$tmp"' EXIT
  mkdir -p "$tmp/repo/scripts" "$tmp/repo/docs/releases" "$tmp/bin"
  cp "$HELPER" "$tmp/repo/scripts/publish-release.sh"
  printf '# notes\n' > "$tmp/repo/docs/releases/v1.2.3.md"

  cat > "$tmp/bin/gh" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$GH_STUB_LOG"
case "${1:-} ${2:-}" in
  "release view")
    [ -f "$GH_STUB_EXISTS" ] && exit 0 || exit 1 ;;
  "release create")
    : > "$GH_STUB_EXISTS"
    exit 0 ;;
  "release edit")
    exit 0 ;;
  *) exit 1 ;;
esac
STUB
  chmod +x "$tmp/bin/gh"

  run_helper() {
    GH_STUB_LOG="$tmp/gh.log" GH_STUB_EXISTS="$tmp/release.exists" \
      PATH="$tmp/bin:$PATH" bash "$tmp/repo/scripts/publish-release.sh" "$@"
  }

  if run_helper 1.2.3 >/dev/null 2>"$tmp/err"; then
    fail_workflow "publish helper accepted a tag without the v prefix"
  elif ! grep -qF 'E_RELEASE' "$tmp/err"; then
    fail_workflow "publish helper rejected an invalid tag without E_RELEASE"
  fi

  if run_helper v9.9.9 >/dev/null 2>"$tmp/err"; then
    fail_workflow "publish helper accepted a missing release notes file"
  elif ! grep -qF 'E_RELEASE' "$tmp/err"; then
    fail_workflow "publish helper missing-notes error lacks E_RELEASE"
  fi

  rm -f "$tmp/gh.log" "$tmp/release.exists"
  if ! run_helper v1.2.3 >/dev/null 2>"$tmp/err"; then
    fail_workflow "publish helper failed to create the release"
  elif ! grep -qE '^release create v1\.2\.3 --verify-tag --title v1\.2\.3 --notes-file .*v1\.2\.3\.md$' "$tmp/gh.log"; then
    fail_workflow "publish helper did not call gh release create with verify-tag and the notes file"
  fi

  : > "$tmp/gh.log"
  if ! run_helper v1.2.3 >/dev/null 2>"$tmp/err"; then
    fail_workflow "publish helper failed to update an existing release"
  elif ! grep -qE '^release edit v1\.2\.3 --title v1\.2\.3 --notes-file .*v1\.2\.3\.md$' "$tmp/gh.log"; then
    fail_workflow "publish helper did not call gh release edit for an existing release"
  fi
fi

[ "$fail" -eq 0 ] && echo "OK check-workflows"
exit "$fail"
