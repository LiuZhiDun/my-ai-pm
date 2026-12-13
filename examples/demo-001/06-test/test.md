# Test evidence

### TC-1: request older than delay is queued

- Level: unit
- Criteria: exactly one reminder is queued for a request whose age exceeds the delay.
- Result: pass.

### TC-2: request younger than delay is ignored

- Level: unit
- Criteria: no reminder is queued for a request younger than the delay.
- Result: pass.

### TC-3: review cancels the reminder

- Level: unit
- Criteria: after a review event, the queued reminder is removed.
- Result: pass.

### TC-4: end-to-end reminder in staging

- Level: e2e
- Criteria: a staging request receives exactly one reminder, and a second review produces none.
- Result: pass.
