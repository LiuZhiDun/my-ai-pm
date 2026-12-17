# Universal coding practices

Use these habits in any language or repository. Project-specific tools and style guides take precedence where they are stricter. Related code checks also appear in [build.md](build.md), [review.md](review.md) and [test.md](test.md).

## Rules

### CODE-01 Name the intent and keep one job per unit

- **Do:** Choose names that say what a value means or what an operation guarantees. Give each function or module one reason to change. Search for an existing helper before adding a similar one.
- **Check:** A reviewer can state the unit's responsibility from its name and signature without reverse-engineering the body. If describing it needs "and" several times, split it or rename it.
- **Example:** `def normalize_email(raw: str) -> str:` states the transformation; `def process(data):` hides it. Rename when the behavior changes so the name does not lie.

### CODE-02 Make inputs, outputs and dependencies explicit

- **Do:** Validate untrusted input at the boundary, then pass values and collaborators as parameters. Keep core logic free of hidden reliance on global state, ambient time, current directory, environment variables or network.
- **Check:** You can point to where each input enters and where each result or error leaves. A test can supply a fixed clock, temporary directory and fake collaborator without patching module internals.
- **Example:** `total = price_with_tax(line_items, tax_rate)` is deterministic. A `total()` that reads `os.environ`, the system clock and a database hides three dependencies.

### CODE-03 Make failure explicit and actionable

- **Do:** Detect errors close to where they can be detected. Return or raise a documented failure category with a stable code when callers branch on it; include what happened, why and how to fix or recover. Never silently swallow an exception. Release acquired resources on every path.
- **Check:** Exercise at least one failure path. The caller can distinguish expected failures from defects, the message contains actionable context and no lock, handle or partial write is leaked.
- **Counter-example:** `except Exception: pass` turns a permission problem into missing data later. A bare `assert` for user input can disappear under optimization; validate and fail deliberately.

### CODE-04 Change the smallest safe surface and share logic once

- **Do:** Keep one logical change per commit. Extract duplicated logic into one well-named helper and update every call site together. Remove an abstraction that adds indirection without hiding real variability.
- **Check:** Read the diff for unrelated formatting, drive-by refactors and copy-pasted branches. Each changed line is needed by the stated intent or its test.
- **Example:** Before a third caller copies quote handling, move the existing logic into one helper and have all three call it. Do not leave the old copies "for now".

### CODE-05 Let the repository's tools decide style

- **Do:** Use the configured formatter, linter, type checker and dependency manager. Treat warnings as defects unless the project documents an accepted exception. Do not reformat untouched files or hand-edit generated/locked artifacts.
- **Check:** Run the exact lint/type/build commands recorded by the project on the final tree. The diff stays focused even when a formatter runs.
- **Example:** If the project pins a formatter version in its dev tooling and lockfile, run that local version rather than a globally installed "latest" that may produce a different diff.

### CODE-06 Leave the change understandable and revisitable

- **Do:** Comment on why a non-obvious constraint exists, not on what the next line does. Update usage docs, examples and migration notes with behavioral or interface changes. Keep secrets, personal data and machine-specific paths out of source, fixtures, logs and commit history.
- **Check:** A newcomer can locate the changed contract and its verification. Inspect the staged diff for credentials, absolute personal paths, debug output and stale documentation.
- **Example:** A comment "retry only idempotent requests: a duplicated write would double-charge" explains a decision. A comment restating `i += 1` adds noise.

## Sources and ownership

Original synthesis for this MIT-licensed suite, written from general engineering practice; no external text is copied. General references for seven domains are curated separately in [docs/STANDARDS.md](../../STANDARDS.md), with source licensing in [docs/ATTRIBUTION.md](../../ATTRIBUTION.md). Apply with [pack selection](../README.md#two-layers) when a supported stack is chosen.
