# Plan practices

Use with `map-plan` once the design is agreed. Turn the approach into small, observable outcomes and checkpoints. Artifact format and gate expectations are in [docs/LIFECYCLE.md](../../LIFECYCLE.md).

## Rules

### PLAN-01 Slice stories around a delivered outcome

- **Do:** Prefer a thin end-to-end slice that produces something checkable over a layer whose value cannot be seen until every other layer is done. Give each story one accountable outcome and reference the ADR that constrains it. If work has unavoidable dependencies, state them in order.
- **Check:** You can describe what is newly true for the user or maintainer when the story closes, and which files or interfaces it owns. Two stories can proceed without both editing the same contract in contradictory ways.
- **Counter-example:** "Build the backend" hides several outcomes. "A valid local library passes the new structural gate" can be demonstrated and reviewed on its own.

### PLAN-02 Write acceptance that a test could decide

- **Do:** State concrete conditions with inputs or surfaces, the action and the observable expected result. Include at least the important failure or boundary criterion when the story touches validation or error behavior. Tie each acceptance to a named check, command, artifact or inspection.
- **Check:** For every acceptance clause ask "what would I run or inspect to say yes or no?". If two reasonable engineers might disagree, add the missing threshold or example.
- **Example:** "Running the gate on a fixture with two `BLD-01` headings fails with `E_PRACTICE_ID` naming the duplicate" is decidable. "Improve validation" is an intention, not acceptance.

### PLAN-03 Estimate honestly and split anything above two weeks

- **Do:** Estimate in days of actual effort and include implementation, tests, docs, review and release work. If a story exceeds 14 days, has unknown feasibility or hides a research spike, split it. Time-box investigation and state what decision the result unlocks.
- **Check:** Every story has `Estimate:` in days and none exceeds 14. Re-estimate when discovery changes the scope instead of silently overrunning. Estimates are forecasts, not promises or individual performance scores.
- **Example:** "Gate plus isolated regression fixtures: 1d" includes writing tests and documenting new error codes. "Rewrite the whole platform: 30d" must be split into independently verifiable outcomes first.

### PLAN-04 Order work by risk and attach milestones to evidence

- **Do:** Put the riskiest assumption or highest-impact unknown early behind a time-boxed checkpoint. Give each milestone a date, the stories it contains and the gate or demonstration that proves progress. Respect hard external dates separately from internal checkpoints.
- **Check:** For each milestone you can list the artifact or command that closes it, and its date is a real calendar date. After progress changes, update the plan and note why instead of pretending the original estimate was accurate.
- **Example:** M1 content library exists; M2 gate and regressions pass; M3 adoption, independent review, tests and release record are green. Each checkpoint cites command output, not a feeling. See the plan gate contract in [docs/LIFECYCLE.md](../../LIFECYCLE.md).

## Sources and ownership

Original synthesis for this MIT-licensed suite from general iterative-delivery and estimation practice; no external text is copied. Related registered references for requirements and quality can be found in [docs/STANDARDS.md](../../STANDARDS.md) and [docs/ATTRIBUTION.md](../../ATTRIBUTION.md). Start building with [build.md](build.md).
