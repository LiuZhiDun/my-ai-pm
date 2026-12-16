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

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 05-review.
- 2026-12-16 reminded reviewers to check the design standards baseline.
