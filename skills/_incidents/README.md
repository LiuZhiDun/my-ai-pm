# Incidents

One file per failure that taught something. Keep it short and factual.

Format:

```text
# <short title>

## Symptom
What was observed, including the exact command and output.

## Root cause
The mechanism, not the blame.

## Fix
What changed.

## Regression
The test or gate that now catches it.
```

Link the regression case or gate in the file. If a fix has no regression, it is not an incident closed.
