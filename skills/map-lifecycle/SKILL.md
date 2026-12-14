---
name: map-lifecycle
description: "Entry point for any work in this repository: read the change state, report the current stage, and print exactly one next command. Use at the start of every task, before touching files."
metadata:
  phase: "00"
  status: draft
---

# map-lifecycle

Route the work. Do not do any stage's job here.

## Trigger

- Starting any task in this repository.
- The user asks "where are we" or "what next".
- A tool or document changed and the stage may be stale.

## Input

- `changes/<id>/state.json` (or no change yet).
- `bin/lifecycle.sh` output.

## Steps

1. Run `bash bin/lifecycle.sh status`. It prints the suite path, the entry path and the stage first.
2. If it prints `NO_CHANGE`, offer the printed `start` command; do not create artifacts before `start`.
3. If it prints `STALE_STATE`, fix the state or the missing artifact before anything else.
4. If it prints `WARN [E_STATE]`, an inferred stage is shown; confirm it, then run the printed `adopt` command so `state.json` exists again.
5. Load only the skill for the reported stage, then run `bash bin/lifecycle.sh next <id>`.
6. Report the stage and the one next command; do not list the whole suite.

## Criteria

- The reported stage matches `state.json`, or is explicitly marked inferred.
- Exactly one next command is printed.
- No artifact is written in a stage other than the reported one.

## Counter-examples

- Listing all nine stages and asking the user to choose.
- Writing `map-discover/problem-statement.md` before `start` created the change.
- Advancing by editing `state.json` by hand.

## Self-check

```bash
bash bin/lifecycle.sh status
bash bin/lifecycle.sh next
```

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 00-lifecycle; adds stage inference and `adopt`.
