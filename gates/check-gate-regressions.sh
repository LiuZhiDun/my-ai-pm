#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Regression checks for gates that once accepted invalid artifacts or rejected valid ones.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

fail=0
tmp_all=$(mktemp -d)
trap 'rm -rf "$tmp_all"' EXIT

ok()   { printf 'OK   %s\n' "$1"; }
bad()  { printf 'FAIL %s\n' "$1" >&2; fail=1; }
gate() { bash "skills/$1/gates/check-artifacts.sh" "$2"; }

mkpractice() {
  r=$1
  mkdir -p "$r/docs/practices/universal" "$r/docs/practices/packs" "$r/skills"
  printf '# Synthetic standards\n' > "$r/docs/STANDARDS.md"
  printf '# Synthetic attribution\n' > "$r/docs/ATTRIBUTION.md"
  printf '%s\n' '# Synthetic practices' '' '## Universal' \
    '- [coding](universal/coding.md)' \
    '- [discover](universal/discover.md)' \
    '- [design](universal/design.md)' \
    '- [plan](universal/plan.md)' \
    '- [build](universal/build.md)' \
    '- [review](universal/review.md)' \
    '- [test](universal/test.md)' \
    '- [release](universal/release.md)' \
    '- [operate](universal/operate.md)' \
    '- [retro](universal/retro.md)' '' '## Packs' \
    '- [python](packs/python.md)' \
    '- [typescript-javascript](packs/typescript-javascript.md)' \
    '- [template](packs/_template.md)' > "$r/docs/practices/README.md"
  names=(one two three four)
  for spec in coding:CODE discover:DISC design:DES plan:PLAN build:BLD review:REV test:TEST release:REL operate:OPR retro:RTR; do
    guide=${spec%%:*}
    code=${spec##*:}
    {
      printf '%s\n' "# Synthetic $guide practices" '' '## Rules' ''
      for n in 1 2 3 4; do
        printf '%s\n' "### $code-0$n Demonstrate practice ${names[$((n - 1))]}" '' \
          '- **Do:** Act on the stated condition.' \
          '- **Check:** Verify the observable result.' \
          '- **Example:** A small synthetic example.' ''
      done
      printf '%s\n' '## Sources and ownership' '' \
        'Original synthesis for this MIT repository. See [standards](../../STANDARDS.md) and [attribution](../../ATTRIBUTION.md).'
    } > "$r/docs/practices/universal/$guide.md"
  done
  printf '%s\n' '# Template' '' 'See the [practice hub](../README.md).' > "$r/docs/practices/packs/_template.md"
  for spec in python:PY typescript-javascript:TS; do
    pack=${spec%%:*}
    code=${spec##*:}
    printf '%s\n' "# Synthetic $pack pack" '' \
      "- pack: $pack" '- status: seed' \
      "- applies-when: Synthetic $pack work selected in design." \
      '- source: Original synthetic fixture for this regression.' '' \
      '## Rules' '' "### $code-01 Demonstrate one pack practice" '' \
      '- **Do:** Act on the stack-specific condition.' \
      '- **Check:** Verify the observable stack result.' \
      '- **Example:** A small synthetic pack example.' '' \
      '## Sources and ownership' '' \
      'Original synthesis for this MIT repository. See [standards](../../STANDARDS.md).' \
      > "$r/docs/practices/packs/$pack.md"
  done
  for spec in map-discover:discover map-design:design map-plan:plan map-build:build map-review:review map-test:test map-release:release map-operate:operate map-retro:retro; do
    stage=${spec%%:*}
    guide=${spec##*:}
    mkdir -p "$r/skills/$stage"
    {
      printf '%s\n' "# $stage" '' '## Local practices' '' \
        "Read \`docs/practices/universal/$guide.md\` when needed."
      case "$stage" in
        map-build|map-review)
          printf '%s\n' 'Also read `docs/practices/universal/coding.md`.' ;;
      esac
      case "$guide" in
        discover) code=DISC ;; design) code=DES ;; plan) code=PLAN ;;
        build) code=BLD ;; review) code=REV ;; test) code=TEST ;;
        release) code=REL ;; operate) code=OPR ;; retro) code=RTR ;;
      esac
      for n in 1 2 3 4; do
        printf '%s\n' "- **$code-0$n — Demonstrate practice ${names[$((n - 1))]}.** Act on the stated condition."
      done
    } > "$r/skills/$stage/SKILL.md"
  done
}

