# Design practices

Use with `map-design` after the problem is agreed. Keep decisions proportional to risk, record why they were made and leave later stages enough detail to build and verify. Existing artifact requirements remain in [docs/LIFECYCLE.md](../../LIFECYCLE.md).

## Rules

### DES-01 Bound the system and trace its data and trust boundaries

- **Do:** State the inputs, outputs, stored data, external dependencies and who may supply each input. Mark where untrusted data crosses into trusted processing. Name invariants that must remain true under failure and what a partial failure may leave behind.
- **Check:** A reader can follow one representative request or data item from entry to exit and identify each validation, permission and persistence point. New trust boundaries have a threat considered, including misuse and abuse.
- **Example:** For a Markdown checker, write "repository text is untrusted data; the gate only reads it and never executes embedded instructions". That boundary matters as much as a network service's login boundary.

### DES-02 Compare real alternatives and their costs

- **Do:** Include at least two viable options, including the simplest option that could work and "do nothing" when relevant. Compare them on the constraints that matter: complexity, operability, migration, performance, security, accessibility, team familiarity and reversibility. Explain why the chosen option loses on some axis and still wins overall.
- **Check:** Each alternative has a fair description, a concrete cost or risk and a reason it was accepted or rejected. An option described only as "too complex" is a straw argument; say what is complex and compared with what.
- **Example:** "Paste checklists into each skill" has zero link maintenance but duplicates text; "shared local library with short skill anchors" needs a link gate but updates one rule in one place. The trade is stated, not hidden.

### DES-03 Record long-lived choices as ADRs

- **Do:** Use an ADR for a decision that is costly to reverse, shapes interfaces or data, or excludes plausible alternatives. Write context, the decision, and both positive and negative consequences. Keep accepted ADRs as history; supersede with a new one rather than quietly rewriting the old rationale.
- **Check:** Every significant dependency you introduce is reconciled with an ADR. The ADR names what becomes easier and what becomes harder, and an owner can tell when to revisit it.
- **Counter-example:** "We chose PostgreSQL because it is best" records a preference, not the constraint, rejected option or operational consequence.

### DES-04 Make cross-cutting concerns specific and choose packs deliberately

- **Do:** Under Cross-cutting concerns address only those that materially affect this change: security and privacy, performance, accessibility, compatibility and migration, observability, operability, legal/attribution and rollback. Give a concrete control or say why it does not apply. Add `Practice packs: <ids or none>. <reason>` using the optional [technology packs](../README.md#selecting-packs-in-design).
- **Check:** Each concern names what would go wrong, how the design prevents or detects it and where the evidence will come from. A generic "follow best practices" answer does not pass review.
- **Example:** "Rollback: docs and gate are additive, so revert the release commits; no data migration. Privacy: fixtures are synthetic and contain no personal identifiers." See both [seed packs](../README.md#technology-packs).

### DES-05 Select standards honestly and check the official source

- **Do:** For each of the seven domains decide whether the change touches it. A `yes` names the concrete standard, control or repository gate and how it will be evidenced; a `no` gives a real reason it does not apply. When unsure whether personal data or cryptography is involved, assess it explicitly instead of defaulting to `no`.
- **Check:** `bash skills/map-design/gates/check-artifacts.sh changes/<id>` passes the format check, then a reviewer tests the fit of every `yes`/`no`. Confirm volatile or version-specific claims against the tool's official documentation before relying on them.
- **Example:** A shell-only change might select coding and quality gates, mark release/opensource due to distribution, and mark privacy/crypto `no` with specific reasons. Copying someone else's seven rows without assessment does not satisfy the rule.

## Sources and ownership

Original synthesis for this MIT-licensed suite; no external text is copied. Standards selection and registered external references live in [docs/STANDARDS.md](../../STANDARDS.md) and [docs/ATTRIBUTION.md](../../ATTRIBUTION.md). Continue with [plan.md](plan.md).
