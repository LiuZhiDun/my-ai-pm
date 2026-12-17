---
name: map-release
description: "Use when a verified change ships: version it with semantic versioning, make the changelog entry match, and define a canary and a rollback before traffic moves."
metadata:
  phase: "07"
  status: active
---

# map-release

Engineering standards baseline: see `docs/STANDARDS.md` — selected in `map-design` (`Standards baseline`) and applied in every later stage.

## Trigger

- Tests pass and the change is ready for users.
- A hotfix must go out without losing rollback ability.

## Input

- `map-test/test.md` and the green report.
- The bump reason: breaking, feature or fix.

## Steps

1. Choose the bump: major, minor or patch, with the reason recorded.
2. Update the version and add the changelog entry for it.
3. Define the canary: percentage, duration, metric and threshold.
4. Define the rollback: trigger, action and owner.
5. Run the canary and only then continue to full traffic.

## Criteria

- `map-release/release.json` has version, date, bump, canary{percent,duration,metric,threshold} and rollback{trigger,action,owner} (else `E_FIELD`/`E_CANARY`/`E_ROLLBACK`).
- Version is valid semver; bump is major, minor or patch (else `E_SEMVER`); date is a real calendar date (else `E_DATE`).
- `map-release/CHANGELOG.md` has an entry `## [version]` matching the release (else `E_CHANGELOG`).

## Counter-examples

- Shipping a breaking change as a patch.
- Canary without a threshold, so nobody knows when to stop.
- Rollback described as "revert if it breaks".

## Self-check

```bash
bash skills/map-release/gates/check-artifacts.sh changes/<id>
```

## Local practices

Read the detailed guide `docs/practices/universal/release.md` when a checklist item needs examples or nuance. Apply only what fits the request; the guide is optional.

- **REL-01 — Choose the version by impact.** Record why the bump is major, minor, or patch; release only when the change is verified.
- **REL-02 — Keep changelog and version in one release commit.** Update active doc headers and the change's changelog together; never backdate a release.
- **REL-03 — Make the canary measurable before exposure.** State percentage, duration, metric, threshold, and who watches it; define the rollback trigger before shipping.
- **REL-04 — Make rollback concrete.** Name the action, the owner, and how state or data returns safely; "revert if it breaks" is not a plan.
- **REL-05 — Close the loop.** Stop the rollout on a threshold breach and record the decision, then hand the verified release state to operations or archive evidence as appropriate.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 07-release.
- 2026-12-17 linked the detailed local practices guide and stage checklist.
