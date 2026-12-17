---
name: map-plan
description: "Use when the design is agreed and the work must be split: stories with measurable acceptance, estimates no longer than two weeks, dated milestones, and real ADR references."
metadata:
  phase: "03"
  status: active
---

# map-plan

Engineering standards baseline: see `docs/STANDARDS.md` — selected in `map-design` (`Standards baseline`) and applied in every later stage.

## Trigger

- `map-design/design.md` and its ADR passed the gate.
- The work still has an unknown order, size or owner.

## Input

- `changes/<id>/map-design/design.md`, `map-design/adr/`.
- Delivery target dates and available capacity.

## Steps

1. Split the design into stories small enough to finish and verify.
2. For each story write measurable acceptance criteria, not intentions.
3. Estimate each story in days; anything above two weeks is split again.
4. Group stories into milestones, each with a date and a gate checkpoint.
5. Reference accepted ADRs where the design decision belongs.

## Criteria

- `map-plan/stories.md` has story blocks with `- Acceptance:` and `- Estimate:` (else `E_STORY`).
- Every estimate is `<= 14d` (else `E_ESTIMATE`).
- `map-plan/milestones.md` has at least one milestone line (`## ...` or `- ...`) carrying a `YYYY-MM-DD` date (else `E_DATE`).
- Every `ADR-\d+` reference exists under `map-design/adr/` (else `E_ADRREF`).

## Counter-examples

- Story "build the backend" with estimate "some weeks".
- Acceptance "it works", which no test can decide.
- Milestone "soon" without a date.

## Self-check

```bash
bash skills/map-plan/gates/check-artifacts.sh changes/<id>
```

## Local practices

Read the detailed guide `docs/practices/universal/plan.md` when a checklist item needs examples or nuance. Apply only what fits the request; the guide is optional.

- **PLAN-01 — Make each story independently decidable.** A reviewer must be able to see when it is done from its acceptance checks and evidence, not from progress language.
- **PLAN-02 — Put a real range on work.** Give the estimate, its basis, and what would change it; split stories larger than fourteen days.
- **PLAN-03 — Cut vertical slices.** Each story should cross the layers needed for observable value, include its checks, and leave the default branch usable.
- **PLAN-04 — Order by unknowns and dependencies.** Pull forward the riskiest assumption, list blockers, and record what is deliberately deferred.
- **PLAN-05 — Anchor milestones to dates and gates.** Give every milestone a date and the gate or decision it unlocks, tied to accepted ADRs where relevant.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 03-plan.
- 2026-12-17 linked the detailed local practices guide and stage checklist.
