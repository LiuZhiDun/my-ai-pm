# Lifecycle contract

Nine stages, one executable gate each. A stage is done only when its gate exits 0.

## Stages

| Stage | Skill | Required artifacts | Gate |
|---|---|---|---|
| map-discover | `skills/map-discover/SKILL.md` | `map-discover/problem-statement.md` | seven sections, evidence link, non-empty No-gos |
| map-design | `skills/map-design/SKILL.md` | `map-design/design.md`, `map-design/adr/*.md` | seven sections, two alternatives with trade-offs, valid ADR, seven-domain standards baseline |
| map-plan | `skills/map-plan/SKILL.md` | `map-plan/stories.md`, `map-plan/milestones.md` | stories with acceptance and estimate, dated milestones, real ADR refs |
| map-build | `skills/map-build/SKILL.md` | `map-build/build.md` | commit, lockfile, build command, release id |
| map-review | `skills/map-review/SKILL.md` | `map-review/review.md` | author != reviewer, risk level, verdict |
| map-test | `skills/map-test/SKILL.md` | `map-test/test.md`, `map-test/junit.xml` | cases with criteria, unit/e2e balance, no junit failures |
| map-release | `skills/map-release/SKILL.md` | `map-release/release.json`, `map-release/CHANGELOG.md` | semver, canary, rollback, changelog entry |
| map-operate | `skills/map-operate/SKILL.md` | `map-operate/slo.md`, `map-operate/error-budget-policy.md`, `map-operate/alerts.yaml` | SLO fields, budget policy, alert with runbook |
| map-retro | `skills/map-retro/SKILL.md` | `map-retro/postmortem-*.md`, `map-retro/retro-*.md`, `map-retro/next-cycle-input.md` | nine sections, DONE and TODO actions, UTC timeline, handoff |

## State machine

```bash
bash bin/lifecycle.sh status           # current change and stage, or the start command
bash bin/lifecycle.sh start <id>       # create changes/<id>/state.json at map-discover
bash bin/lifecycle.sh next <id>        # the one command to run now
bash bin/lifecycle.sh check <id>       # run the current stage gate
bash bin/lifecycle.sh advance <id>     # gate must pass; then phase moves to the next stage
bash bin/lifecycle.sh adopt <id>      # rebuild a missing state.json from the artifacts already present
```

Rules:

- `advance` runs the gate itself and refuses to move on when it fails.
- `E_STALE` means a later stage directory exists while `state.json` points to an earlier stage; finish the recorded stage or remove the later-stage artifacts first.
- `E_STATE` means `changes/<id>/state.json` is missing; `adopt` rebuilds it from the furthest non-empty artifact directory.
- A change reaches the last phase only through nine gate passes; archive `changes/<id>` manually afterwards.

## Standards baseline

`docs/STANDARDS.md` is the repository-level reference for seven engineering domains:
`coding`, `security`, `quality`, `privacy`, `opensource`, `design` and `crypto`. The
`map-design` gate requires `design.md` to contain a `Standards baseline` section with
one line per domain in the form `- domain | yes|no | standard | reason`. Exactly seven
unique domains are required; `yes` needs a concrete standard or control, `no` needs a
reason. The gate reports `E_STANDARD` for any violation. The selection is reviewed as
part of `map-review`; implementation evidence stays in later stage artifacts.

## Local practices

`docs/practices/README.md` is the entry point. `docs/practices/universal/` holds
ten stage-specific guides (nine stages plus the cross-cutting coding guide).
`docs/practices/packs/` holds optional technology checklists. Design records
`Practice packs: <ids or none>` under Cross-cutting concerns; only selected
packs that match the touched stack are loaded by build and review and tested
by map-test. Every rule has a stable ID, a concrete Do, a Check and an example
or counter-example. `gates/check-practices.sh` checks the library, that each
`Local practices` section has four to six checks naming the exact ID and title
from its linked guide, and that inline and reference-style relative links resolve.
Projects can add their own `AGENTS.md`,
tool configs, target versions and commands on top of these guides.

## Error codes

Each gate prints `FAIL [CODE] message` on stderr and exits 1:

`E_FILE`, `E_SECTION`, `E_FIELD`, `E_EVIDENCE`, `E_EMPTY`, `E_TOO_BROAD`, `E_ALT`, `E_ADR`, `E_STANDARD`, `E_STORY`, `E_ESTIMATE`, `E_DATE`, `E_ADRREF`, `E_COMMIT`, `E_SELF_APPROVE`, `E_RISK`, `E_HIGH_RISK`, `E_VERDICT`, `E_TC`, `E_LEVEL`, `E_JUNIT`, `E_SEMVER`, `E_CANARY`, `E_ROLLBACK`, `E_CHANGELOG`, `E_SLO`, `E_BUDGET`, `E_ALERT`, `E_ACTION`, `E_TIMELINE`, `E_HANDOFF`, `E_STALE`, `E_GATE`, `E_DEMO`, `E_LICENSE`, `E_SPDX`, `E_SECRET`, `E_CRLF`, `E_SYNTAX`, `E_FRONTMATTER`, `E_NAME`, `E_DESC`, `E_TOO_LONG`, `E_SELFCHECK`, `E_STATUS`, `E_ATTRIBUTION`, `E_DRIFT`, `E_DOC`, `E_STATE`, `E_WORKFLOW`, `E_RELEASE`, `E_PRACTICE_FILE`, `E_PRACTICE_INDEX`, `E_PRACTICE_ID`, `E_PRACTICE_RULE`, `E_PRACTICE_PACK`, `E_LINK`.

## Repository gates

| Gate | Checks |
|---|---|
| `gates/check-skill-structure.sh` | frontmatter, name == directory, seven sections, length, active rules |
| `gates/check-catalog.sh` | README skills block matches `skills/` |
| `gates/check-open-source.sh` | LICENSE, SPDX headers, registered links, attribution license vocabulary, license propagation into bootstrap/installed skills, secrets |
| `gates/check-standards.sh` | `docs/STANDARDS.md` has seven non-empty domains and `map-design` references it |
| `gates/check-practices.sh` | required practice guides and packs, hub and stage-skill pointers, rule IDs/fields, exact checklist rule titles, leading pack metadata and inline/reference-style relative links (`E_PRACTICE_*`, `E_LINK`) |
| `gates/check-distribution.sh` | isolated bootstrap smoke tests: the practice tree is copied, AGENTS.md generated bullets are idempotent and legacy installs receive missing notes inside their lifecycle section without overwriting adopter files (`E_DRIFT`) |
| `gates/check-demo.sh` | every stage gate passes on `examples/demo-001` |
| `gates/check-gate-regressions.sh` | every stage gate keeps its contract: valid artifacts pass, mutated artifacts fail with the documented `E_*` code |
| `gates/check-error-codes.sh` | every `E_*` code emitted by the gates or lifecycle is documented (else `E_DOC`) |
| `gates/check-workflows.sh` | CI/release workflow triggers, least-privilege permissions, preflight and release-helper contract, offline release-helper create/edit/error tests (`E_WORKFLOW`, `E_RELEASE`) |
| `gates/all.sh` | runs all of the above |

## For agents

`AGENTS.md` rule 0 requires `bin/lifecycle.sh status` before any action. The suite is designed so a skipped step shows up as a red gate within one step, not at the end of the project.
