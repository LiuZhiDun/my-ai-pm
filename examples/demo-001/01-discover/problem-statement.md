# Problem statement: review reminder

## Customer

Platform engineers who review pull requests in a team of four to eight, on a code host that does not send reminders.

## Problem

The average pull request waits 26 hours for the first review. Reviewers forget requests that arrive outside their focus time, and authors re-ping in chat, which adds noise.

## Existing alternatives

- Manual chat pings: works, but depends on someone remembering.
- Daily digest email: too coarse; a request can wait a full day.
- No change: measured at 26 hours in the sample below.

## Differentiation

The reminder is tied to the review request itself and stops as soon as a review is submitted, so it adds no new queue.

## Evidence

- Team survey (n=18), 2026-12-05: 15 of 18 say "first review often waits until the next day". https://example.com/survey/review-wait

## Success criteria

- Median time to first review drops from 26 hours to under 8 hours in a four-week comparison.
- Fewer than 10 percent of reminders are dismissed without a review.

## Non-goals

- Replacing the code host's notification settings.
- Automating review assignment.
