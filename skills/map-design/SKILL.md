---
name: map-design
description: "Use when the problem statement is settled and a technical approach must be chosen: record constraints, goals, alternatives with trade-offs and cross-cutting concerns, and freeze decisions as ADRs."
metadata:
  phase: "02"
  status: active
---

# map-design

Engineering standards baseline: see `docs/STANDARDS.md` — selected in `map-design` (`Standards baseline`) and applied in every later stage.

## Trigger

- `map-discover/problem-statement.md` passed its gate.
- A new decision is needed that will be expensive to change later.

## Input

- `changes/<id>/map-discover/problem-statement.md`.
- Constraints that already exist: team size, stack, deadline, compliance.

## Steps

1. Describe the current situation and the boundary of this change.
2. Write goals and non-goals; non-goals are what keeps the change small.
3. Sketch the approach; name the main components and data flows.
4. Write at least two alternatives, each as a `###` subsection with cost and risk.
5. List cross-cutting concerns: security, privacy, performance, rollback.
6. Add a `## Standards baseline` section with one `- domain | yes|no | standard | reason` row for each of the seven domains in `docs/STANDARDS.md`: `coding`, `security`, `quality`, `privacy`, `opensource`, `design`, `crypto`.
7. Record every irreversible decision as an ADR under `map-design/adr/NNNN-*.md`.

## Criteria

- `map-design/design.md` has sections Background and scope, Goals, Non-goals, Approach, Alternatives, Cross-cutting concerns, Standards baseline (else `E_SECTION`).
- Alternatives has at least two `###` subsections and one trade-off word (`trade-off`, `cost`, `drawback`) (else `E_ALT`).
- Standards baseline has exactly seven unique domain rows; `applies` is `yes` or `no`; a `yes` row names a concrete standard or control (not empty, `-` or `N/A`); a `no` row has a non-empty reason (else `E_STANDARD`).
- Every ADR has context, decision, and `Status: proposed|accepted|rejected|superseded` (else `E_ADR`).

## Counter-examples

- One "approach" with no alternative, so the decision cannot be reviewed.
- ADR status missing or written as prose in the body.
- Cross-cutting concerns listed as "none".
- Standards baseline left out, a domain invented or duplicated, or every domain marked `yes` without naming a standard.

## Self-check

```bash
bash skills/map-design/gates/check-artifacts.sh changes/<id>
```

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 02-design.
- 2026-12-16 added the seven-domain standards baseline and `E_STANDARD`.
