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

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 04-build.
