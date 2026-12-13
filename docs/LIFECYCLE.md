# Lifecycle contract

Nine stages, one executable gate each. A stage is done only when its gate exits 0.

## Stages

| Stage | Skill | Required artifacts | Gate |
|---|---|---|---|
| 01-discover | `skills/01-discover/SKILL.md` | `01-discover/problem-statement.md` | seven sections, evidence link, non-empty No-gos |
| 02-design | `skills/02-design/SKILL.md` | `02-design/design.md`, `02-design/adr/*.md` | six sections, two alternatives with trade-offs, valid ADR |
| 03-plan | `skills/03-plan/SKILL.md` | `03-plan/stories.md`, `03-plan/milestones.md` | stories with acceptance and estimate, dated milestones, real ADR refs |
| 04-build | `skills/04-build/SKILL.md` | `04-build/build.md` | commit, lockfile, build command, release id |
| 05-review | `skills/05-review/SKILL.md` | `05-review/review.md` | author != reviewer, risk level, verdict |
| 06-test | `skills/06-test/SKILL.md` | `06-test/test.md`, `06-test/junit.xml` | cases with criteria, unit/e2e balance, no junit failures |
| 07-release | `skills/07-release/SKILL.md` | `07-release/release.json`, `07-release/CHANGELOG.md` | semver, canary, rollback, changelog entry |
| 08-operate | `skills/08-operate/SKILL.md` | `08-operate/slo.md`, `08-operate/error-budget-policy.md`, `08-operate/alerts.yaml` | SLO fields, budget policy, alert with runbook |
| 09-retro | `skills/09-retro/SKILL.md` | `09-retro/postmortem-*.md`, `09-retro/retro-*.md`, `09-retro/next-cycle-input.md` | nine sections, DONE and TODO actions, UTC timeline, handoff |

## State machine

```bash
bash bin/lifecycle.sh status           # current change and stage, or the start command
bash bin/lifecycle.sh start <id>       # create changes/<id>/state.json at 01-discover
bash bin/lifecycle.sh next <id>        # the one command to run now
bash bin/lifecycle.sh check <id>       # run the current stage gate
bash bin/lifecycle.sh advance <id>     # gate must pass; then phase moves to the next stage
```

Rules:

- `advance` runs the gate itself and refuses to move on when it fails.
- `E_STALE` means a later stage directory exists while `state.json` points to an earlier stage; finish the recorded stage or remove the later-stage artifacts first.
- A change reaches the last phase only through nine gate passes; archive `changes/<id>` manually afterwards.

## Error codes

Each gate prints `FAIL [CODE] message` on stderr and exits 1:

`E_FILE`, `E_SECTION`, `E_FIELD`, `E_EVIDENCE`, `E_EMPTY`, `E_TOO_BROAD`, `E_ALT`, `E_ADR`, `E_STORY`, `E_ESTIMATE`, `E_DATE`, `E_ADRREF`, `E_COMMIT`, `E_SELF_APPROVE`, `E_RISK`, `E_HIGH_RISK`, `E_VERDICT`, `E_TC`, `E_LEVEL`, `E_JUNIT`, `E_SEMVER`, `E_CANARY`, `E_ROLLBACK`, `E_CHANGELOG`, `E_SLO`, `E_BUDGET`, `E_ALERT`, `E_ACTION`, `E_TIMELINE`, `E_HANDOFF`, `E_STALE`, `E_GATE`, `E_DEMO`, `E_LICENSE`, `E_SPDX`, `E_SECRET`, `E_CRLF`, `E_SYNTAX`, `E_FRONTMATTER`, `E_NAME`, `E_DESC`, `E_TOO_LONG`, `E_SELFCHECK`, `E_STATUS`, `E_ATTRIBUTION`, `E_DRIFT`, `E_DOC`.

## Repository gates

| Gate | Checks |
|---|---|
| `gates/check-skill-structure.sh` | frontmatter, name == directory, seven sections, length, active rules |
| `gates/check-catalog.sh` | README skills block matches `skills/` |
| `gates/check-open-source.sh` | LICENSE, SPDX headers, registered links, secrets |
| `gates/check-demo.sh` | every stage gate passes on `examples/demo-001` |
| `gates/check-gate-regressions.sh` | every stage gate keeps its contract: valid artifacts pass, mutated artifacts fail with the documented `E_*` code |
| `gates/check-error-codes.sh` | every `E_*` code emitted by the gates or lifecycle is documented (else `E_DOC`) |
| `gates/all.sh` | runs all of the above |

## For agents

`AGENTS.md` rule 0 requires `bin/lifecycle.sh status` before any action. The suite is designed so a skipped step shows up as a red gate within one step, not at the end of the project.
