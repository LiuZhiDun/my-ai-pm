#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Distribution contract: bootstrap copies the practice library and upgrades AGENTS.md idempotently.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

fail=0
note='- Before planning or changing code, read `docs/practices/README.md` and the matching guide in `docs/practices/universal/`; record selected packs in the design and use only packs that match this repository.'
tmp=$(mktemp -d) || { echo "FAIL [E_DRIFT] cannot create temp dir for bootstrap checks" >&2; exit 1; }
trap 'rm -rf "$tmp"' EXIT

bad() {
  echo "FAIL [E_DRIFT] $*" >&2
  fail=1
}

# A fresh adopter gets the complete library, the generated guidance and a clean rerun.
fresh="$tmp/fresh"
mkdir -p "$fresh"
printf 'adopter license\n' > "$fresh/LICENSE"
if bash scripts/bootstrap-suite.sh --target "$fresh" > "$tmp/fresh-first.log" 2> "$tmp/fresh-first.err"; then
  diff -qr docs/practices "$fresh/docs/practices" >/dev/null \
    || bad "bootstrap did not copy docs/practices/ intact; copy the library tree to the adopter"
  grep -qxF -- "$note" "$fresh/AGENTS.md" \
    || bad "bootstrap AGENTS.md lacks the practice-guide bullet; print it in the generated lifecycle section"
  [ "$(grep -cF 'docs/practices/README.md' "$fresh/AGENTS.md")" -eq 1 ] \
    || bad "bootstrap AGENTS.md should mention docs/practices/README.md once; avoid duplicate generated bullets"
  grep -qx 'adopter license' "$fresh/LICENSE" \
    || bad "bootstrap changed the adopter LICENSE; keep it untouched and copy only the suite license"
  cp "$fresh/AGENTS.md" "$tmp/fresh-AGENTS.md"
  if bash scripts/bootstrap-suite.sh --target "$fresh" > "$tmp/fresh-second.log" 2> "$tmp/fresh-second.err"; then
    cmp -s "$tmp/fresh-AGENTS.md" "$fresh/AGENTS.md" \
      || bad "second bootstrap changed AGENTS.md; make the generated bullet append idempotent"
    if grep -qE '^(added|updated|appended|WARN)' "$tmp/fresh-second.log"; then
      bad "second bootstrap reported a change to an already current target; leave identical files and AGENTS.md untouched"
    fi
  else
    bad "second bootstrap run failed on a current target; make repeated installation succeed without changes"
  fi
else
  bad "bootstrap smoke test failed on a fresh target; run scripts/bootstrap-suite.sh with bash"
fi
[ ! -s "$tmp/fresh-first.err" ] || bad "bootstrap wrote to stderr: $(head -n 1 "$tmp/fresh-first.err"); fix the reported problem"

