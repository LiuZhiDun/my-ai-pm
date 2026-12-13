# AGENTS.md

> Hard rules for AI agents working in this repository. Read this file first, then `skills/SUITE.md`.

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
   - Record "fails before, passes after" in a `05-review`/`06-test` case;
   - a fix without a regression case is not done.
3. Commit only necessary files
   - Do not commit personal artifacts under `changes/` (already gitignored), secrets, or editor configs.
4. State changes must update the change record
   - When `state.json` or a stage artifact changes, update `changes/<id>/` in the same step.
5. Never fabricate and never fetch private data
   - Mark unverified claims `unverified`, source `self`;
   - external material must match what is registered in `docs/ATTRIBUTION.md`, and no long copyrighted excerpts.
