# Stories

### STORY-1: reminder scheduler

Schedule a job that finds review requests older than the configured delay.

- Acceptance: a request older than the delay produces exactly one queued reminder; a request younger does not.
- Estimate: 5d
- ADR: ADR-001

### STORY-2: cancel on review

Cancel a queued reminder when a review is submitted.

- Acceptance: after a review event, no reminder is sent for that request.
- Estimate: 3d

### STORY-3: repository setting

Expose the delay as a per-repository setting.

- Acceptance: changing the setting affects only the next reminder.
- Estimate: 2d

### STORY-4: metrics

Emit reminder sent, cancelled and dismissed counts.

- Acceptance: the three counters are queryable per day.
- Estimate: 2d
