---
name: map-build
description: "Use when implementation starts: commit in reviewable slices, keep builds reproducible and dependencies locked, and record commit, lockfile and build command for the release."
metadata:
  phase: "04"
  status: active
---

# map-build

Engineering standards baseline: see `docs/STANDARDS.md` — selected in `map-design` (`Standards baseline`) and applied in every later stage.

## Trigger

- `map-plan/stories.md` passed its gate.
- Code, configuration or infrastructure is about to change.

## Input

- Stories with acceptance criteria.
- The lockfile and build command that already exist in the repository.

## Steps

1. Pick one story at a time and keep each commit reviewable on its own.
2. Write the commit message that explains what changed and why.
3. Keep dependencies locked; never build from floating versions.
4. Run the build locally and record the exact command.
5. Record commit, lockfile, build command and release id in the build note.

## Criteria

- `map-build/build.md` has fields `commit`, `lockfile`, `Build command`, `release id` (else `E_FIELD`).
- Commit is a 40-character SHA or `HEAD` (else `E_COMMIT`).
- The lockfile exists in the repository unless it is `none` (else `E_FILE`).

## Counter-examples

- One commit containing an unrelated refactor.
- Building from `latest` without a lockfile.
- Recording "same as before" instead of the actual commit.

## Self-check

```bash
bash skills/map-build/gates/check-artifacts.sh changes/<id>
```

## Local practices

Read `docs/practices/universal/build.md` for the build checklist and `docs/practices/universal/coding.md` for the stack-neutral coding baseline when a rule needs context. Apply the selected optional stack packs only where they fit. The project's existing conventions take precedence.

- **BLD-01 — Read the working state before editing.** Run the repository's status command first, identify the current stage and inspect existing uncommitted changes. Read a file before overwriting or patching it. Never discard or reformat another person's work to make your diff cleaner.
- **BLD-02 — Commit one logical change with a useful message.** Use a Conventional Commit such as `fix(parser): reject duplicate rule ids` or `feat(gates): validate practice pack metadata`. Keep the description specific and add a body when the reason is not obvious. Include code, its tests and its docs in the same logical commit; never commit secrets, logs, generated caches or personal scratch files.
- **BLD-03 — Reproduce a bug before fixing it.** For every defect, add a regression case that fails on the current code for the expected reason, then make the smallest fix and rerun the same case until it passes. Record the failing-before and passing-after evidence. New behavior likewise gets its check written against agreed acceptance, not against whatever the implementation happens to do.
- **BLD-04 — Make builds and dependencies reproducible.** Use the repository's pinned toolchain and committed lockfile; never resolve "latest" during a build. Add a dependency only after checking its licence, maintenance and security posture, then lock it. Record the exact build or verification command that actually ran, not a friendlier command you did not execute.
- **BLD-05 — Keep refactoring and behavior changes separate.** Refactor under existing tests without changing observable behavior. When behavior must change, make that commit explicit and update its tests and docs. Extract a shared helper when the same rule appears at multiple call sites, and remove the superseded copies in the same change.
- **BLD-06 — Update the change record and docs in the same step.** When code, behavior or a process contract changes, update its current docs and the active `changes/<id>/` artifacts before moving on. Keep the build record factual: full commit SHA, lockfile or `none`, exact command and release identifier. If a check is red or not run, say so; never mark evidence complete on the strength of a different check.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 04-build.
- 2026-12-17 added the local build checklist, coding baseline, and optional pack guidance.
