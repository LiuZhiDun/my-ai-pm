# Skill suite

Routing index for the nine-stage lifecycle. Keep this file small: it is loaded on every turn.

Engineering standards baseline: see `docs/STANDARDS.md` — selected in `map-design` (`Standards baseline`) and applied in every later stage.

## Loading rules

1. Read `AGENTS.md` first. It points here.
2. Entry point is `map-lifecycle`: it prints the suite path, the entry path, the current stage, and exactly one next command.

3. Run `bash bin/lifecycle.sh status` and load **only** the skill for the reported stage; never load all nine at once.
4. Load `_shared/gate-lib.sh` only when reading or changing a gate.
5. `docs/practices/README.md` is the practice entry point. The stage skill's `Local practices` section names its detailed guide under `docs/practices/universal/`. Load the optional technology packs from `docs/practices/packs/` only when `map-design` selected one for the change and the current work touches that stack; the project's configured tools and stricter project conventions take precedence.

## Stage index

| Order | Skill | One-line purpose |
|---|---|---|
| entry | `map-lifecycle/SKILL.md` | route: state, stage, next command |
| 01 | `map-discover/SKILL.md` | problem and evidence |
| 02 | `map-design/SKILL.md` | approach, standards baseline and ADRs |
| 03 | `map-plan/SKILL.md` | stories and milestones |
| 04 | `map-build/SKILL.md` | commits and builds |
| 05 | `map-review/SKILL.md` | independent review |
| 06 | `map-test/SKILL.md` | proof of done |
| 07 | `map-release/SKILL.md` | version, canary, rollback |
| 08 | `map-operate/SKILL.md` | SLOs and incidents |
| 09 | `map-retro/SKILL.md` | retrospective and handoff |

## Naming and entry

- Every skill directory under `skills/` is prefixed `map-`; the digits in the index below are order only, not part of a name.
- The authoritative order is `PHASES` in `bin/lifecycle.sh`; this table mirrors it.
- `map-lifecycle` is the single entry point: run it first, and let it decide the stage.
- When `changes/<id>/state.json` is missing, `status` infers the stage from the furthest non-empty artifact directory and prints an `adopt` fix command.

## Invariants

- Stage is decided by `changes/<id>/state.json`, not by memory.
- A stage is done only when its gate exits 0.
- Artifacts live under `changes/<id>/<stage>/`; gates read that directory.
- Every skill stays `draft` until it passed two real runs.
