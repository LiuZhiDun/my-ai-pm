# Postmortem: duplicate reminders

## Summary

On 2026-12-20 the scheduler sent duplicate reminders for 14 review requests after a deploy restarted the job mid-run.

## Impact

14 requests received two reminders; no reviews were missed; no data was lost.

## Root cause

The job recorded the reminder id after sending, so a restart between send and record produced a second send.

## Trigger

Deploy during the five-minute window, which restarted the job.

## Response

The job was disabled, the duplicate queue drained, and the fix deployed within 35 minutes.

## Detection

A reviewer complained in chat; the reminder-sent counter doubled compared with the daily baseline.

## Action items

| Action | Owner | Due | Status |
|---|---|---|---|
| Record reminder before sending | alice | 2026-12-21 | DONE |
| Add regression test for restart mid-run | bob | 2026-12-22 | TODO |

## Lessons

Sending first and recording later cannot be exactly-once.

## Timeline

- 2026-12-20T02:10Z deploy starts
- 2026-12-20T02:14Z counter doubles
- 2026-12-20T02:20Z job disabled
- 2026-12-20T02:45Z fix deployed
