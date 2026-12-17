# Discover practices

Use with the `map-discover` skill before design. The output is a problem worth solving and a way to recognize success, not a preselected solution. See the stage contract in [docs/LIFECYCLE.md](../../LIFECYCLE.md).

## Rules

### DISC-01 Name the customer and the moment of need

- **Do:** Identify who experiences the problem, what triggers it and what they do today instead. Use a real role or segment, not "everyone". State the workaround and its cost without assuming the proposed product is the only option.
- **Check:** Another person can name the customer, the triggering situation and the current workaround from the statement alone. If the only customer is "the team" check that this is genuinely the affected group.
- **Example:** "A returning learner with 20 saved items must scroll and guess which five to review, so they keep their own list in a note." This is testable; "users want a better experience" is not.

### DISC-02 Describe the observable problem, not a preferred feature

- **Do:** State the symptom, its frequency or scale and its impact on the customer. Keep implementation ideas out of the problem statement; record them later as alternatives in design. Separate the trigger event from the recurring workaround.
- **Check:** Remove any product or feature name: the problem should still be understandable. If the sentence only makes sense as "we lack X feature", you have probably written a solution.
- **Counter-example:** "Add an AI dashboard so the team can see metrics" names a solution. "At Monday review the owner spends 30 minutes joining three exports by hand and still misses failed jobs" names the problem that a dashboard is one option to address.

### DISC-03 Separate evidence from assumptions

- **Do:** Attach a source to every factual claim: an observation, support quote, log excerpt, measured baseline or existing research registered in [docs/ATTRIBUTION.md](../../ATTRIBUTION.md). If you only have an assumption, write `unverified` and say how you would check it. Never invent a quote, number or citation.
- **Check:** Highlight each number and customer claim; trace it to a link or explicitly mark it `unverified`. Verify a sampled source opens and says what you attribute to it.
- **Example:** "Median export took 14 minutes in five runs on 2026-12-10 (log link); willingness to pay is `unverified`" is honest. The same numbers with no origin are invented precision.

### DISC-04 Write success as an observable change and name what is out of scope

- **Do:** Define one or two outcome measures with baseline, target and observation window (for example, time, error rate, task completion). Combine a leading behavior measure with a guard metric when a target could be gamed. List explicit non-goals that a reasonable reader might otherwise assume are included.
- **Check:** Two people could inspect the same evidence after delivery and reach the same yes/no judgement on each criterion. A criterion that needs a subjective adjective alone is not yet testable.
- **Example:** "At least 90% of sampled weekly reviews are completed without the external note list; report export failures do not rise above the current 0.5% baseline." See the full gate contract in [docs/LIFECYCLE.md](../../LIFECYCLE.md).

## Sources and ownership

Original synthesis for this MIT-licensed suite from general product-discovery and requirements practice; no external text is copied. The conceptual references for design and quality are registered in [docs/STANDARDS.md](../../STANDARDS.md) and [docs/ATTRIBUTION.md](../../ATTRIBUTION.md). Next stage: [design.md](design.md).