expect_practice_fail() {
  label=$1
  code=$2
  root=$3
  if out=$(bash gates/check-practices.sh --root "$root" 2>&1); then
    bad "$label"
  else
    case "$out" in
      *"[$code]"*) ok "$label" ;;
      *) bad "$label (wrong code: $out)" ;;
    esac
  fi
}

mk08() {
  d="$1"; mkdir -p "$d/map-operate"
  printf '%s\n' '# SLO' '- service: demo' '- sli_numerator: ok' '- sli_denominator: total' '- target: 99%' '- window: 30d' > "$d/map-operate/slo.md"
  printf '%s\n' '# Budget' '- freeze_threshold: exhausted' '- freeze_scope: features' '- escalation: owner' '- review_date: 2027-01-01' > "$d/map-operate/error-budget-policy.md"
  printf '%s\n' 'alerts:' '  - name: a1' '    condition: c' '    runbook: r1.md' '  - name: a2' '    condition: c' '    runbook: r2.md' > "$d/map-operate/alerts.yaml"
}
d="$tmp_all/08-ok"; mk08 "$d"
gate map-operate "$d" >/dev/null 2>&1 && ok "08 indented alerts pass" || bad "08 indented alerts pass"

d="$tmp_all/08-runbook"; mk08 "$d"
printf '%s\n' 'alerts:' '  - name: a1' '    condition: c' '    runbook: r1.md' '    runbook: r2.md' '  - name: a2' '    condition: c' > "$d/map-operate/alerts.yaml"
if out=$(gate map-operate "$d" 2>&1); then bad "08 unpaired runbooks rejected"; else
  case "$out" in *E_ALERT*) ok "08 unpaired runbooks rejected" ;; *) bad "08 unpaired runbooks rejected (wrong code: $out)" ;; esac
fi

d="$tmp_all/08-target"; mk08 "$d"
sed -i 's/- target: 99%/- target: ninety-nine/' "$d/map-operate/slo.md"
if out=$(gate map-operate "$d" 2>&1); then bad "08 SLO target format"; else
  case "$out" in *E_SLO*) ok "08 SLO target format" ;; *) bad "08 SLO target format (wrong code: $out)" ;; esac
fi

d="$tmp_all/08-review-date"; mk08 "$d"
sed -i 's/- review_date: 2027-01-01/- review_date: soon/' "$d/map-operate/error-budget-policy.md"
if out=$(gate map-operate "$d" 2>&1); then bad "08 budget review_date ISO"; else
  case "$out" in *E_BUDGET*) ok "08 budget review_date ISO" ;; *) bad "08 budget review_date ISO (wrong code: $out)" ;; esac
fi

mk05() {
  d="$1"; mkdir -p "$d/map-review"
  printf '%s\n' '# Review' '- Author: alice' '- Reviewer: bob' '- Risk: low' '- Verdict: approved' > "$d/map-review/review.md"
}
d="$tmp_all/05-ok"; mk05 "$d"
gate map-review "$d" >/dev/null 2>&1 && ok "05 plain review passes" || bad "05 plain review passes"

d="$tmp_all/05-self"; mk05 "$d"
sed -i 's/- Reviewer: bob/- Reviewer: alice, bob/' "$d/map-review/review.md"
if out=$(gate map-review "$d" 2>&1); then bad "05 author inside reviewer list"; else
  case "$out" in *E_SELF_APPROVE*) ok "05 author inside reviewer list" ;; *) bad "05 author inside reviewer list (wrong code: $out)" ;; esac
