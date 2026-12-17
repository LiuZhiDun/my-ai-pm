# Contributing

How to add or change a stage skill in this repository.

## Workflow

1. Run `bash bin/lifecycle.sh status`. If a change is in progress, stay in the reported stage.
2. Create a change when needed: `bash bin/lifecycle.sh start <id>`.
3. Edit the skill, its gate and its demo artifacts together; do not change the contract in one file only. When the change affects standards selection, also update `docs/STANDARDS.md`, the regression fixture in `gates/check-gate-regressions.sh` and `gates/check-standards.sh`.
4. Run `bash scripts/preflight.sh` (Windows: `powershell scripts/preflight.ps1`) and fix every failure.
5. Commit only necessary files, with a message that says what changed and why.

## Adding a skill

1. Copy `skills/_template/SKILL.md` to `skills/map-<name>/SKILL.md`.
2. Set `name` to the directory name exactly, and write a specific `description`.
3. Fill the seven sections: Trigger, Input, Steps, Criteria, Counter-examples, Self-check, Changelog.
4. Add `gates/check-artifacts.sh`; it takes a change directory and exits 0 or 1.
5. Add the skill to the README skills block; `gates/check-catalog.sh` enforces the match.
6. Add a `Local practices` section with four to six short stage checks and a pointer to the matching guide in `docs/practices/universal/`. Each check uses `- **ID — Title.**` copied from a rule in a linked guide, followed by the action or evidence to apply. Add or update that guide with globally unique rule IDs and Do/Check/example fields; register new guides and packs in `docs/practices/README.md`.
7. Keep the skill `draft` until it has passed two real runs.

## Style

- English only in skills, docs and scripts; no emoji.
- Prefer exit codes and specific error codes over prose instructions.
- Keep a skill under 500 lines.
- Register every new external link in `docs/ATTRIBUTION.md`; use short paraphrases, never long copyrighted excerpts.
- Keep the seven standards domains (`coding`, `security`, `quality`, `privacy`, `opensource`, `design`, `crypto`) in sync across `docs/STANDARDS.md`, the design skill, the demo and the regression fixture.
- Record every failure that taught you something in `skills/_incidents/`.
- Practice rules are original synthesis with an owner and source note, never copied external text. Optional packs must open with `pack`, `status`, `applies-when` and `source` bullets before the first section; add a new technology pack only when its compatibility and ownership are verified.
- Run `bash gates/check-practices.sh` after changing guides, packs or stage practice checklists, and `bash gates/check-distribution.sh` after changing bootstrap or generated guidance. Do not edit installed copies in `~/.dsh/skills`; change `skills/` here and reinstall with `bash scripts/install-dsh-skills.sh`.
