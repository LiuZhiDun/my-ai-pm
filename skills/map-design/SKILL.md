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
8. Under `## Cross-cutting concerns`, record `Practice packs: <comma-separated ids or none>. <reason>` using ids from `docs/practices/packs/`; a selected pack adds its checks only when the work touches that stack.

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

## Local practices

Read the detailed guide `docs/practices/universal/design.md` when a checklist item needs examples or nuance. Apply only what fits the request; the guide is optional.

- **DES-01 — Stay inside one clear boundary.** Reuse the problem statement's customer and success criterion, and keep non-goals visible in every alternative.
- **DES-02 — Compare at least two roads.** Describe each option's cost, risk, rejected reason, and what would reverse the decision; include "do less or defer".
- **DES-03 — Pick the simplest sufficient mechanism.** Prefer an existing repository capability over a new dependency and name the operational cost of each added component.
- **DES-04 — Treat cross-cutting concerns as design inputs.** Name misuse, data exposure, performance, accessibility, failure handling, and rollback as applicable instead of "none".
- **DES-05 — Negotiate the rules before code.** Decide coding, security, quality, privacy, open-source, design, and crypto obligations explicitly; in cross-cutting concerns write `Practice packs: <ids or none>. <reason>` and load a selected pack only when its stack is touched.
- **DES-06 — Freeze only decisions worth it.** Record each costly-to-reverse choice as an ADR with context, decision, alternatives, consequences, and status; defer reversible details.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 02-design.
- 2026-12-16 added the seven-domain standards baseline and `E_STANDARD`.
- 2026-12-17 added optional stack pack selection and a local design checklist.
