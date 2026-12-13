---
name: 06-test
description: "Use when the work claims to be done: prove it with unit and end-to-end cases whose criteria come from discovery and planning, plus a machine-readable test report with no failures."
metadata:
  phase: "06"
  status: draft
---

# 06-test

## Trigger

- A review verdict is approved.
- A bug fix needs a failing-then-passing regression case.

## Input

- Success criteria from `01-discover` and acceptance from `03-plan`.
- The reviewed commit.

## Steps

1. Map every success criterion to at least one case.
2. Write unit cases for logic and boundary conditions.
3. Write at least one end-to-end case for the user path.
4. Run the suite and attach the report as `06-test/junit.xml`.
5. For a regression, show the pre-fix failure and post-fix pass in the case text.

## Criteria

- `06-test/test.md` has cases with `- Level: unit` or `- Level: e2e`, each with `- Criteria:` (else `E_TC`).
- At least one unit and one e2e case (else `E_LEVEL`).
- `06-test/junit.xml` has `<testsuite>` with `failures="0"` and `errors="0"` and no `<failure>`/`<error>` elements (else `E_JUNIT`).

## Counter-examples

- Only happy-path cases.
- A regression claimed without a recorded failing run.
- Marking the report green without running it.

## Self-check

```bash
bash skills/06-test/gates/check-artifacts.sh changes/<id>
```

## Changelog

- 2026-12-13 created.
