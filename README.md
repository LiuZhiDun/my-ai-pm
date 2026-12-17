# my-ai-pm

[![gates](https://github.com/LiuZhiDun/my-ai-pm/actions/workflows/ci.yml/badge.svg)](https://github.com/LiuZhiDun/my-ai-pm/actions/workflows/ci.yml)

Turn the software lifecycle into **executable** skills and gates: an agent follows the skills, and `bash gates/all.sh` decides whether the work is actually done.

Goal: anyone can clone this repo, follow the README, and carry a need from idea to a released, verified state.

Skills follow the Agent Skills specification: https://agentskills.io/specification

## Three layers

| Layer | Location | Purpose |
|---|---|---|
| Capability | `skills/map-*/SKILL.md` | how to do this stage |
| State | `changes/<id>/state.json` | where you are |
| Verification | `gates/`, `skills/map-*/gates/` | whether it is done (`exit 0/1`) |

## Quick start

```bash
git clone <this repo>
cd my-ai-pm
bash gates/all.sh             # repository self-check, must be green
bash scripts/preflight.sh     # gates + clean tree + optional sync; Windows: powershell scripts/preflight.ps1 (or pwsh)
bash bin/lifecycle.sh status  # current stage; prints the start command when idle
```

## Use it in another repository

```bash
bash scripts/bootstrap-suite.sh --target ../my-project
```

The script copies `bin/lifecycle.sh`, `skills/`, `docs/practices/`, `docs/LIFECYCLE.md`, `docs/STANDARDS.md` and the suite's MIT license text (`docs/LIFECYCLE-SUITE-LICENSE.txt`), appends `changes/` to `.gitignore`, and adds a lifecycle section to `AGENTS.md` that points at the practice guides and license file. The adopter's own `LICENSE` is never touched. Existing files are left untouched unless `--force` is given, except that re-running adds the practice-guide bullet to an older lifecycle section in `AGENTS.md`. In the target repository, start with `bash bin/lifecycle.sh status`.

## Preflight

`scripts/preflight.sh` (Bash: Linux, macOS, WSL, Git Bash) and `scripts/preflight.ps1` (PowerShell 5.1+) are mirrors of each other. Both run the gates, require a clean working tree, and optionally compare the deployment copy:

```bash
PREFLIGHT_SYNC_TARGET=/path/to/deployed/checkout bash scripts/preflight.sh
```

When `PREFLIGHT_SYNC_TARGET` points at a git checkout, the script fails if its `HEAD` differs from this repository's `HEAD`; otherwise the sync check is skipped. A red preflight means the work is not done.

## Installing into an agent host (DSH example)

```bash
bash scripts/install-dsh-skills.sh                              # auto-detect the DSH user skills root
bash scripts/install-dsh-skills.sh --target /path/to/skills     # explicit target
```

Copies each skill into `<dshHome>/skills/<name>/SKILL.md`, appends this repository as the suite location, and adds the MIT notice pointing at `LICENSE.lifecycle-suite` copied beside the installed skills, so DSH lists the skills in every session. Re-running is safe.

This section is host plumbing only: the conventions and gates above do not depend on DeepSeek Harness or any other specific host, and apply to any repository that adopts the suite.

## Layout

```text
.
├── AGENTS.md            # hard rules for agents (read first)
├── CONTRIBUTING.md      # how to add or change a stage skill
├── .github/             # CI, release workflow and pull request template
├── bin/lifecycle.sh     # status / next / start / check / advance
├── scripts/             # install and release helpers
├── docs/
│   ├── LIFECYCLE.md     # nine-stage contract: inputs, artifacts, gates
│   ├── GITHUB.md        # public repository, Actions, branch protection and PR setup
│   ├── practices/       # universal stage guides and optional stack packs
│   ├── STANDARDS.md     # curated seven-domain engineering standards baseline
│   └── ATTRIBUTION.md   # external sources and licenses
├── examples/demo-001/   # synthetic run that passes all nine stage gates
├── gates/               # repository-level checks
└── skills/
    ├── SUITE.md         # routing index and loading rules
    ├── _shared/         # gate helpers
    ├── _template/       # template for a new skill
    └── 00..09           # stage skills
```

## Skills

<!-- skills:start -->
| Directory | Status | Purpose |
|---|---|---|
| [map-lifecycle](skills/map-lifecycle/) | draft | route: read state, report the stage, print one next command |
| [map-discover](skills/map-discover/) | active | turn a one-line idea into a testable problem statement |
| [map-design](skills/map-design/) | active | approach, alternatives, cross-cutting concerns, standards baseline and ADRs |
| [map-plan](skills/map-plan/) | active | split work into stories, milestones and estimates |
| [map-build](skills/map-build/) | active | commits, reproducible builds and dependency locks |
| [map-review](skills/map-review/) | active | review path, independence and risk levels |
| [map-test](skills/map-test/) | active | test levels, criteria, entry and exit rules |
| [map-release](skills/map-release/) | active | versioning, changelog, canary and rollback |
| [map-operate](skills/map-operate/) | active | SLOs, error-budget policy, alerts and incidents |
| [map-retro](skills/map-retro/) | active | retrospectives, action items and next-cycle input |
<!-- skills:end -->

## The nine stages

Every stage's inputs, artifacts and gate conditions live in [docs/LIFECYCLE.md](docs/LIFECYCLE.md). The nine stage skills (`map-discover` through `map-retro`) are `active`: each has complete structure, a runnable artifact gate, and has been exercised end-to-end on several real changes. `map-lifecycle` is the routing entry point and remains `draft` because it has no artifact gate.

## Engineering standards baseline

[docs/STANDARDS.md](docs/STANDARDS.md) curates public standards and vendor guidance into seven domains: `coding`, `security`, `quality`, `privacy`, `opensource`, `design` and `crypto`. Every `map-design` artifact records a `Standards baseline` with one `domain | yes|no | standard | reason` row per domain, so a design states which standards apply and why the others do not. The design gate checks the format and completeness (`E_STANDARD`); selection quality is reviewed by a human or agent reviewer. The baseline is a starting point, not legal or certification advice.

## Local engineering practices

[docs/practices/README.md](docs/practices/README.md) is the entry point for an original, MIT-licensed practice library. Each stage skill carries a short checklist tied to its universal guide; the coding guide applies across stages. Optional Python and TypeScript/JavaScript packs are selected in design and loaded only when the work touches that stack. Project-specific rules, target versions, tools and commands win when they are stricter. Every rule has a stable ID, a concrete Do, a Check and an example or counter-example so a reviewer can point to evidence. The library is a baseline for this suite, not a claim of coverage for every stack; add a project or hosted pack when its metadata is known. `gates/check-practices.sh` keeps the guides, pointers, IDs and relative links intact, and `gates/check-distribution.sh` checks that bootstrap copies the library and upgrades older adopter guidance safely.

## Design principles

1. A skill is an executable spec: trigger, input, steps, criteria, counter-examples and self-check are all required.
2. Run before you trust: a skill becomes `active` only after two real runs; otherwise it stays `draft`.
3. Gates over words: if it can be `exit 0/1`, do not write "please ensure".
4. Record failures: `skills/_incidents/` holds symptom, root cause, fix and regression.
5. Keep the repo small: skills, templates, scripts and a small demo only.
6. Never fabricate: unverified things are marked `unverified`.
7. Restrained copy: no marketing language, no emoji.

## Continuous integration

`.github/workflows/ci.yml` runs `bash gates/all.sh` on every push and pull request. A red run blocks release.

`.github/workflows/release.yml` runs on `v*` tags, runs `bash scripts/preflight.sh`, and creates or updates the GitHub Release from `docs/releases/<tag>.md` through `scripts/publish-release.sh`. See [docs/GITHUB.md](docs/GITHUB.md) for public repository, Actions token, branch protection and pull-request setup.

## Security

Report vulnerabilities per [SECURITY.md](SECURITY.md). Do not open a public issue for a sensitive report.

## License

MIT, see [LICENSE](LICENSE). Files copied into adopter repositories keep the license text in `docs/LIFECYCLE-SUITE-LICENSE.txt`; installed skills keep it in `LICENSE.lifecycle-suite`. External material is registered in [docs/ATTRIBUTION.md](docs/ATTRIBUTION.md) using a controlled license-class vocabulary that `gates/check-open-source.sh` enforces.
