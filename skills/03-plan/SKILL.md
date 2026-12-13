---
name: 03-plan
description: "Use when the design is agreed and the work must be split: stories with measurable acceptance, estimates no longer than two weeks, dated milestones, and real ADR references."
metadata:
  phase: "03"
  status: draft
---

# 03-plan

## Trigger

- `02-design/design.md` and its ADR passed the gate.
- The work still has an unknown order, size or owner.

## Input

- `changes/<id>/02-design/design.md`, `02-design/adr/`.
- Delivery target dates and available capacity.

## Steps

1. Split the design into stories small enough to finish and verify.
2. For each story write measurable acceptance criteria, not intentions.
3. Estimate each story in days; anything above two weeks is split again.
4. Group stories into milestones, each with a date and a gate checkpoint.
5. Reference accepted ADRs where the design decision belongs.

## Criteria

- `03-plan/stories.md` has story blocks with `- Acceptance:` and `- Estimate:` (else `E_STORY`).
- Every estimate is `<= 14d` (else `E_ESTIMATE`).
- `03-plan/milestones.md` has at least one milestone line (`## ...` or `- ...`) carrying a `YYYY-MM-DD` date (else `E_DATE`).
- Every `ADR-\d+` reference exists under `02-design/adr/` (else `E_ADRREF`).

## Counter-examples

- Story "build the backend" with estimate "some weeks".
- Acceptance "it works", which no test can decide.
- Milestone "soon" without a date.

## Self-check

```bash
bash skills/03-plan/gates/check-artifacts.sh changes/<id>
```

## Changelog

- 2026-12-13 created.
