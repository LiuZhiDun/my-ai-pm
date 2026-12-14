# AGENTS.md

> Hard rules for AI agents working in this repository. Read this file first, then `skills/SUITE.md`.
> These rules are deliberately project-agnostic: they must hold for any repository that adopts this suite.

## 0. Read the state before acting

**Before any action**, run:

```bash
bash bin/lifecycle.sh status
```

- No change in progress: create one with the `start` command it prints. Do not invent artifacts.
- A change is in progress: obey the reported stage and do only what that stage does.
- State and artifacts disagree (`STALE_STATE`): fix the state or the artifacts first; never move on.

The common failure of ignoring rule 0: jumping straight into code and skipping discovery, design and planning, which forces a rewrite later.

## Hard rules

1. `bash gates/all.sh` must be green before hand-off
   - Run it at the end of every stage; fix failures instead of committing and patching later.
2. Every bug fix needs a failing-then-passing regression case
   - Record "fails before, passes after" in a `map-review`/`map-test` case;
   - a fix without a regression case is not done.
3. Commit only necessary files
   - No secrets, editor configs, generated output, logs, or personal scratch files in the repository.
4. State changes must update the change record
   - When `state.json` or a stage artifact changes, update `changes/<id>/` in the same step.
5. Never fabricate and never fetch private data
   - Mark unverified claims `unverified`, source `self`;
   - external material must match what is registered in `docs/ATTRIBUTION.md`, and no long copyrighted excerpts.
6. Conventional Commits
   - Commit message format: `type(scope): description`.
   - Types: `feat`, `fix`, `docs`, `chore`, `refactor`, `perf`, `test`, `build`, `ci`, `revert`.
   - One commit = one logical change; split unrelated changes into separate commits.
7. Single responsibility
   - One module or function does one thing.
   - Extract shared logic into one helper and reuse it everywhere; never copy-paste the same logic across call sites.
8. Official documentation first
   - Verify a capability against the official documentation of the tool or platform before relying on it.
   - Another implementation is only a reference, not the contract.
9. Tests are isolated and offline
   - Tests use a temporary home directory, an injected clock, and no network.
   - Write the failing test case before the fix.
10. Documentation stays in sync
    - Update docs in the same commit as the code they describe.
    - Expired proposals, one-off specs and historical discussions move to `docs/archive/` (gitignored), not the active tree.
11. Unified preflight
    - Before declaring work done, run `bash scripts/preflight.sh` (Windows: `powershell scripts/preflight.ps1`, or `pwsh` when installed).
    - Preflight runs the gates, checks the working tree is clean, and compares the optional deployment target.
    - Anything red is fixed before hand-off.
12. Error contract
    - Use stable `E_*` codes; never invent a new code for the same condition.
    - Every error message states what happened, why, and how to fix it.
13. Versioning at release
    - Change the version only when releasing.
    - Update the change's `map-release/CHANGELOG.md` and active document headers in the same release commit.
14. Data format changes
    - Bump `schemaVersion`, ship a migration, and take a backup.
    - Migration failure is fail-closed: never leave a half-written state on disk.
15. User-facing copy
    - Write plain, supportive language; no blame, scoring or judgement in user-visible text.
16. Keep the repository shippable
    - The default branch must always be usable as-is: runtime code, necessary tests, current docs, and configs only.