#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Publish or update a GitHub release from docs/releases/<tag>.md.
set -euo pipefail

TAG="${1:-}"
if [ -z "$TAG" ]; then
  echo "usage: $0 <tag>" >&2
  exit 2
fi

if ! printf '%s\n' "$TAG" | grep -qE '^v[0-9]+\.[0-9]+\.[0-9]+$'; then
  echo "FAIL [E_RELEASE] tag must match vMAJOR.MINOR.PATCH: $TAG" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
NOTES="$ROOT/docs/releases/$TAG.md"
if [ ! -f "$NOTES" ]; then
  echo "FAIL [E_RELEASE] release notes missing: docs/releases/$TAG.md" >&2
  exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "FAIL [E_RELEASE] GitHub CLI (gh) is required" >&2
  exit 1
fi

if gh release view "$TAG" >/dev/null 2>&1; then
  gh release edit "$TAG" --title "$TAG" --notes-file "$NOTES"
else
  gh release create "$TAG" --verify-tag --title "$TAG" --notes-file "$NOTES"
fi