fi

d="$tmp_all/05-high"; mk05 "$d"
printf '%s\n' '# Review' '- Author: alice' '- Reviewer: bob, carol' '- Risk: high' '- Verdict: approved' > "$d/map-review/review.md"
gate map-review "$d" >/dev/null 2>&1 && ok "05 high risk two reviewers" || bad "05 high risk two reviewers"

mk06() {
  d="$1"; mkdir -p "$d/map-test"
  printf '%s\n' '# Test' '' '### TC-1 unit case' '- Criteria: it works' '- Level: unit' '' '### TC-2 e2e case' '- Criteria: it works end to end' '- Level: e2e' > "$d/map-test/test.md"
  printf '%s\n' '<?xml version="1.0"?>' '<testsuite name="s" tests="2" failures="0" errors="0">' '  <testcase name="TC-1"/>' '  <testcase name="TC-2"/>' '</testsuite>' > "$d/map-test/junit.xml"
}
d="$tmp_all/06-ok"; mk06 "$d"
gate map-test "$d" >/dev/null 2>&1 && ok "06 unit+e2e passes" || bad "06 unit+e2e passes"

d="$tmp_all/06-noe2e"; mk06 "$d"
printf '%s\n' '# Test' '' '### TC-1 unit case' '- Criteria: it works' '- Level: unit' > "$d/map-test/test.md"
if out=$(gate map-test "$d" 2>&1); then bad "06 requires an e2e case"; else
  case "$out" in *E_LEVEL*) ok "06 requires an e2e case" ;; *) bad "06 requires an e2e case (wrong code: $out)" ;; esac
fi

d="$tmp_all/06-failure"; mk06 "$d"
printf '%s\n' '<?xml version="1.0"?>' '<testsuite name="s" tests="2" failures="0" errors="0">' '  <testcase name="TC-1"><failure message="boom"/></testcase>' '  <testcase name="TC-2"/>' '</testsuite>' > "$d/map-test/junit.xml"
if out=$(gate map-test "$d" 2>&1); then bad "06 failure element rejected"; else
  case "$out" in *E_JUNIT*) ok "06 failure element rejected" ;; *) bad "06 failure element rejected (wrong code: $out)" ;; esac
fi

d="$tmp_all/06-attrs"; mk06 "$d"
printf '%s\n' '<?xml version="1.0"?>' '<testsuite name="s" tests="2">' '  <testcase name="TC-1"/>' '  <testcase name="TC-2"/>' '</testsuite>' > "$d/map-test/junit.xml"
if out=$(gate map-test "$d" 2>&1); then bad "06 junit needs failures/errors attrs"; else
  case "$out" in *E_JUNIT*) ok "06 junit needs failures/errors attrs" ;; *) bad "06 junit needs failures/errors attrs (wrong code: $out)" ;; esac
fi

mk07() {
  d="$1"; mkdir -p "$d/map-release"
  printf '%s\n' '{' '  "version": "0.1.1",' '  "date": "2026-12-13",' '  "bump": "patch",' '  "canary": { "percent": 10, "duration": "1h", "metric": "errors", "threshold": "0" },' '  "rollback": { "trigger": "errors", "action": "revert", "owner": "lead" }' '}' > "$d/map-release/release.json"
  printf '%s\n' '# Changelog' '' '## [0.1.1] - 2026-12-13' '### Fixed' '- x' > "$d/map-release/CHANGELOG.md"
}
d="$tmp_all/07-ok"; mk07 "$d"
gate map-release "$d" >/dev/null 2>&1 && ok "07 plain release passes" || bad "07 plain release passes"

d="$tmp_all/07-bump"; mk07 "$d"
sed -i 's/"bump": "patch"/"bump": "banana"/' "$d/map-release/release.json"
if out=$(gate map-release "$d" 2>&1); then bad "07 bump value checked"; else
  case "$out" in *E_SEMVER*) ok "07 bump value checked" ;; *) bad "07 bump value checked (wrong code: $out)" ;; esac
