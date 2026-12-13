---
name: NN-name
description: "When to read this skill and what it produces. Keep it specific; this text is the only part loaded until the skill is opened."
metadata:
  phase: "NN"
  status: draft
---

# NN-name

## Trigger

- The situation that makes this stage necessary.

## Input

- Files from the previous stage (`changes/<id>/NN-previous/`).
- Anything the user must supply.

## Steps

1. First concrete action.
2. Second concrete action.

## Criteria

- `NN-name/expected-artifact.md` contains section X, field Y (otherwise `E_CODE`).

## Counter-examples

- A plausible but wrong way to do this stage, and why it fails.

## Self-check

```bash
bash skills/NN-name/gates/check-artifacts.sh changes/<id>
```

## Changelog

- YYYY-MM-DD created.
