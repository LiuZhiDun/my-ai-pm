# Test practices

Use with `map-test` to show that the result meets its acceptance and that regressions are covered. Tests are evidence, not decoration. If a practice example mentions a different project's concern, apply the principle, not the unrelated tool. Stage fields and report rules are in [docs/LIFECYCLE.md](../../LIFECYCLE.md).

## Rules

### TEST-01 Derive cases from agreed criteria and keep a trace

- **Do:** Before choosing tools, list the discovery success criteria, design constraints and story acceptance that need evidence. Map each to one or more concrete cases or explain why it is verified another way. Include unit, integration and end-to-end levels where each adds distinct confidence.
- **Check:** Every case names the criterion it proves; every required criterion has evidence or a recorded gap. The test report distinguishes what was actually executed from what was only planned or manually inspected.
- **Example:** "Missing guidance fails the gate with `E_PRACTICE_FILE`" maps to a mutation case that deletes one required guide and asserts both exit status and code. A generic "tests pass" does not trace to that criterion.

### TEST-02 Test at the cheapest level that gives real confidence

- **Do:** Use focused unit tests for pure rules and edge cases, integration tests for real boundaries such as file systems or CLI-to-script contracts, and end-to-end tests for critical journeys. Avoid duplicating the same assertion at every level. A fake should preserve the contract of what it replaces, especially for failures.
- **Check:** A failing unit test points to a small cause; at least one higher-level test uses the real wiring users depend on. If every test mocks the same layer, the riskiest integration remains unproven.
- **Example:** Rule parsing is tested against small synthetic text; the practice gate is also run on a real temporary library root; bootstrap is exercised by actually running it against a temp target. Mocking only the file reader would miss path and quoting bugs.

### TEST-03 Make each case isolated, deterministic and offline

- **Do:** Create a fresh temporary directory or home per test, inject fixed clocks or randomness, use synthetic fixtures and clean up. Do not depend on a developer's real home, global installed state, test order, current network or wall-clock timing. If the system under test can reach the network, block or fake it in tests.
- **Check:** Run cases in a different order or directory and expect the same result. Failures show the input, expected and actual output, and a seed or fixture that reproduces them. No case mutates the repository working tree.
- **Example:** A gate regression copies a known-good fixture into `mktemp -d`, mutates only that copy and removes it via a trap. A verifier that edits `docs/practices/` in place is neither isolated nor safe to run in parallel.

### TEST-04 Cover boundaries, error paths and the absent case

- **Do:** Test empty, missing, minimum, maximum, malformed, duplicate, partially written, timeout and permission-denied inputs as relevant. Assert the specific error code or observable recovery, not merely "it failed". For each bug fix include a case that fails before and passes after; for validation include a valid control so a checker that rejects everything cannot pass.
- **Check:** At least one positive case prevents always-fail code, and each negative case fails for the intended reason. Assert no partial output or state leaks on failure. Remove a guard mentally: at least one case should notice.
- **Example:** For missing guidance, assert `E_PRACTICE_FILE` and the missing path with a valid-fixture control. For duplicate IDs, assert `E_PRACTICE_ID` and that both offending occurrences are identifiable. A malformed rule needs `E_PRACTICE_RULE`, not an incidental crash.

### TEST-05 Report what actually ran and never hide a gap

- **Do:** Run the exact suite command on the final tree after the last relevant edit. Record environment, date, pass/fail counts and known skips, and emit a real machine-readable JUnit XML file from actual results. Keep flaky retries visible rather than rerunning until green and reporting only the last attempt.
- **Check:** `bash skills/map-test/gates/check-artifacts.sh changes/<id>` passes and its XML has zero failures or errors. A failing, skipped or unrun case is reported honestly with impact; green tests are evidence of checked behavior, not proof that no defect exists.
- **Example:** Report "12 cases, 12 passed, 0 failed, 0 skipped; `bash gates/check-gate-regressions.sh` exit 0" with the matching XML. If a Windows path was not exercised, list it as residual risk instead of implying cross-platform verification.

## Sources and ownership

Original synthesis for this MIT-licensed suite from general software-testing practice; no external text is copied. Related registered references for quality and test levels are in [docs/STANDARDS.md](../../STANDARDS.md) and [docs/ATTRIBUTION.md](../../ATTRIBUTION.md). Next: [release.md](release.md).