fi

d="$tmp_all/07-date"; mk07 "$d"
sed -i 's/"date": "2026-12-13"/"date": "2026-13-40"/' "$d/map-release/release.json"
if out=$(gate map-release "$d" 2>&1); then bad "07 date must be a real date"; else
  case "$out" in *E_DATE*) ok "07 date must be a real date" ;; *) bad "07 date must be a real date (wrong code: $out)" ;; esac
fi

d="$tmp_all/07-canary"; mk07 "$d"
printf '%s\n' '{' '  "version": "0.1.1",' '  "date": "2026-12-13",' '  "bump": "patch",' '  "canary": {},' '  "rollback": { "trigger": "errors", "action": "revert", "owner": "lead" },' '  "percent": 10, "duration": "1h", "metric": "errors", "threshold": "0"' '}' > "$d/map-release/release.json"
if out=$(gate map-release "$d" 2>&1); then bad "07 canary keys inside canary"; else
  case "$out" in *E_CANARY*) ok "07 canary keys inside canary" ;; *) bad "07 canary keys inside canary (wrong code: $out)" ;; esac
fi

mk02() {
  d="$1"; mkdir -p "$d/map-design/adr"
  printf '%s\n' '# Design' '' '## Background and scope' 'b' '## Goals' 'g' '## Non-goals' 'n' '## Approach' 'a' '## Alternatives' '### Alt A' 'cost is high' '### Alt B' 'cost is low' '## Cross-cutting concerns' 'c' '## Standards baseline' '- coding | yes | style guide | code changes' '- security | yes | ASVS | input handling' '- quality | yes | ISO 29119 | tests' '- privacy | no | N/A | no personal data' '- opensource | yes | SPDX | attribution' '- design | yes | ADR | bounded decision' '- crypto | no | N/A | no secrets' > "$d/map-design/design.md"
  printf '%s\n' '# ADR-001' '' 'Status: accepted' '' '## Context' 'c' '## Decision' 'd' '## Consequences' 'consequences here' > "$d/map-design/adr/001-x.md"
}
d="$tmp_all/02-ok"; mk02 "$d"
gate map-design "$d" >/dev/null 2>&1 && ok "02 plain design passes" || bad "02 plain design passes"

d="$tmp_all/02-no-baseline"; mk02 "$d"
sed -i '/^## Standards baseline$/,$d' "$d/map-design/design.md"
if out=$(gate map-design "$d" 2>&1); then bad "02 standards baseline required"; else
  case "$out" in *E_STANDARD*) ok "02 standards baseline required" ;; *) bad "02 standards baseline required (wrong code: $out)" ;; esac
fi

d="$tmp_all/02-baseline-domain"; mk02 "$d"
sed -i 's/^- coding |/- cookbook |/' "$d/map-design/design.md"
if out=$(gate map-design "$d" 2>&1); then bad "02 unknown standards domain rejected"; else
  case "$out" in *E_STANDARD*) ok "02 unknown standards domain rejected" ;; *) bad "02 unknown standards domain rejected (wrong code: $out)" ;; esac
fi

d="$tmp_all/02-baseline-dup"; mk02 "$d"
sed -i 's/^- crypto | no | N\/A | no secrets/- coding | no | N\/A | no secrets/' "$d/map-design/design.md"
if out=$(gate map-design "$d" 2>&1); then bad "02 duplicate standards domain rejected"; else
  case "$out" in *E_STANDARD*) ok "02 duplicate standards domain rejected" ;; *) bad "02 duplicate standards domain rejected (wrong code: $out)" ;; esac
fi

