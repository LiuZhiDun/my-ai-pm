---
name: map-operate
description: "Use when the change is live: keep SLOs with a denominator, enforce an error-budget policy, and make every alert carry a runbook."
metadata:
  phase: "08"
  status: active
---

# map-operate

Engineering standards baseline: see `docs/STANDARDS.md` — selected in `map-design` (`Standards baseline`) and applied in every later stage.

## Trigger

- The change is serving real traffic.
- An alert fires or users report a problem.

## Input

- `map-release/release.json` and the live metrics.
- The existing on-call rotation.

## Steps

1. Write one SLO with a numerator, a denominator, a target and a window.
2. Turn the error budget into a policy: when to freeze and who decides.
3. Register alerts with names, conditions and runbooks.
4. When an incident happens, follow the runbook before changing anything.

## Criteria

- `map-operate/slo.md` has service, sli_numerator, sli_denominator, target, window (else `E_SLO`). target is a percentage (99%) or a fraction (0.99).
- `map-operate/error-budget-policy.md` has freeze_threshold, freeze_scope, escalation, review_date (else `E_BUDGET`); review_date is `YYYY-MM-DD`.
- Every alert block in `map-operate/alerts.yaml` has its own `runbook:` (else `E_ALERT`).

## Counter-examples

- SLO without a denominator, so the error rate cannot be computed.
- Alerts that route to nobody.
- Freezing releases only after the incident is over.

## Self-check

```bash
bash skills/map-operate/gates/check-artifacts.sh changes/<id>
```

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 08-operate.
