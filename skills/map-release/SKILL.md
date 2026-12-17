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

- **REL-01 — Choose the version from user-visible impact and keep it consistent.** Apply semantic versioning to the released contract: incompatible changes increment the major version, backward-compatible capabilities the minor, compatible fixes the patch. For a repository whose public artifact is documentation or a workflow, define what "breaking" means for adopters. Change versions only as part of a release. Keep the version in release metadata, notes, tag and any authoritative version reference in agreement.
- **REL-02 — Write release notes for the person receiving the change.** Summarize what changed, why it matters, who is affected, and any migration or action required. Call out breaking changes, deprecations and known limitations. Match the notes to the actual diff and version; avoid dumping raw commit logs or claiming behavior that was not verified.
- **REL-03 — Define a bounded canary with guardrails and an abort rule.** Choose a small initial exposure appropriate to the risk, a duration or sample size, success and guard metrics with thresholds, and who watches it. Predefine what result stops promotion or triggers rollback. For an offline docs/tooling release, the canary can be a representative temporary adopter smoke run plus a staged rollout; state honestly that no live traffic exists instead of inventing metrics.
- **REL-04 — Make rollback concrete and data-safe.** State the previous good version, exact rollback steps or command, who decides, the trigger and how to verify recovery. Check whether state, schema or published artifacts remain compatible when rolling code back. If a migration is involved, define backup/restore and FAIL-CLOSED steps; never assume rollback restores deleted data.
- **REL-05 — Gate the hand-off and verify the shipped artifact.** Before tagging or publishing, ensure tests and independent review passed, `bash scripts/preflight.sh` (or the documented PowerShell mirror) is green and the tree is clean. Publish from the verified commit. After publishing, read back the actual version, notes or installed files from the destination rather than trusting that the command was sent.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 07-release.
- 2026-12-17 linked the detailed local practices guide and stage checklist.
