---
name: 02-design
description: "Use when the problem statement is settled and a technical approach must be chosen: record constraints, goals, alternatives with trade-offs and cross-cutting concerns, and freeze decisions as ADRs."
metadata:
  phase: "02"
  status: draft
---

# 02-design

## Trigger

- `01-discover/problem-statement.md` passed its gate.
- A new decision is needed that will be expensive to change later.

## Input

- `changes/<id>/01-discover/problem-statement.md`.
- Constraints that already exist: team size, stack, deadline, compliance.

## Steps

1. Describe the current situation and the boundary of this change.
2. Write goals and non-goals; non-goals are what keeps the change small.
3. Sketch the approach; name the main components and data flows.
4. Write at least two alternatives, each as a `###` subsection with cost and risk.
5. List cross-cutting concerns: security, privacy, performance, rollback.
6. Record every irreversible decision as an ADR under `02-design/adr/NNNN-*.md`.

## Criteria

- `02-design/design.md` has sections Background and scope, Goals, Non-goals, Approach, Alternatives, Cross-cutting concerns (else `E_SECTION`).
- Alternatives has at least two `###` subsections and one trade-off word (`trade-off`, `cost`, `drawback`) (else `E_ALT`).
- Every ADR has context, decision, and `Status: proposed|accepted|rejected|superseded` (else `E_ADR`).

## Counter-examples

- One "approach" with no alternative, so the decision cannot be reviewed.
- ADR status missing or written as prose in the body.
- Cross-cutting concerns listed as "none".

## Self-check

```bash
bash skills/02-design/gates/check-artifacts.sh changes/<id>
```

## Changelog

- 2026-12-13 created.
