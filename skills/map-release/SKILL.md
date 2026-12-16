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

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 07-release.
