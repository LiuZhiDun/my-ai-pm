# Local engineering practices

This directory is the suite's offline, original practice baseline. [docs/STANDARDS.md](../STANDARDS.md) points to external standards; this library turns the recurring question "what does good look like at this step?" into short, checkable local guidance. It is not a substitute for project conventions, domain regulation or professional judgement.

## Two layers

| Layer | Location | Loading |
|---|---|---|
| Universal baseline | [universal/coding.md](universal/coding.md) and one guide per lifecycle stage under `universal/` | Always available; read only what the current stage needs |
| Optional technology packs | [packs/python.md](packs/python.md), [packs/typescript-javascript.md](packs/typescript-javascript.md), template at [packs/_template.md](packs/_template.md) | Only when the project uses that stack and the design selected the pack |

The universal layer stays stack-neutral. A pack adds concrete idioms and tool habits for one technology; it never makes a language mandatory for other repositories and never changes the nine-stage lifecycle or the seven-domain standards selection.

## How to load the guidance

1. Open the stage skill reported by `bin/lifecycle.sh`. Its **Local practices** checklist is the short version to apply immediately.
2. Open that stage's detailed guide when a checklist item is unclear, when you need an example/counter-example, or when you are reviewing someone else's work.
3. Open the selected technology pack as well when the change touches its stack. Do not load unrelated packs "just in case".
4. For the routing-only `map-lifecycle` skill or for cross-cutting code advice, use [universal/coding.md](universal/coding.md).

Every rule has a stable ID shaped like `CODE-01` or `PY-03`. In build notes, reviews, tests and retrospectives, cite the ID plus a concrete file, line or command as evidence. An ID by itself is not proof that a check was performed.

## Authority and conflicts

Follow this order, most specific first:

1. Law, security requirements and explicit user or maintainer constraints.
2. The adopting repository's written conventions and tool configuration (formatter, linter, type checker, test runner, framework idioms).
3. The selected pack for the stack in use.
4. This universal baseline.

When a project convention intentionally differs from a pack or baseline, follow the stricter applicable rule or record the deliberate exception and its reason next to the change. Never silently disable a check to make a gate pass.

## Selecting packs in design

In `map-design/design.md`, under the existing `## Cross-cutting concerns` section, add a line such as:

```markdown
- Practice packs: python, typescript-javascript. The service has Python workers and a TypeScript browser client.
- Practice packs: none. The change is limited to shell tooling and Markdown.
```

Use the pack's `pack` value, or `none`, and a one-line reason. Selection is deliberate, not a new required design section. If the design is revised and a pack is added or removed, update that line. Later stages load only selected packs relevant to their work. The suite repository itself selects none for its Bash/Markdown maintenance.

## Stage guides

| Stage / use | Detailed guide | Short rule prefix |
|---|---|---|
| Shared code quality | [universal/coding.md](universal/coding.md) | CODE |
| map-discover | [universal/discover.md](universal/discover.md) | DISC |
| map-design | [universal/design.md](universal/design.md) | DES |
| map-plan | [universal/plan.md](universal/plan.md) | PLAN |
| map-build | [universal/build.md](universal/build.md) | BLD |
| map-review | [universal/review.md](universal/review.md) | REV |
| map-test | [universal/test.md](universal/test.md) | TEST |
| map-release | [universal/release.md](universal/release.md) | REL |
| map-operate | [universal/operate.md](universal/operate.md) | OPR |
| map-retro | [universal/retro.md](universal/retro.md) | RTR |

## Technology packs

| Pack | File | Applies when |
|---|---|---|
| Python | [packs/python.md](packs/python.md) | Python source or configuration is changed and the design selected `python` |
| TypeScript / JavaScript | [packs/typescript-javascript.md](packs/typescript-javascript.md) | TypeScript or JavaScript source, configuration or tests are changed and the design selected `typescript-javascript` |

To propose another stack, copy [packs/_template.md](packs/_template.md) and follow the authoring notes there and in [CONTRIBUTING.md](../../CONTRIBUTING.md). Packs are starting points with no pinned tool versions; the adopting project's supported versions and commands win.

## Sources, ownership and maintenance

All rules here are an original synthesis written for this MIT-licensed repository; no external book, article or standard text is reproduced. Concepts such as clear naming, evidence-based acceptance, small commits, reproducible builds and blameless learning are general engineering practice. Where a rule echoes a named public standard, its entry and registered link live in [docs/STANDARDS.md](../STANDARDS.md) and [docs/ATTRIBUTION.md](../ATTRIBUTION.md); this library adds no external links of its own.

`bash gates/check-practices.sh` checks the structural contract: required guides and links, rule IDs and shape, leading pack metadata, and stage-skill checklists. A skill checklist has four to six bullets; each copies the ID and exact title of a rule from its linked guide so the short action cannot drift from the detailed rule. The link check covers inline targets and reference-style definitions. `bash gates/all.sh` includes it. The gate cannot judge whether advice is wise, current or appropriate for a project; reviewers and maintainers own that judgement. Update a guide and the related skill summary together when practice evolves.