# An older generated lifecycle block gets the missing practice bullet, while adopter files survive.
legacy="$tmp/legacy"
mkdir -p "$legacy/docs"
printf '# Adopter rules\n\nKeep these rules.\n\n<!-- lifecycle-suite -->\n## Lifecycle suite (map-*)\n\n- Keep this older lifecycle bullet.\n\n## Adopter handbook\n\n- Keep adopter handbook last.\n' > "$legacy/AGENTS.md"
printf 'adopter contract\n' > "$legacy/docs/LIFECYCLE.md"
cp "$legacy/AGENTS.md" "$tmp/legacy-AGENTS.md"
if bash scripts/bootstrap-suite.sh --target "$legacy" > "$tmp/legacy-first.log" 2> "$tmp/legacy-first.err"; then
  grep -qxF '# Adopter rules' "$legacy/AGENTS.md" && grep -qxF -- '- Keep this older lifecycle bullet.' "$legacy/AGENTS.md" \
    || bad "bootstrap rewrote adopter content in a legacy AGENTS.md; only append missing generated bullets"
  cmp -s <(printf 'adopter contract\n') "$legacy/docs/LIFECYCLE.md" \
    || bad "bootstrap overwrote an adopter-owned docs/LIFECYCLE.md without --force; leave differing files untouched"
  [ "$(grep -cF 'docs/practices/README.md' "$legacy/AGENTS.md")" -eq 1 ] \
    || bad "legacy AGENTS.md upgrade did not add exactly one practice-guide bullet; detect and append the missing bullet once"
  awk '/^## Lifecycle suite/{inbody=1} /^## Adopter handbook/{inbody=0} inbody{print}' "$legacy/AGENTS.md" > "$tmp/legacy-lifecycle.md"
  grep -qxF -- "$note" "$tmp/legacy-lifecycle.md" \
    || bad "legacy AGENTS.md upgrade placed the practice bullet outside the lifecycle section; insert it before the next adopter heading"
  grep -qF 'docs/LIFECYCLE-SUITE-LICENSE.txt' "$tmp/legacy-lifecycle.md" \
    || bad "legacy AGENTS.md upgrade placed the suite license note outside the lifecycle section; keep generated notes inside it"
  [ "$(tail -n 1 "$legacy/AGENTS.md")" = '- Keep adopter handbook last.' ] \
    || bad "legacy AGENTS.md upgrade moved adopter content after the lifecycle section; preserve its order"
  cp "$legacy/AGENTS.md" "$tmp/legacy-upgraded.md"
  if bash scripts/bootstrap-suite.sh --target "$legacy" > "$tmp/legacy-second.log" 2> "$tmp/legacy-second.err"; then
    cmp -s "$tmp/legacy-upgraded.md" "$legacy/AGENTS.md" \
      || bad "re-running legacy upgrade changed AGENTS.md again; make the practice bullet check idempotent"
  else
    bad "second upgrade run failed; handle an upgraded legacy AGENTS.md without changes"
  fi
else
  bad "bootstrap upgrade failed on a legacy target; keep existing files and append only missing guidance"
fi
[ ! -s "$tmp/legacy-first.err" ] || bad "legacy bootstrap wrote to stderr: $(head -n 1 "$tmp/legacy-first.err"); fix the reported problem"

# Bootstrap itself writes the heading before the marker. Upgrade that layout too,
# with an adopter section after it, and keep ordinary bullets in place.
legacy2="$tmp/legacy-heading-first"
mkdir -p "$legacy2"
printf '# Adopter rules\n\n## Lifecycle suite (map-*)\n\n<!-- lifecycle-suite -->\n\nThis repository runs the older suite.\n\n- Keep this older lifecycle bullet.\n\n## Adopter handbook\n\n- Keep adopter handbook last.\n' > "$legacy2/AGENTS.md"
if bash scripts/bootstrap-suite.sh --target "$legacy2" > "$tmp/legacy2-first.log" 2> "$tmp/legacy2-first.err"; then
  awk '/^## Lifecycle suite/{inbody=1} /^## Adopter handbook/{inbody=0} inbody{print}' "$legacy2/AGENTS.md" > "$tmp/legacy2-lifecycle.md"
  grep -qxF -- "$note" "$tmp/legacy2-lifecycle.md" && grep -qF 'docs/LIFECYCLE-SUITE-LICENSE.txt' "$tmp/legacy2-lifecycle.md" \
    || bad "heading-first legacy AGENTS.md did not receive both generated notes inside its lifecycle section"
  [ "$(tail -n 1 "$legacy2/AGENTS.md")" = '- Keep adopter handbook last.' ] \
    || bad "heading-first legacy upgrade moved adopter content; preserve its order"
  cp "$legacy2/AGENTS.md" "$tmp/legacy2-upgraded.md"
  if bash scripts/bootstrap-suite.sh --target "$legacy2" > "$tmp/legacy2-second.log" 2> "$tmp/legacy2-second.err"; then
    cmp -s "$tmp/legacy2-upgraded.md" "$legacy2/AGENTS.md" \
      || bad "re-running the heading-first upgrade changed AGENTS.md again; keep it idempotent"
  else
    bad "second heading-first legacy upgrade failed; keep repeated installation successful"
  fi
else
  bad "heading-first legacy upgrade failed; accept the layout emitted by earlier bootstrap versions"
fi
[ ! -s "$tmp/legacy2-first.err" ] || bad "heading-first legacy bootstrap wrote to stderr: $(head -n 1 "$tmp/legacy2-first.err"); fix the reported problem"

[ "$fail" -eq 0 ] && echo "OK check-distribution"
exit "$fail"
