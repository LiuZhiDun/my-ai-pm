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

- **TEST-01 — Derive cases from agreed criteria and keep a trace.** Before choosing tools, list the discovery success criteria, design constraints and story acceptance that need evidence. Map each to one or more concrete cases or explain why it is verified another way. Include unit, integration and end-to-end levels where each adds distinct confidence.
- **TEST-02 — Test at the cheapest level that gives real confidence.** Use focused unit tests for pure rules and edge cases, integration tests for real boundaries such as file systems or CLI-to-script contracts, and end-to-end tests for critical journeys. Avoid duplicating the same assertion at every level. A fake should preserve the contract of what it replaces, especially for failures.
- **TEST-03 — Make each case isolated, deterministic and offline.** Create a fresh temporary directory or home per test, inject fixed clocks or randomness, use synthetic fixtures and clean up. Do not depend on a developer's real home, global installed state, test order, current network or wall-clock timing. If the system under test can reach the network, block or fake it in tests.
- **TEST-04 — Cover boundaries, error paths and the absent case.** Test empty, missing, minimum, maximum, malformed, duplicate, partially written, timeout and permission-denied inputs as relevant. Assert the specific error code or observable recovery, not merely "it failed". For each bug fix include a case that fails before and passes after; for validation include a valid control so a checker that rejects everything cannot pass.
- **TEST-05 — Report what actually ran and never hide a gap.** Run the exact suite command on the final tree after the last relevant edit. Record environment, date, pass/fail counts and known skips, and emit a real machine-readable JUnit XML file from actual results. Keep flaky retries visible rather than rerunning until green and reporting only the last attempt.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 06-test.
- 2026-12-17 linked the detailed local practices guide and stage checklist.
