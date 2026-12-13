# Skill suite

Routing index for the nine-stage lifecycle. Keep this file small: it is loaded on every turn.

## Loading rules

1. Read `AGENTS.md` first. It points here.
2. Run `bash bin/lifecycle.sh status` and load **only** the skill for the reported stage; never load all nine at once.
3. Load `_shared/gate-lib.sh` only when reading or changing a gate.

## Stage index

| Stage | Skill | One-line purpose |
|---|---|---|
| 00 | `00-lifecycle/SKILL.md` | route: state, stage, next command |
| 01 | `01-discover/SKILL.md` | problem and evidence |
| 02 | `02-design/SKILL.md` | approach and ADRs |
| 03 | `03-plan/SKILL.md` | stories and milestones |
| 04 | `04-build/SKILL.md` | commits and builds |
| 05 | `05-review/SKILL.md` | independent review |
| 06 | `06-test/SKILL.md` | proof of done |
| 07 | `07-release/SKILL.md` | version, canary, rollback |
| 08 | `08-operate/SKILL.md` | SLOs and incidents |
| 09 | `09-retro/SKILL.md` | retrospective and handoff |

## Invariants

- Stage is decided by `changes/<id>/state.json`, not by memory.
- A stage is done only when its gate exits 0.
- Artifacts live under `changes/<id>/<stage>/`; gates read that directory.
- Every skill stays `draft` until it passed two real runs.
