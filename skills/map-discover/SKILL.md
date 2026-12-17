---
name: map-discover
description: "Use when a request is still a one-liner: frame the customer, problem, evidence and success criteria before any design work. Produces problem-statement.md with seven required sections."
metadata:
  phase: "01"
  status: active
---

# map-discover

Engineering standards baseline: see `docs/STANDARDS.md` — selected in `map-design` (`Standards baseline`) and applied in every later stage.

## Trigger

- The request is one sentence ("build X") with no stated user, problem or success measure.
- A previous conclusion was "direction unclear".

## Input

- The user's own words and the current workarounds (competitors, spreadsheets, manual steps).
- Evidence that can be opened: feedback, tickets, data, interview notes.
- When evidence is missing, write `unverified`; never invent it.

## Steps

1. Name the customer: a role in a context, not "all users".
2. Describe the problem: how they solve it today, where it breaks, what it costs.
3. List at least two existing alternatives, including doing nothing.
4. State the differentiation without marketing language.
5. Attach one openable link per piece of evidence, or mark it `unverified`.
6. Write success criteria that `map-test` can check.
7. Write non-goals so scope cannot creep.

## Criteria

- `map-discover/problem-statement.md` has the sections Customer, Problem, Existing alternatives, Differentiation, Evidence, Success criteria, Non-goals.
- Evidence contains at least one `http(s)` link (else `E_EVIDENCE`).
- Non-goals is non-empty (else `E_EMPTY`).
- Customer, Problem and Success criteria never say "all users" / "all scenarios" / "everyone" (else `E_TOO_BROAD`); wording inside Non-goals is exempt.

## Counter-examples

- Customer written as "anyone who needs efficiency".
- Evidence is "I think so" or a screenshot nobody can open.
- Success criterion is "better experience", which cannot be tested.
- No non-goals; scope grows until the deadline.

## Self-check

```bash
bash skills/map-discover/gates/check-artifacts.sh changes/<id>
```

## Local practices

Read the detailed guide `docs/practices/universal/discover.md` when a checklist item needs examples or nuance. Apply only what fits the request; the guide is optional.

- **DISC-01 — Name the person and the moment.** Write the customer as a role in a context and the trigger that brings them here; avoid a demographic or "everyone".
- **DISC-02 — Observe the workaround.** Describe what the customer does today, what it costs, and at least two alternatives including doing nothing.
- **DISC-03 — Separate evidence from assumption.** Link each claim that a reviewer can open or label it `unverified`; never invent a quote, ticket, metric, or interview.
- **DISC-04 — State a falsifiable outcome.** Give a measurable success criterion with its baseline and target, and name how `map-test` could check it.
- **DISC-05 — Set a short non-goals list.** Say what this change will not solve or whom it will not serve, then note the riskiest assumption to revisit first.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 01-discover.
- 2026-12-17 linked the detailed local practices guide and stage checklist.
