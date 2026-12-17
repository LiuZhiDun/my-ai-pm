# Retrospective and incident-learning practices

Use with `map-retro` after an incident or cycle. The purpose is a more reliable system and useful follow-through, not a polished story or a search for someone to blame. Artifact sections and gate expectations are in [docs/LIFECYCLE.md](../../LIFECYCLE.md).

## Rules

### RTR-01 Build the record from facts and a UTC timeline

- **Do:** Reconstruct what happened from logs, commits, chat decisions, alerts or other artifacts, giving times in UTC. Cover at least detection, first response, mitigation, recovery and resolution where applicable. Label anything inferred or remembered without a record as an assumption or `unverified`.
- **Check:** Every material time or number traces to an artifact; conflicting sources are mentioned rather than smoothed over. A reader can distinguish what the system did from what people believed at the time.
- **Example:** "2026-12-17 13:02 UTC: gate exits 0 on duplicate rule; 13:05 fix pushed; 13:09 regression passes." Inventing a minute-accurate timestamp from memory when no log exists is fabrication.

### RTR-02 Keep the review blameless and systems-focused

- **Do:** Describe decisions in context: what information, incentives, time pressure, interfaces or safeguards were present. Ask how the system made the outcome reasonable or hard to notice, not who is "at fault". Invite the people closest to the work and record dissenting views.
- **Check:** Findings and actions target systems, tests, docs, observability or decision rules rather than personal traits. People can speak candidly without fear of punishment; accountability means owning follow-up work, not being shamed.
- **Example:** "The check was easy to run against the real tree, so a failure could look fine after a partial write" leads to isolated fixture design and a failing test. "The author was careless" leads nowhere actionable.

### RTR-03 Find contributing causes, not one convenient root

- **Do:** Trace the causal chain from trigger through enabling conditions to why detection or recovery took as long as it did. Use a technique such as repeated "what allowed this?" without forcing a single cause. Include what went well that should be preserved.
- **Check:** The explanation accounts for the timeline and evidence, including gaps in detection. If the proposed cause would not have produced the observed outcome, keep investigating instead of settling for the first plausible label.
- **Example:** A doc link rotted because (a) the checker didn't resolve it, (b) the move happened without updating an index and (c) no fixture exercised broken links. Fixing only the link addresses the symptom; adding link validation addresses recurrence.

### RTR-04 Give actions an owner, a date and verifiable completion

- **Do:** Choose a small number of high-leverage corrective or preventive actions. For each write what will change, who owns it, a due date or next-cycle milestone, how completion will be verified and a status from evidence. Record items already done as DONE with their proof; unresolved work is TODO and goes into the next cycle.
- **Check:** A TODO has an owner and due date, and a DONE has an artifact, commit or test that proves it. Avoid vague intentions such as "be more careful", "improve communication" or a long backlog nobody will review. If the team deliberately accepts a risk, record that decision and owner.
- **Example:** "TODO: add `E_LINK` regression to temp-root fixtures; owner: gate maintainer; due 2026-12-20; verify check-gate-regressions.sh fails before fix and passes after." Done items include the commit and rerun result.

### RTR-05 Hand the next cycle something concrete

- **Do:** Summarize the most important lesson, the open actions, and one specific input the next cycle can act on (a risk to test, a constraint for design, an expiring decision to revisit). Share the record with the team and update related runbooks, tests, gates, skills or docs in the same cycle when possible.
- **Check:** The next-cycle input has an owner or clear audience, is traceable to a finding and is not merely a restatement of the whole report. Follow up on previously recorded actions at the next review and report overdue items without blaming individuals.
- **Example:** "Next cycle input: run the practice gate against one old adopter fixture before release, because bootstrap upgrade paths are not covered yet. Owner: release maintainer." This gives the next cycle an actionable check, not just a theme like "quality".

## Sources and ownership

Original synthesis for this MIT-licensed suite from general retrospective and incident-learning practice; no external text is copied. Registered references for quality, security and operability topics are in [docs/STANDARDS.md](../../STANDARDS.md) and [docs/ATTRIBUTION.md](../../ATTRIBUTION.md). Return to the [practice hub](../README.md) or use [operate.md](operate.md) for live-service controls.
