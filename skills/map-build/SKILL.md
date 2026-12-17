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

- **BLD-01 — Slice by one logical change.** Keep each commit reviewable and rollback-able, with its tests and documentation; do not mix unrelated cleanup into a feature or fix.
- **BLD-02 — Protect data and state.** Keep versioned state changes schemaVersion-bumped, migratable, backed up, and fail-closed on migration error.
- **BLD-03 — Use stable errors and honest proof.** Errors carry stable `E_*` codes that say what happened and how to fix it; never present an unrun check or unverified claim as evidence.
- **BLD-04 — Review your diff before committing.** Remove generated files, logs, secrets, scratch notes, and editor settings; run `git diff --check` and the relevant gates.
- **BLD-05 — Record reproducible evidence.** Note the commit or `HEAD`, the actual build and test commands, and the lockfile path or `none`; never invent a lockfile.
- **BLD-06 — Write for the next person.** Use Conventional Commits, plain user-facing language, and update current docs and plans as part of the same change.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 04-build.
- 2026-12-17 added the local build checklist, coding baseline, and optional pack guidance.
