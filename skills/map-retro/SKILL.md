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

## Changelog

- 2026-12-13 created.
- 2026-12-14 renamed from 09-retro.