d="$tmp_all/02-baseline-yes-na"; mk02 "$d"
sed -i 's/^- security | yes | ASVS | input handling/- security | yes | N\/A | input handling/' "$d/map-design/design.md"
if out=$(gate map-design "$d" 2>&1); then bad "02 yes row needs a standard"; else
  case "$out" in *E_STANDARD*) ok "02 yes row needs a standard" ;; *) bad "02 yes row needs a standard (wrong code: $out)" ;; esac
fi

d="$tmp_all/02-baseline-no-reason"; mk02 "$d"
sed -i 's/| no personal data$/|/' "$d/map-design/design.md"
if out=$(gate map-design "$d" 2>&1); then bad "02 no row needs a reason"; else
  case "$out" in *"no row needs a reason"*) ok "02 no row needs a reason" ;; *) bad "02 no row needs a reason (wrong reason: $out)" ;; esac
fi

d="$tmp_all/02-baseline-applies"; mk02 "$d"
sed -i 's/^- coding | yes | style guide | code changes/- coding | maybe | style guide | code changes/' "$d/map-design/design.md"
if out=$(gate map-design "$d" 2>&1); then bad "02 applies must be yes or no"; else
  case "$out" in *E_STANDARD*) ok "02 applies must be yes or no" ;; *) bad "02 applies must be yes or no (wrong code: $out)" ;; esac
fi

d="$tmp_all/02-rejected"; mk02 "$d"
sed -i 's/Status: accepted/Status: rejected/' "$d/map-design/adr/001-x.md"
gate map-design "$d" >/dev/null 2>&1 && ok "02 rejected ADR status accepted" || bad "02 rejected ADR status accepted"

d="$tmp_all/02-tradeoff"; mk02 "$d"
sed -i 's/cost is high/plain/; s/cost is low/plain/' "$d/map-design/design.md"
if out=$(gate map-design "$d" 2>&1); then bad "02 alternatives need trade-off"; else
  case "$out" in *E_ALT*) ok "02 alternatives need trade-off" ;; *) bad "02 alternatives need trade-off (wrong code: $out)" ;; esac
fi

mk03() {
  d="$1"; mkdir -p "$d/map-plan" "$d/map-design/adr"
  printf '%s\n' '# Stories' '' '### STORY-1 x' '- Acceptance: works' '- Estimate: 3d' '- ADR-001' > "$d/map-plan/stories.md"
  printf '%s\n' '# Milestones' '' '## M1 - 2026-12-20' '- ship it' > "$d/map-plan/milestones.md"
  printf '%s\n' '# ADR-001' 'Status: accepted' '## Context' 'c' '## Decision' 'd' '## Consequences' 'c' > "$d/map-design/adr/001-x.md"
}
d="$tmp_all/03-ok"; mk03 "$d"
gate map-plan "$d" >/dev/null 2>&1 && ok "03 plain plan passes" || bad "03 plain plan passes"

d="$tmp_all/03-date"; mk03 "$d"
printf '%s\n' '# Milestones' '' 'We aim for 2026-12-20 somehow' > "$d/map-plan/milestones.md"
if out=$(gate map-plan "$d" 2>&1); then bad "03 milestone needs a dated entry"; else
  case "$out" in *E_DATE*) ok "03 milestone needs a dated entry" ;; *) bad "03 milestone needs a dated entry (wrong code: $out)" ;; esac
fi

mk04() {
  d="$1"; mkdir -p "$d/map-build"
  printf '%s\n' '# Build' '- commit: HEAD' '- lockfile: none' '- Build command: bash gates/all.sh' '- release id: test' > "$d/map-build/build.md"
}
d="$tmp_all/04-ok"; mk04 "$d"
gate map-build "$d" >/dev/null 2>&1 && ok "04 plain build passes" || bad "04 plain build passes"

d="$tmp_all/04-short"; mk04 "$d"
sed -i 's/- commit: .*/- commit: 0123456/' "$d/map-build/build.md"
if out=$(gate map-build "$d" 2>&1); then bad "04 commit needs 40 hex or HEAD"; else
  case "$out" in *E_COMMIT*) ok "04 commit needs 40 hex or HEAD" ;; *) bad "04 commit needs 40 hex or HEAD (wrong code: $out)" ;; esac
