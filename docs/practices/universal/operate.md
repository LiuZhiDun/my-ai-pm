# Operate practices

Use with `map-operate` when a change is live or operating a released service/tool. Make reliability measurable, alert only when someone can act and learn from misses. Required artifact fields are defined in [docs/LIFECYCLE.md](../../LIFECYCLE.md).

## Rules

### OPR-01 Define service-level indicators from the user's point of view

- **Do:** For each important service-level indicator state the good event, numerator, denominator, measurement window and data source. Set a service-level objective with a target and window that reflects what users need, not what the server finds convenient. Pair latency or throughput with correctness where shortcuts could cheat the target.
- **Check:** Two engineers could compute the same indicator from the stated data. Exclude or separately report events users never see instead of inflating availability. Every SLO has a named owner and a review cadence.
- **Example:** "Good = a review request completes successfully within 2 seconds; numerator = successful requests under 2 s; denominator = all valid requests; window = 28 days; objective = 99.0%." "Average CPU below 70%" is a resource signal, not a user outcome.

### OPR-02 Turn the error budget into an explicit policy

- **Do:** Compute allowed unreliability from the SLO over the same window (for example, 99.0% objective allows about 1% bad events, or roughly 6.7 hours in 28 days). State thresholds for normal operation, warning and exhaustion, what changes at each level, who can approve exceptions and how the budget resets. Prefer freezing risky releases and directing effort to reliability when exhausted instead of punishing people.
- **Check:** Arithmetic matches the SLO window, and a reader knows exactly what happens when the budget is spent: release freeze scope, prioritization, escalation path and return-to-normal criteria. The policy is agreed before an incident, not improvised during one.
- **Example:** "At 50% consumed, reliability work is prioritized for the next planning cycle; at 100%, only reliability fixes and approved exceptions ship until two consecutive weeks within target." If no live service or indicator exists for a documentation change, state that and keep the policy as a readiness template rather than inventing measured consumption.

### OPR-03 Alert on symptoms with an owner and a runbook

- **Do:** Create alerts for user-visible symptoms or fast error-budget burn that require action. Include clear trigger thresholds, severity, responsible service or rotation, and a link to a runbook. Ensure the alert fires before the SLO is breached where possible; deduplicate noisy correlated signals.
- **Check:** For every alert ask "who is paged, what do they check first and what action can they take?". A condition with no possible action is a dashboard ticket, not a page. Validate the alert query or rule syntax locally when a live alert manager is unavailable.
- **Example:** "SLO fast burn: 14.4 times the allowed error rate over 1 hour sustained for 5 minutes; severity page; service review-api; runbook `runbooks/review-latency.md`." "CPU is 71%" without user impact is usually noise.

### OPR-04 Keep runbooks short, safe and current

- **Do:** Write steps to confirm the symptom, check likely causes, apply the safest mitigation, escalate if not improving and verify recovery. Include exact commands or console locations where possible, expected output, access requirements and warnings about actions that could worsen data loss. Note rollback inside the runbook, not only in release notes.
- **Check:** A responder unfamiliar with that day's change can follow it under stress, with every link and command valid. Rehearse on a non-production test or paper exercise, record gaps and update after every incident or near miss.
- **Example:** "Check dashboard X; if errors began after deploy Y, roll back per release plan; confirm error rate returns below baseline for 10 minutes; if not, escalate to owner Z with trace id." Avoid "debug the issue".

### OPR-05 Review incidents and near misses without blame

- **Do:** Record a UTC timeline of detection, response, mitigation and recovery; separate facts from assumptions. Look for contributing conditions in system design, tooling, docs and escalation, and assign a small number of owned, dated follow-ups. Update the SLO, alert, runbook or tests when the system allowed the failure.
- **Check:** Each action has an owner, due date and verification; "be more careful" is not accepted. The postmortem is shared with the people able to change the system and tracks completion in later reviews. Do not expose personal data or secrets in the write-up.
- **Example:** "TODO: add a failing test for empty manifests and alert on zero accepted requests (owner: service maintainer, due: next cycle)." A DONE action includes link to the merged fix and its passing check. Next: [retro.md](retro.md) for the wider cycle.

## Sources and ownership

Original synthesis for this MIT-licensed suite from general site-reliability and blameless-incident practice; no external text is copied. Registered references for operations, security and quality are in [docs/STANDARDS.md](../../STANDARDS.md) and [docs/ATTRIBUTION.md](../../ATTRIBUTION.md). For a record of an incident or cycle, see [retro.md](retro.md).
