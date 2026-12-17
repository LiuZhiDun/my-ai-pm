# Build practices

Use with `map-build`. Make each change small enough to review, prove it with a check and leave an honest record. Apply [coding.md](coding.md) as well; the stage contract is in [docs/LIFECYCLE.md](../../LIFECYCLE.md).

## Rules

### BLD-01 Read the working state before editing

- **Do:** Run the repository's status command first, identify the current stage and inspect existing uncommitted changes. Read a file before overwriting or patching it. Never discard or reformat another person's work to make your diff cleaner.
- **Check:** You can list which files you are about to change, whether they were already modified and which stage gate currently applies. Run the relevant baseline check before your first edit so a pre-existing failure is not mistaken for your regression.
- **Example:** `git status --short` plus the lifecycle `status` command shows both workspace and process state. If unrelated edits exist, leave them untouched and scope your commits to your own files.

### BLD-02 Commit one logical change with a useful message

- **Do:** Use a Conventional Commit such as `fix(parser): reject duplicate rule ids` or `feat(gates): validate practice pack metadata`. Keep the description specific and add a body when the reason is not obvious. Include code, its tests and its docs in the same logical commit; never commit secrets, logs, generated caches or personal scratch files.
- **Check:** Review the staged file list and `git diff --cached`. Each commit can be explained in one sentence and reverted without dragging unrelated work along.
- **Counter-example:** `update stuff` mixing a refactor, a release bump and an unrelated formatting sweep is neither reviewable nor safely revertible.

### BLD-03 Reproduce a bug before fixing it

- **Do:** For every defect, add a regression case that fails on the current code for the expected reason, then make the smallest fix and rerun the same case until it passes. Record the failing-before and passing-after evidence. New behavior likewise gets its check written against agreed acceptance, not against whatever the implementation happens to do.
- **Check:** Temporarily reason about or run the new test on the pre-fix tree: it must fail, and the failure must be the one you intend. After the fix both the regression and the surrounding suite pass. A test that passes before the change proves nothing about the bug.
- **Example:** A duplicate-ID bug gets a fixture with two `CODE-01` headings; before the fix the gate exits 0, after it exits 1 with `E_PRACTICE_ID` and names both locations.

### BLD-04 Make builds and dependencies reproducible

- **Do:** Use the repository's pinned toolchain and committed lockfile; never resolve "latest" during a build. Add a dependency only after checking its licence, maintenance and security posture, then lock it. Record the exact build or verification command that actually ran, not a friendlier command you did not execute.
- **Check:** A fresh checkout uses only recorded setup steps and succeeds without network when the project claims offline tests. If there is no package lockfile, record `lockfile: none`; do not invent one for a dependency-free change.
- **Example:** Run `bash gates/all.sh` from the repository root and record that command. For a no-dependency shell suite, `lockfile: none` is accurate; claiming a nonexistent lockfile is not.

### BLD-05 Keep refactoring and behavior changes separate

- **Do:** Refactor under existing tests without changing observable behavior. When behavior must change, make that commit explicit and update its tests and docs. Extract a shared helper when the same rule appears at multiple call sites, and remove the superseded copies in the same change.
- **Check:** The diff of a pure refactor changes structure and names, not outputs or error contracts. The behavioral commit names the intended change and proves old and new behavior where compatibility matters.
- **Example:** Moving duplicated link handling into one helper is a refactor. Also changing which links count as valid is a feature or fix with its own cases and documentation.

### BLD-06 Update the change record and docs in the same step

- **Do:** When code, behavior or a process contract changes, update its current docs and the active `changes/<id>/` artifacts before moving on. Keep the build record factual: full commit SHA, lockfile or `none`, exact command and release identifier. If a check is red or not run, say so; never mark evidence complete on the strength of a different check.
- **Check:** `bash bin/lifecycle.sh check <id>` for `map-build` passes, docs describe the new behavior and `bash gates/all.sh` is green before hand-off. Any flaky or skipped check is listed as a limitation for test and review, not hidden.
- **Example:** Adding `E_PRACTICE_ID` requires documenting it beside the other error codes, exercising it in a regression fixture and citing the passing gate output. The [repository workflow](../../LIFECYCLE.md) remains the authoritative stage map.

## Sources and ownership

Original synthesis for this MIT-licensed suite from general version-control, reproducible-build and test-driven-fix practice; no external text is copied. Related registered references are in [docs/STANDARDS.md](../../STANDARDS.md) and [docs/ATTRIBUTION.md](../../ATTRIBUTION.md). Next: [review.md](review.md).
