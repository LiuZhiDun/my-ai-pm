# Release practices

Use with `map-release` when verified work ships. A release is a versioned, reversible promise that the verified artifact is what users receive. Keep the stage artifact fields in [docs/LIFECYCLE.md](../../LIFECYCLE.md).

## Rules

### REL-01 Choose the version from user-visible impact and keep it consistent

- **Do:** Apply semantic versioning to the released contract: incompatible changes increment the major version, backward-compatible capabilities the minor, compatible fixes the patch. For a repository whose public artifact is documentation or a workflow, define what "breaking" means for adopters. Change versions only as part of a release. Keep the version in release metadata, notes, tag and any authoritative version reference in agreement.
- **Check:** Read the changelog as an adopter: upgrading needs a major, a new capability needs a minor, a fix-only release needs a patch. Run the stage release gate and compare every declared version string on the release commit.
- **Example:** Adding an optional practice library and gate while keeping existing stage contracts is a backward-compatible feature: minor bump. Rewording release notes alone never justifies bumping the version a second time.

### REL-02 Write release notes for the person receiving the change

- **Do:** Summarize what changed, why it matters, who is affected, and any migration or action required. Call out breaking changes, deprecations and known limitations. Match the notes to the actual diff and version; avoid dumping raw commit logs or claiming behavior that was not verified.
- **Check:** Each notable changelog item maps to a change or commit and has no contradiction with test results. An adopter can decide whether to upgrade and what to do before/after. The release gate accepts the changelog format and version.
- **Example:** "Adds local practice guides and optional Python / TypeScript packs; bootstrap now copies `docs/practices/`; existing lifecycle stages and artifact formats are unchanged; run bootstrap again or copy the directory manually." This is useful; "various improvements" is not.

### REL-03 Define a bounded canary with guardrails and an abort rule

- **Do:** Choose a small initial exposure appropriate to the risk, a duration or sample size, success and guard metrics with thresholds, and who watches it. Predefine what result stops promotion or triggers rollback. For an offline docs/tooling release, the canary can be a representative temporary adopter smoke run plus a staged rollout; state honestly that no live traffic exists instead of inventing metrics.
- **Check:** The canary has explicit values, not "monitor closely": who/what is exposed, for how long, what is measured, and the threshold for continue versus abort. A failed canary has an owner and next action.
- **Example:** "Install into two disposable temp adopter repositories and run the practice gate; abort promotion if bootstrap fails, required files are missing, or existing adopter files are overwritten. Duration: the smoke run before tagging." Do not claim production traffic was canaried when there is no production service.

### REL-04 Make rollback concrete and data-safe

- **Do:** State the previous good version, exact rollback steps or command, who decides, the trigger and how to verify recovery. Check whether state, schema or published artifacts remain compatible when rolling code back. If a migration is involved, define backup/restore and FAIL-CLOSED steps; never assume rollback restores deleted data.
- **Check:** Re-read the plan on the actual release: the previous version is identifiable, steps are runnable in order and data compatibility is addressed. If rollback cannot be complete (for example a published immutable package), say so and give the safe forward-fix option instead.
- **Example:** "For v0.6.0 revert the feature commit(s) or reinstall the prior release; copied `docs/practices/` may be left in adopters because they are additive. No data migration is required. Verify gates pass and installed version references match." See [docs/LIFECYCLE.md](../../LIFECYCLE.md).

### REL-05 Gate the hand-off and verify the shipped artifact

- **Do:** Before tagging or publishing, ensure tests and independent review passed, `bash scripts/preflight.sh` (or the documented PowerShell mirror) is green and the tree is clean. Publish from the verified commit. After publishing, read back the actual version, notes or installed files from the destination rather than trusting that the command was sent.
- **Check:** Release artifacts agree with the tagged commit and stage gate passes. Verify one installed/copied artifact on the final tree, including cleanup of local-only artifacts that should not ship. Report any post-release problem immediately and follow the rollback plan.
- **Example:** A successful tag push is not proof the release page has notes; fetch or read back the release metadata and installed files. If preflight fails only because uncommitted change records exist, keep release artifacts out of the shipped tree or follow the project's documented exception rather than disabling gates silently. Existing release contract: [docs/LIFECYCLE.md](../../LIFECYCLE.md).

## Sources and ownership

Original synthesis for this MIT-licensed suite from general release-engineering practice; no external text is copied. Registered references for supply-chain and quality topics are in [docs/STANDARDS.md](../../STANDARDS.md) and [docs/ATTRIBUTION.md](../../ATTRIBUTION.md). Next: [operate.md](operate.md).
