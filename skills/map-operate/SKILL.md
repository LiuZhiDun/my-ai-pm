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

## Local practices

Read the detailed guide `docs/practices/universal/operate.md` when a checklist item needs examples or nuance. Apply only what fits the request; the guide is optional.

- **OPS-01 — Write the SLI as a fraction of real events.** Include numerator, denominator, target, and window so the error rate can be computed from the same events.
- **OPS-02 — Turn the error budget into a policy.** Say when releases freeze, who decides, how the decision escalates, and when the policy is reviewed.
- **OPS-03 — Give every alert a runbook.** Each alert names its condition and the steps to triage and mitigate; an alert without an owner or path is undone work.
- **OPS-04 — Separate detection from response.** State how the team notices, how fast, and what they do when the alert fires or users report a problem.
- **OPS-05 — Follow the runbook during an incident.** Stabilize first, record the timeline in UTC, and keep unverified hypotheses labeled as such.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 08-operate.
- 2026-12-17 linked the detailed local practices guide and stage checklist.
