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

- **PLAN-01 — Slice stories around a delivered outcome.** Prefer a thin end-to-end slice that produces something checkable over a layer whose value cannot be seen until every other layer is done. Give each story one accountable outcome and reference the ADR that constrains it. If work has unavoidable dependencies, state them in order.
- **PLAN-02 — Write acceptance that a test could decide.** State concrete conditions with inputs or surfaces, the action and the observable expected result. Include at least the important failure or boundary criterion when the story touches validation or error behavior. Tie each acceptance to a named check, command, artifact or inspection.
- **PLAN-03 — Estimate honestly and split anything above two weeks.** Estimate in days of actual effort and include implementation, tests, docs, review and release work. If a story exceeds 14 days, has unknown feasibility or hides a research spike, split it. Time-box investigation and state what decision the result unlocks.
- **PLAN-04 — Order work by risk and attach milestones to evidence.** Put the riskiest assumption or highest-impact unknown early behind a time-boxed checkpoint. Give each milestone a date, the stories it contains and the gate or demonstration that proves progress. Respect hard external dates separately from internal checkpoints.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 03-plan.
- 2026-12-17 linked the detailed local practices guide and stage checklist.