fi

d="$tmp_all/04-missing"; mk04 "$d"
sed -i 's/- commit: HEAD/- commit: 0123456789abcdef0123456789abcdef01234567/' "$d/map-build/build.md"
if out=$(gate map-build "$d" 2>&1); then bad "04 commit must exist"; else
  case "$out" in *E_COMMIT*) ok "04 commit must exist" ;; *) bad "04 commit must exist (wrong code: $out)" ;; esac
fi

d="$tmp_all/04-lock"; mk04 "$d"
sed -i 's/- lockfile: none/- lockfile: package-lock.json/' "$d/map-build/build.md"
if out=$(gate map-build "$d" 2>&1); then bad "04 lockfile must exist"; else
  case "$out" in *E_FILE*) ok "04 lockfile must exist" ;; *) bad "04 lockfile must exist (wrong code: $out)" ;; esac
fi

mk09() {
  d="$1"; mkdir -p "$d/map-retro"
  printf '%s\n' '# Postmortem' '' '## Summary' 's' '## Impact' 'i' '## Root cause' 'r' '## Trigger' 't' '## Response' 'r' '## Detection' 'd' '## Action items' '| Action | Owner | Status |' '| --- | --- | --- |' '| fix it | lead | DONE |' '| verify it | lead | TODO |' '## Lessons' 'l' '## Timeline' '- 2026-12-13T15:20Z fail' '- 2026-12-13T15:45Z fixed' > "$d/map-retro/postmortem-001.md"
  printf 'see postmortem-001.md\n' > "$d/map-retro/next-cycle-input.md"
  printf '# Retro\nworked\n' > "$d/map-retro/retro-retro.md"
}
d="$tmp_all/09-ok"; mk09 "$d"
gate map-retro "$d" >/dev/null 2>&1 && ok "09 plain retro passes" || bad "09 plain retro passes"

d="$tmp_all/09-actions"; mk09 "$d"
sed -i 's/| fix it | lead | DONE |/DONE fix it (no table)/' "$d/map-retro/postmortem-001.md"
if out=$(gate map-retro "$d" 2>&1); then bad "09 action rows must be table rows"; else
  case "$out" in *E_ACTION*) ok "09 action rows must be table rows" ;; *) bad "09 action rows must be table rows (wrong code: $out)" ;; esac
fi


mk01() {
  d="$1"; mkdir -p "$d/map-discover"
  printf '%s\n' '# Problem statement' '' '## Customer' 'c' '## Problem' 'p' '## Existing alternatives' 'a' '## Differentiation' 'd' '## Evidence' '- https://example.com/issue/1' '## Success criteria' 's' '## Non-goals' 'n' > "$d/map-discover/problem-statement.md"
}
d="$tmp_all/01-ok"; mk01 "$d"
gate map-discover "$d" >/dev/null 2>&1 && ok "01 plain statement passes" || bad "01 plain statement passes"

d="$tmp_all/01-ng"; mk01 "$d"
sed -i 's/^n$/not for everyone: internal teams only/' "$d/map-discover/problem-statement.md"
gate map-discover "$d" >/dev/null 2>&1 && ok "01 too-broad scan ignores Non-goals" || bad "01 too-broad scan ignores Non-goals"

d="$tmp_all/01-broad"; mk01 "$d"
sed -i 's/^p$/this helps everyone/' "$d/map-discover/problem-statement.md"
if out=$(gate map-discover "$d" 2>&1); then bad "01 broad statement in Problem"; else
  case "$out" in *E_TOO_BROAD*) ok "01 broad statement in Problem" ;; *) bad "01 broad statement in Problem (wrong code: $out)" ;; esac
fi

