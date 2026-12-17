---
name: map-name
description: "One specific sentence: when to use this skill and what it produces."
metadata:
  phase: "NN"
  status: draft
---

# map-name

One paragraph: what this stage owns and what it must not do.

Engineering standards baseline: see `docs/STANDARDS.md` — selected in `map-design` (`Standards baseline`) and applied in every later stage.

## Trigger

- When this stage starts.
- When the earlier stage's artifact changed and this one may be stale.

## Input

- Files from the previous stage (`changes/<id>/map-previous/`).
- This stage's gate: `skills/map-name/gates/check-artifacts.sh`.

## Steps

1. Copy the needed template into `changes/<id>/map-name/` and fill every placeholder.
2. Keep every claim verifiable; mark guesses `unverified` and set their source to `self`.
3. Run the self-check, fix failures, then run the stage gate.

## Criteria

- `map-name/expected-artifact.md` contains section X, field Y (otherwise `E_CODE`).
- A claim has a source or is explicitly marked unverified.

## Counter-examples

- Writing the artifact without reading the previous stage.
- Treating a draft as approved; the gate decides, not the author.

## Self-check

```bash
bash skills/map-name/gates/check-artifacts.sh changes/<id>
```

## Local practices

Link the relevant detailed guide under `docs/practices/universal/` for the stage this skill owns. Add four to six short stage-specific checks named with a stable prefix such as `NEW-01`. Keep the checklist actionable and consistent with the detailed guide; do not paste the guide into this skill.

## Changelog

- YYYY-MM-DD created.
