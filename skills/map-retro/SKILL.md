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

- **RETRO-01 — Keep the postmortem blameless.** Describe mechanisms and conditions, not individuals; name contributing causes without judgment.
- **RETRO-02 — Record a shared UTC timeline.** Use at least two timestamped events, mark what was known then, and separate detection from response.
- **RETRO-03 — Convert causes into owned actions.** Give each action an owner, due date, and status; include both done and pending work where applicable.
- **RETRO-04 — Ask what would have changed the outcome.** Capture the earliest signal and the smallest durable prevention, then test or monitor it.
- **RETRO-05 — Hand the next cycle concrete input.** Write the next-cycle input with a reference to the postmortem and a clear decision or experiment to try first.

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 09-retro.
- 2026-12-17 linked the detailed local practices guide and stage checklist.