d="$tmp_all/02-nodecision"; mk02 "$d"
printf '%s\n' '# ADR-001' '' 'Status: accepted' '' '## Context' 'c' '## Consequences' 'x' > "$d/map-design/adr/001-x.md"
if out=$(gate map-design "$d" 2>&1); then bad "02 ADR needs Decision section"; else
  case "$out" in *E_ADR*) ok "02 ADR needs Decision section" ;; *) bad "02 ADR needs Decision section (wrong code: $out)" ;; esac
fi

d="$tmp_all/03-ghost"; mk03 "$d"
sed -i 's/- ADR-001/- ADR-001\n- ADR-999/' "$d/map-plan/stories.md"
printf '%s\n' '# ADR-001' 'Status: accepted' '## Context' 'c' '## Decision' 'not ADR 999 here: 999 appears in prose' '## Consequences' 'c' > "$d/map-design/adr/001-x.md"
if out=$(gate map-plan "$d" 2>&1); then bad "03 ADR ref must match a file"; else
  case "$out" in *E_ADRREF*) ok "03 ADR ref must match a file" ;; *) bad "03 ADR ref must match a file (wrong code: $out)" ;; esac
fi

d="$tmp_all/05-changes"; mk05 "$d"
sed -i 's/- Verdict: approved/- Verdict: changes-requested/' "$d/map-review/review.md"
if out=$(gate map-review "$d" 2>&1); then bad "05 changes-requested blocks advance"; else
  case "$out" in *E_VERDICT*) ok "05 changes-requested blocks advance" ;; *) bad "05 changes-requested blocks advance (wrong code: $out)" ;; esac
fi

# Practice library: a valid synthetic root passes; each mutation asserts its
# documented code so an always-failing or always-passing gate cannot survive.
d="$tmp_all/practice-ok"; mkpractice "$d"
if out=$(bash gates/check-practices.sh --root "$d" 2>&1); then
  ok "practice valid synthetic library passes"
else
  bad "practice valid synthetic library passes ($out)"
fi

d="$tmp_all/practice-missing-guide"; mkpractice "$d"
rm "$d/docs/practices/universal/discover.md"
expect_practice_fail "practice missing required guide rejected" E_PRACTICE_FILE "$d"

d="$tmp_all/practice-hub-link"; mkpractice "$d"
sed -i '/\[discover\](universal\/discover.md)/d' "$d/docs/practices/README.md"
expect_practice_fail "practice missing hub link rejected" E_PRACTICE_INDEX "$d"

d="$tmp_all/practice-skill-link"; mkpractice "$d"
sed -i 's#universal/review.md#universal/unknown.md#' "$d/skills/map-review/SKILL.md"
expect_practice_fail "practice unlinked stage skill rejected" E_PRACTICE_INDEX "$d"

d="$tmp_all/practice-duplicate-id"; mkpractice "$d"
sed -i 's/^### REV-01/### CODE-01/' "$d/docs/practices/universal/review.md"
expect_practice_fail "practice duplicate rule id rejected" E_PRACTICE_ID "$d"

d="$tmp_all/practice-malformed-id"; mkpractice "$d"
sed -i 's/^### TEST-01/### test-1/' "$d/docs/practices/universal/test.md"
expect_practice_fail "practice malformed rule id rejected" E_PRACTICE_ID "$d"

d="$tmp_all/practice-pack-meta"; mkpractice "$d"
sed -i '/^- source:/d' "$d/docs/practices/packs/python.md"
expect_practice_fail "practice missing pack metadata rejected" E_PRACTICE_PACK "$d"

d="$tmp_all/practice-rule-shape"; mkpractice "$d"
sed -i '/^- \*\*Check:\*\*/d' "$d/docs/practices/universal/test.md"
expect_practice_fail "practice under-specified rule rejected" E_PRACTICE_RULE "$d"

d="$tmp_all/practice-link"; mkpractice "$d"
sed -i 's#../../ATTRIBUTION.md#../../MISSING.md#' "$d/docs/practices/universal/coding.md"
expect_practice_fail "practice unresolved relative link rejected" E_LINK "$d"

