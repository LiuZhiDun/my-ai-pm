# Review practices

Use with `map-review` when work is ready for a second look. Review is evidence-based risk reduction, not a rubber stamp or personal preference contest. Apply [coding.md](coding.md) and the artifact contract in [docs/LIFECYCLE.md](../../LIFECYCLE.md).

## Rules

### REV-01 Keep author and reviewer independent

- **Do:** The reviewer must not be the author of the change under review. In an agent workflow, use a separate reviewer context with its own reasoning; a copied author conclusion is not an independent review. A human or agent reviewer states which role it played.
- **Check:** The review record names author and reviewer differently and the verdict is supported by inspected files and command output, not by the author's summary alone. If no independent reviewer is available, say the review is pending rather than recording approval.
- **Counter-example:** The implementing agent writes "reviewed: looks good" in the same pass and records itself as approver. That is self-approval, even if its self-check passed.

### REV-02 Choose a review depth proportional to risk

- **Do:** Consider how hard the change is to undo and what it can damage: data loss or migration, authentication and authorization, money, external exposure, safety, broad blast radius. A high-risk change needs a deeper review path, stronger evidence and a clear rollback; a low-risk documentation change may use a shorter path but never zero scrutiny.
- **Check:** The recorded risk level has a concrete reason tied to impact and reversibility. If the author underestimated risk, the reviewer raises it before approving; uncertainty is a reason to look closer.
- **Example:** Rewording an internal guide is low risk; changing how tokens are validated or how stored user data migrates is high risk and needs security-focused evidence plus a rollback check.

### REV-03 Read the diff against the agreed behavior

- **Do:** Open the changed files and surrounding call sites. Compare behavior with the discovery criteria, design and acceptance, not just with the author's description. Inspect boundary values, failure paths, backward compatibility, concurrency or ordering assumptions and whether tests would catch a plausible wrong implementation.
- **Check:** Trace at least one normal path and one failure or boundary path through the actual code. Confirm new tests fail for the right reason before the fix and that they are not tautological, permanently skipped or asserting incidental formatting.
- **Example:** A test that only greps for the word "error" in source does not show the bad input is rejected. Prefer a behavioral case with an invalid fixture that checks exit status and diagnostic.

### REV-04 Look for security, privacy, licensing and operational regressions

- **Do:** Check how untrusted input is parsed, whether commands or queries are parameterized, what permissions or secrets are touched, what is logged or persisted and whether personal data or new external material is handled. Confirm dependencies and copied assets are licensed and attributed. Consider what alerts or operators will see in failure.
- **Check:** Scan the diff and any newly embedded regex, shell evaluation or HTML rendering for injection. Verify no credential, personal data or unsupported licence slipped into code, examples or tests. Confirm new network behavior is deliberate and documented.
- **Example:** Rendering a PR title into HTML without escaping is a finding even if tests pass; so is a new documentation link to an unregistered external source. Cite the file, line and affected control.

### REV-05 Report findings precisely and record an evidence-based verdict

- **Do:** Prioritize by impact: blocking defects first, then important risks, then optional suggestions labelled as such. For each finding give location, what goes wrong, a reproducible scenario and the smallest acceptable remedy. Record an explicit verdict using the allowed terms of the stage gate, plus residual risks or unverified areas.
- **Check:** `bash skills/map-review/gates/check-artifacts.sh changes/<id>` accepts the artifact only after a real review; the verdict matches the findings (do not approve with unresolved blocking issues). Coverage limits and disagreements are visible to the next stage.
- **Example:** "Blocking: `gates/check-practices.sh:57` treats a missing argument as an empty root and scans the caller's directory; require a directory and exit 2, then add a regression." Compare with a vague "maybe improve argument handling".

## Sources and ownership

Original synthesis for this MIT-licensed suite from general code-review and risk-management practice; no external text is copied. Related registered references for design and security can be found in [docs/STANDARDS.md](../../STANDARDS.md) and [docs/ATTRIBUTION.md](../../ATTRIBUTION.md). Next: [test.md](test.md).
