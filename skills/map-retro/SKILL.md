---
name: map-retro
description: "Use after an incident or a cycle ends: write a blameless postmortem with a UTC timeline and owned action items, close it with a retrospective, and hand the next cycle a concrete input."
metadata:
  phase: "09"
  status: active
---

# map-retro

Engineering standards baseline: see `docs/STANDARDS.md` — selected in `map-design` (`Standards baseline`) and applied in every later stage.

## Trigger

- An incident was mitigated or the release cycle closed.
- The same problem keeps returning.

## Input

- The incident record, metrics and the change history.
- `map-operate/` alerts and SLO state.

## Steps

1. Write the postmortem without naming individuals.
2. Build a timeline of two or more UTC timestamps.
3. Turn every cause into an owned action item with due date and status.
4. Separate detection from response; both need actions.
5. Write the retrospective and the next-cycle input.

## Criteria

- `map-retro/postmortem-*.md` has nine sections: Summary, Impact, Root cause, Trigger, Response, Detection, Action items, Lessons, Timeline (else `E_SECTION`).
- Actions include at least one DONE and one TODO row (else `E_ACTION`).
- Timeline has at least two `YYYY-MM-DDTHH:MMZ` entries (else `E_TIMELINE`).
- `map-retro/next-cycle-input.md` references a postmortem (else `E_HANDOFF`).
- A retrospective file `retro-*.md` exists (else `E_FILE`).

## Counter-examples

- "No action items needed".
- Timeline in local time without a zone.
- Postmortem that names the person instead of the mechanism.

## Self-check

```bash
bash skills/map-retro/gates/check-artifacts.sh changes/<id>
```

## Local practices

Read the detailed guide `docs/practices/universal/retro.md` when a checklist item needs examples or nuance. Apply only what fits the request; the guide is optional.

- **RTR-01 — Build the record from facts and a UTC timeline.** Reconstruct what happened from logs, commits, chat decisions, alerts or other artifacts, giving times in UTC. Cover at least detection, first response, mitigation, recovery and resolution where applicable. Label anything inferred or remembered without a record as an assumption or `unverified`.
- **RTR-02 — Keep the review blameless and systems-focused.** Describe decisions in context: what information, incentives, time pressure, interfaces or safeguards were present. Ask how the system made the outcome reasonable or hard to notice, not who is "at fault". Invite the people closest to the work and record dissenting views.
- **RTR-03 — Find contributing causes, not one convenient root.** Trace the causal chain from trigger through enabling conditions to why detection or recovery took as long as it did. Use a technique such as repeated "what allowed this?" without forcing a single cause. Include what went well that should be preserved.
- **RTR-04 — Give actions an owner, a date and verifiable completion.** Choose a small number of high-leverage corrective or preventive actions. For each write what will change, who owns it, a due date or next-cycle milestone, how completion will be verified and a status from evidence. Record items already done as DONE with their proof; unresolved work is TODO and goes into the next cycle.
- **RTR-05 — Hand the next cycle something concrete.** Summarize the most important lesson, the open actions, and one specific input the next cycle can act on (a risk to test, a constraint for design, an expiring decision to revisit). Share the record with the team and update related runbooks, tests, gates, skills or docs in the same cycle when possible.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 09-retro.
- 2026-12-17 linked the detailed local practices guide and stage checklist.
