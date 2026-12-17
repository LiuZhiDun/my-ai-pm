# TypeScript and JavaScript practice pack

- pack: typescript-javascript
- status: seed
- applies-when: The repository changes TypeScript or JavaScript source, configuration or tests and the design selects this pack.
- source: Original synthesis for this MIT-licensed suite from widely used JavaScript and TypeScript engineering practice; no external text is copied. General registered references are in docs/STANDARDS.md and docs/ATTRIBUTION.md.

This pack layers on [universal coding](../universal/coding.md) and the stage guides. It is a seed for both TypeScript projects and plain JavaScript projects. The project's supported runtime, package manager and configured tools win over examples here. It is optional and loaded only when selected in [design](../universal/design.md).

## Rules

### TS-01 Use the project's strict checks and formatter

- **Do:** Follow the configured TypeScript compiler options, ESLint or other lint rules and formatter (for example Prettier). Keep TypeScript `strict` checks where the project enables them. Avoid `any`, non-null `!` assertions and `@ts-ignore` as a way to silence a type error; if an escape is unavoidable, narrow its scope and explain it. For JavaScript, use the project's configured checked mode or JSDoc types where present.
- **Check:** The type check, lint and format verification commands pass using the local pinned tools. Every suppression has a local reason and ideally a follow-up. New code does not increase implicit `any` or lint warnings left unfixed.
- **Example:** If an external value is `unknown`, check its shape or parse it with a schema before using it. `value as User` and `value!` tell the compiler to trust you; they do not make the runtime value safe.

### TS-02 Remember that types are erased at runtime

- **Do:** Validate JSON, HTTP payloads, storage, environment variables, command output and user input with real runtime checks (for example a schema parser or hand-written type guard). Keep `null` and `undefined` distinct according to project settings and handle both where they can arrive. Prefer explicit optional properties or defaults over truthiness checks that treat `0` and `""` as missing.
- **Check:** A malformed or missing field produces a clear handled error instead of a later `undefined` crash. Boundary tests pass `null`, wrong types and missing keys. Truthiness is not used when a valid value can be `0`, `false` or `""`.
- **Counter-example:** `const cfg = JSON.parse(text) as Config` compiles but accepts any JSON. Parse into `unknown`, verify required fields and report which field is invalid.

### TS-03 Handle asynchronous work and errors deliberately

- **Do:** Await or return every promise; if work is intentionally detached, mark it and attach rejection handling. Use `try/catch/finally` for cleanup, and rethrow or translate to a documented error at the boundary. Support cancellation where callers can abandon work (for example an abort signal when the project uses one). Use strict equality `===`/`!==` unless a documented coercion is intended.
- **Check:** Lint rules for floating or misused promises are enabled and pass. Failure and cancellation paths release timers, listeners and file handles; loops that can run in parallel do not accidentally serialize or race.
- **Example:** `const data = await loadConfig(path)` with the surrounding error handled, not `loadConfig(path).then(...)` left unawaited inside `try/catch`. To clean up a subscription, release it in `finally` or the framework's documented teardown.

### TS-04 Keep modules small and state local

- **Do:** Prefer small modules with explicit imports/exports and avoid circular dependencies. Use `const` by default, mutate only locally owned state, and avoid module-level singletons for request or user data. Keep shared helpers in one imported module instead of copying them. For browser or server code respect the configured environment boundaries.
- **Check:** A module does not rely on import order or leak per-call state into other calls. Bundle/build checks report no new cycle or forbidden boundarywhere configured. Public helpers have a single clear input/output contract.
- **Example:** A formatter that accumulates results in a caller-owned array parameter is easier to test than writing to a module-global cache. A shared `formatDate` belongs in one utility import, not copy-pasted per component.

### TS-05 Test with the configured runner and deterministic async control

- **Do:** Use the project's test runner (for example Vitest, Jest or Node's built-in runner). Await all assertions on promises, restore mocks and fake timers after each test, and inject clocks or identifiers where nondeterministic. Use temporary directories or in-memory fixtures, never the real home directory; intercept network calls in unit tests. Use strict type checking for tests where configured.
- **Check:** Each test passes alone and in reverse order; timers are restored and no open handles remain. Assert rejected promises at the right boundary and avoid tests that only snapshot large incidental output.
- **Example:** `await expect(loadConfig(badPath)).rejects.toThrow(...)` is awaited. When fake timers are installed, advance them explicitly and restore real timers in `afterEach`.

### TS-06 Commit the lockfile and use reproducible local tooling

- **Do:** Use the package manager the project already configures (npm, pnpm, Yarn or another) and commit its lockfile; do not mix managers or silently upgrade dependencies in a feature change. Run tools through the project's declared scripts or local binaries, not a globally installed "latest". Declare runtime engines and supported module format where relevant. Do not commit build caches, generated bundles, source maps with secrets or environment files.
- **Check:** A clean install from the lockfile followed by the documented type/test/build commands succeeds. Package scripts are the ones recorded as evidence, and generated artifacts are ignored unless the repository intentionally versions them.
- **Example:** If the project locks dependencies with pnpm, add a dependency with that manager and commit the updated lockfile; do not also run `npm install` and produce a second lockfile. Use the build script's exact command when recording evidence.

## Sources and ownership

Original synthesis for this MIT-licensed suite; no external text is copied. This pack paraphrases widely established TypeScript and JavaScript practice without pinning a runtime or brand version; tool names are examples only. General registered references are in [docs/STANDARDS.md](../../STANDARDS.md) and [docs/ATTRIBUTION.md](../../ATTRIBUTION.md). The project's official configuration and docs take precedence. Back to [practice hub](../README.md).
