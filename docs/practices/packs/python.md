# Python practice pack

- pack: python
- status: seed
- applies-when: The repository changes Python source, tests or configuration and the design selects this pack.
- source: Original synthesis for this MIT-licensed suite from widely used Python conventions; no external text is copied. Registered general references such as PEP 8 are listed in docs/STANDARDS.md and docs/ATTRIBUTION.md.

This pack layers on [universal coding](../universal/coding.md) and the stage guides. It is a seed, not a claim about your installed Python version. Use the project's supported interpreter and configured tools; stricter project rules win. It is optional and loaded only when selected in [design](../universal/design.md).

## Rules

### PY-01 Follow project formatting and linting without mixed diffs

- **Do:** Use the formatter and linter configured in the project (for example Ruff, Black or Flake8 when that is what the repository declares). Follow import ordering and naming from the project and PEP 8 where no local rule exists. Fix lint findings in the touched code; do not sweep unrelated files.
- **Check:** Run the exact configured commands on the final tree. `git diff --check` is clean, there is no trailing whitespace or mixed indentation, and the diff does not contain a wholesale reformat unless that is the change itself.
- **Example:** If `pyproject.toml` pins Ruff rules, run the repository's configured Ruff command. Do not replace it with a global formatter version that conflicts with the lockfile.

### PY-02 Annotate public boundaries and respect static types

- **Do:** Add type hints to public functions, methods and non-obvious containers; let the project's configured type checker (for example mypy or Pyright) enforce what it enforces. Model unknown external data at runtime; a type annotation does not validate JSON. Avoid `Any` and `# type: ignore` unless isolated with a reason.
- **Check:** The configured type check passes, and public signatures describe accepted and returned shapes. Narrow untrusted values with real checks before attribute access or indexing.
- **Counter-example:** `payload = json.loads(raw)  # type: dict[str, User]` is only a comment, not validation. Parse and check required fields, returning a stable error for malformed input.

### PY-03 Handle resources, exceptions and defaults predictably

- **Do:** Use `with` for files, locks and other closable resources. Catch the narrow exception you can handle; do not use bare `except:` or silently pass. Raise specific errors with context and chain causes with `raise ... from err` when translating. Never use a mutable list or dict as a default argument.
- **Check:** Every opened resource closes on success and failure; unexpected exceptions propagate rather than becoming misleading fallback values. A mutable default is created inside the function or avoided; review `is None` checks where `None` is a valid input.
- **Example:** `def add_item(item: Item, items: list[Item] | None = None) -> list[Item]:` then `items = [] if items is None else items` avoids shared state between calls. `except OSError as err: raise ConfigError(path) from err` preserves the cause.

### PY-04 Test behavior with isolated fixtures and the project's runner

- **Do:** Use the configured runner (for example pytest or unittest). Inject temporary paths, clocks and collaborators instead of reading the real home directory, network or current date. Parametrize boundary cases where the runner supports it; assert error types or stable codes rather than messages alone. Keep production/test dependencies declared in project files.
- **Check:** Tests pass from a fresh environment with no network where the project promises offline tests. Add a regression that fails before a bug fix. Tests do not depend on execution order or leave files in the repository.
- **Example:** In pytest, prefer `tmp_path` and an injected clock over writing under the user's home. `with pytest.raises(ValueError): parse("")` checks the category, while a separate assertion can verify the actionable text or error code.

### PY-05 Keep time, numbers and text explicit

- **Do:** Use timezone-aware UTC instants for stored timestamps and convert at display boundaries. Avoid comparing naive and aware datetimes. Use `Decimal` or integer minor units for money when exact arithmetic matters, not binary floats. Specify file encodings such as UTF-8 when crossing platform boundaries instead of relying on locale defaults.
- **Check:** Tests cover a daylight-saving or non-UTC boundary when time is handled, and rounding rules are stated for money. Text opened or written by your code names its encoding; binary data uses bytes.
- **Example:** `datetime.now(timezone.utc)` rather than `datetime.now()`. For an amount, store integer cents or `Decimal("19.99")`; `0.1 + 0.2 == 0.3` in binary float is not a safe money rule.

### PY-06 Keep environments and packaging reproducible

- **Do:** Declare dependencies in the project's configured manifest (for example `pyproject.toml` or `requirements.txt`) and lock them with its chosen tool. Use an isolated virtual environment or project manager, not global system installs. Do not commit virtual environments, caches or secrets. Add a runtime dependency only with purpose and licence awareness.
- **Check:** A fresh checkout can install and run using the documented commands from the lock or pinned set; imports succeed without undeclared global packages. `python --version` meets the project's declared support, and generated caches are ignored.
- **Example:** Declare a test-only package in the project's development/test dependency group, update the lockfile with the project's manager, and record the exact test command. Installing it ad hoc into a shared interpreter is not reproducible.

## Sources and ownership

Original synthesis for this MIT-licensed suite; no external text is copied. This pack paraphrases widely established Python practice without pinning a tool or version. General reference headings and registered public links are in [docs/STANDARDS.md](../../STANDARDS.md) and [docs/ATTRIBUTION.md](../../ATTRIBUTION.md); PEP 8 is one registered starting point. The project's own configuration and official tool documentation take precedence. Back to [practice hub](../README.md).
