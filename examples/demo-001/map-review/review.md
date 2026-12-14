# Review

- Author: alice
- Reviewer: bob, carol
- Risk: medium
- Verdict: approved

## What was checked

- Scheduler handles an empty request list.
- Cancellation path when the review event arrives late.
- The setting is read once per run, not per request.

## Assumptions

- The code host API allows five-minute polling for a repository of this size.
