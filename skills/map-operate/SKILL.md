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

- **OPR-01 — Define service-level indicators from the user's point of view.** For each important service-level indicator state the good event, numerator, denominator, measurement window and data source. Set a service-level objective with a target and window that reflects what users need, not what the server finds convenient. Pair latency or throughput with correctness where shortcuts could cheat the target.
- **OPR-02 — Turn the error budget into an explicit policy.** Compute allowed unreliability from the SLO over the same window (for example, 99.0% objective allows about 1% bad events, or roughly 6.7 hours in 28 days). State thresholds for normal operation, warning and exhaustion, what changes at each level, who can approve exceptions and how the budget resets. Prefer freezing risky releases and directing effort to reliability when exhausted instead of punishing people.
- **OPR-03 — Alert on symptoms with an owner and a runbook.** Create alerts for user-visible symptoms or fast error-budget burn that require action. Include clear trigger thresholds, severity, responsible service or rotation, and a link to a runbook. Ensure the alert fires before the SLO is breached where possible; deduplicate noisy correlated signals.
- **OPR-04 — Keep runbooks short, safe and current.** Write steps to confirm the symptom, check likely causes, apply the safest mitigation, escalate if not improving and verify recovery. Include exact commands or console locations where possible, expected output, access requirements and warnings about actions that could worsen data loss. Note rollback inside the runbook, not only in release notes.
- **OPR-05 — Review incidents and near misses without blame.** Record a UTC timeline of detection, response, mitigation and recovery; separate facts from assumptions. Look for contributing conditions in system design, tooling, docs and escalation, and assign a small number of owned, dated follow-ups. Update the SLO, alert, runbook or tests when the system allowed the failure.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 08-operate.
- 2026-12-17 linked the detailed local practices guide and stage checklist.
