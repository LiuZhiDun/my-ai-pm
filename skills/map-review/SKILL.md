---
name: map-review
description: "Use when code is ready for review: pick the review path by risk, keep author and reviewer distinct, and record a verdict that later gates can read."
metadata:
  phase: "05"
  status: active
---

# map-review

Engineering standards baseline: see `docs/STANDARDS.md` — selected in `map-design` (`Standards baseline`) and applied in every later stage.

## Trigger

- The change builds and is ready for another pair of eyes.
- A bug fix is about to be merged and needs an independent check.

## Input

- `map-build/build.md` and the commit under review.
- Risk factors: production data, auth, payments, data migration.

## Steps

1. Choose the path: small diff full read, large diff file by file, risky change design review first.
2. Confirm the author is not the reviewer.
3. Assign the risk level; high risk needs two reviewers.
4. Check that the code changes respect the standards chosen in the design's `Standards baseline` and note any mismatch.
5. Record what was checked and what was assumed.
6. Write the verdict: `approved` advances to map-test; `changes-requested` stays in 05 and the gate keeps failing until the findings are fixed and re-reviewed.

## Criteria

- `map-review/review.md` has Author, Reviewer, Risk, Verdict fields (else `E_FIELD`).
- Author differs from every reviewer in the comma-separated list (else `E_SELF_APPROVE`).
- Risk is low, medium or high (else `E_RISK`).
- High risk has at least two reviewers (else `E_HIGH_RISK`).
- Verdict is `approved` or `changes-requested`; only `approved` passes the gate (else `E_VERDICT`).

## Counter-examples

- Self-approving "looks fine".
- Reviewer field lists the author.
- High-risk change reviewed alone.

## Self-check

```bash
bash skills/map-review/gates/check-artifacts.sh changes/<id>
```

## Local practices

Read `docs/practices/universal/coding.md` for the shared review lens and `docs/practices/universal/review.md` for the detailed checklist when needed. Check any stack pack chosen in design only where it applies; project conventions take precedence.

- **REV-01 — Keep author and reviewer independent.** The reviewer must not be the author of the change under review. In an agent workflow, use a separate reviewer context with its own reasoning; a copied author conclusion is not an independent review. A human or agent reviewer states which role it played.
- **REV-02 — Choose a review depth proportional to risk.** Consider how hard the change is to undo and what it can damage: data loss or migration, authentication and authorization, money, external exposure, safety, broad blast radius. A high-risk change needs a deeper review path, stronger evidence and a clear rollback; a low-risk documentation change may use a shorter path but never zero scrutiny.
- **REV-03 — Read the diff against the agreed behavior.** Open the changed files and surrounding call sites. Compare behavior with the discovery criteria, design and acceptance, not just with the author's description. Inspect boundary values, failure paths, backward compatibility, concurrency or ordering assumptions and whether tests would catch a plausible wrong implementation.
- **REV-04 — Look for security, privacy, licensing and operational regressions.** Check how untrusted input is parsed, whether commands or queries are parameterized, what permissions or secrets are touched, what is logged or persisted and whether personal data or new external material is handled. Confirm dependencies and copied assets are licensed and attributed. Consider what alerts or operators will see in failure.
- **REV-05 — Report findings precisely and record an evidence-based verdict.** Prioritize by impact: blocking defects first, then important risks, then optional suggestions labelled as such. For each finding give location, what goes wrong, a reproducible scenario and the smallest acceptable remedy. Record an explicit verdict using the allowed terms of the stage gate, plus residual risks or unverified areas.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 05-review.
- 2026-12-16 reminded reviewers to check the design standards baseline.
- 2026-12-17 added local review practices and coding baseline guidance.
