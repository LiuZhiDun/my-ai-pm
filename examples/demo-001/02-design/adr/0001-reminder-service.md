# ADR-001: run reminders as a scheduled job

Status: accepted
Date: 2026-12-08

## Context

Reminders must survive a browser being closed and must not depend on the code host's notification settings.

## Decision

A scheduled job runs every five minutes outside the code host and sends at most one reminder per review request.

## Consequences

- One more service to deploy and monitor.
- The job can be disabled without touching the code host.