d="$tmp_all/practice-skill-title"; mkpractice "$d"
sed -i 's/Demonstrate practice one/Different practice one/' "$d/skills/map-test/SKILL.md"
expect_practice_fail "practice skill check must match its guide rule title" E_PRACTICE_ID "$d"

d="$tmp_all/practice-skill-pointer"; mkpractice "$d"
printf '%s\n' '# map-test' '' 'This prose names docs/practices/universal/test.md.' '' '## Local practices' '' 'No checks yet.' > "$d/skills/map-test/SKILL.md"
expect_practice_fail "practice guide pointer and checks must live in Local practices" E_PRACTICE_INDEX "$d"

d="$tmp_all/practice-reference-link"; mkpractice "$d"
printf '\n[broken][ref]\n\n[ref]: ../../MISSING-REF.md\n' >> "$d/docs/practices/universal/coding.md"
expect_practice_fail "practice unresolved reference-style link rejected" E_LINK "$d"

d="$tmp_all/practice-link-diagnostic"; mkpractice "$d"
sed -i 's#../../ATTRIBUTION.md#../../MISSING.md#' "$d/docs/practices/universal/coding.md"
if out=$(bash gates/check-practices.sh --root "$d" 2>&1); then
  bad "practice link failure names a root-relative path (unexpectedly passed)"
else
  case "$out" in
    *"FAIL [E_LINK] docs/practices/universal/coding.md "*"$d"*) bad "practice link failure names a root-relative path (leaked absolute path: $out)" ;;
    *"FAIL [E_LINK] docs/practices/universal/coding.md "*) ok "practice link failure names a root-relative path" ;;
    *) bad "practice link failure names a root-relative path (got: $out)" ;;
  esac
fi

d="$tmp_all/practice-footnote"; mkpractice "$d"
printf '\nA note.[^1]\n\n[^1]: Footnote text, not a link target.\n' >> "$d/docs/practices/universal/coding.md"
if out=$(bash gates/check-practices.sh --root "$d" 2>&1); then
  ok "practice footnote definition is not a link target"
else
  bad "practice footnote definition is not a link target ($out)"
fi

d="$tmp_all/practice-pack-placement"; mkpractice "$d"
awk '
  /^- pack: / { pack=$0; next }
  /^- status: / { status=$0; next }
  /^- applies-when: / { applies=$0; next }
  /^- source: / { source=$0; next }
  /^## Rules$/ { print; print pack; print status; print applies; print source; next }
  { print }
' "$d/docs/practices/packs/python.md" > "$tmp_all/python-reordered.md"
mv "$tmp_all/python-reordered.md" "$d/docs/practices/packs/python.md"
expect_practice_fail "practice pack metadata must precede the first section" E_PRACTICE_PACK "$d"

d="$tmp_all/practice-ownership-space"; mkpractice "$d"
sed -i 's/^## Sources and ownership$/## Sources and ownership /' "$d/docs/practices/universal/discover.md"
if out=$(bash gates/check-practices.sh --root "$d" 2>&1); then
  ok "practice ownership heading tolerates trailing whitespace"
else
  bad "practice ownership heading tolerates trailing whitespace ($out)"
fi

stale_id="zz-regression-$(date +%s)"
mkdir -p "changes/$stale_id/map-design"
printf '{"id": "%s", "phase": "map-discover", "updated": "2026-12-13T00:00:00Z"}\n' "$stale_id" > "changes/$stale_id/state.json"
printf 'junk\n' > "changes/$stale_id/map-design/design.md"
if out=$(bash bin/lifecycle.sh check "$stale_id" 2>&1); then bad "stale state fails"; else
  case "$out" in *E_STALE*) ok "stale state carries E_STALE" ;; *) bad "stale state carries E_STALE (got: $out)" ;; esac
fi
rm -rf "changes/$stale_id"

[ "$fail" -eq 0 ] && echo "OK check-gate-regressions"
exit "$fail"
