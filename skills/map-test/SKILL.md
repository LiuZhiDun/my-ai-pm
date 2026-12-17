---
name: map-test
description: "Use when the work claims to be done: prove it with unit and end-to-end cases whose criteria come from discovery and planning, plus a machine-readable test report with no failures."
metadata:
  phase: "06"
  status: active
---

# map-test

Engineering standards baseline: see `docs/STANDARDS.md` — selected in `map-design` (`Standards baseline`) and applied in every later stage.

## Trigger

- A review verdict is approved.
- A bug fix needs a failing-then-passing regression case.

## Input

- Success criteria from `map-discover` and acceptance from `map-plan`.
- The reviewed commit.

## Steps

1. Map every success criterion to at least one case.
2. Write unit cases for logic and boundary conditions.
3. Write at least one end-to-end case for the user path.
4. Run the suite and attach the report as `map-test/junit.xml`.
5. For a regression, show the pre-fix failure and post-fix pass in the case text.

## Criteria

- `map-test/test.md` has cases with `- Level: unit` or `- Level: e2e`, each with `- Criteria:` (else `E_TC`).
- At least one unit and one e2e case (else `E_LEVEL`).
- `map-test/junit.xml` has `<testsuite>` with `failures="0"` and `errors="0"` and no `<failure>`/`<error>` elements (else `E_JUNIT`).

## Counter-examples

- Only happy-path cases.
- A regression claimed without a recorded failing run.
- Marking the report green without running it.

## Self-check

```bash
bash skills/map-test/gates/check-artifacts.sh changes/<id>
```

## Local practices

Read the detailed guide `docs/practices/universal/test.md` when a checklist item needs examples or nuance. Apply only what fits the request; the guide is optional. Read a technology pack selected in design only when the tested work touches that stack.

- **TEST-01 — Start from the acceptance criterion.** Map every discovery criterion and plan acceptance to at least one case; add a case only for a stated risk, not to inflate a count.
- **TEST-02 — Cover behavior at two levels.** Include a unit case for logic or a boundary and an end-to-end case for the main user path, including expected failure handling.
- **TEST-03 — Keep proof reproducible and isolated.** Run offline with a temporary home and injected clock where time matters; record the exact command and real output.
- **TEST-04 — Prove every regression.** Show the same case failing before the fix and passing after; do not claim either state without evidence.
- **TEST-05 — End with green evidence.** Attach a real machine-readable report with zero failures and errors, and note anything not covered rather than hiding it.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 06-test.
- 2026-12-17 linked the detailed local practices guide and stage checklist.
