# Design: review reminder

## Background and scope

A background job watches review requests and sends one reminder after a configurable delay. Scope is the reminder path only; review assignment stays in the code host.

## Goals

- One reminder per request, at most.
- The reminder stops when a review is submitted.
- Configuration per repository.

## Non-goals

- Escalation to managers.
- Mobile push.

## Approach

A scheduler runs every five minutes, reads open review requests via the code host API, and queues reminders whose delay elapsed. A review event cancels the pending reminder.

## Alternatives

### Alternative A: chat bot command

A chat bot sends the reminder into the team channel.

- Cost: depends on chat platform availability.
- Drawback: reminders become channel noise.

### Alternative B: polling by reviewers

Each reviewer polls a dashboard page.

- Cost: low implementation cost.
- Drawback: the wait problem remains, because polling is the thing that already fails.

The chosen approach trades infrastructure for reliability: trade-off is one more service to operate, in exchange for reminders that do not depend on people remembering.

## Cross-cutting concerns

- Privacy: reminder text contains the pull request title only.
- Performance: one API read per repository per five minutes.
- Rollback: disable the scheduler; queued reminders are dropped.
- Failure mode: if the code host API is down, reminders are delayed, not lost.

## Standards baseline

- coding | yes | repository shell and Markdown style | this demo records the design decision only and keeps its Markdown consistent.
- security | yes | OWASP ASVS L1 plus fail-closed input checks | the scheduler reads code host data and must reject malformed configuration.
- quality | yes | ISO/IEC/IEEE 29119 plus the demo gates | each stage artifact is checked by a deterministic offline gate.
- privacy | yes | GDPR and PIPL minimization | the reminder carries the pull request title only and no personal profile data.
- opensource | yes | SPDX identifiers and MIT license | the example is distributed with the suite and needs clear license provenance.
- design | yes | ISO/IEC/IEEE 42010 and an ADR | the reminder service boundary and deployment choice are recorded as a decision.
- crypto | no | N/A | no secrets, encryption or signatures are introduced by the reminder path.

## Decision

The reminder service is recorded in `adr/0001-reminder-service.md`.
