---
name: diagnosing-bugs
description: Use when something breaks and you don’t know why or how to reproduce it. This skill looks for a reliable way to trigger the failure, checks possible causes, and reports what the evidence shows and what to try next.
---

# Diagnose a Bug

Investigate one observed symptom, not the repository at large. Use this when the cause or reproduction is unclear. If the failure is already understood and the user wants a fix, use TDD or the existing regression test instead.

## Establish the symptom

Use the reported behavior, expected behavior, and relevant environment or recent changes. If the user only invokes the skill and there is no symptom in context, ask what went wrong and what they expected. If they already told you, do not ask again.

## Build a feedback loop

Find the fastest repeatable signal that distinguishes this failure from unrelated ones: an existing test, a small local reproduction, a controlled request against a local app, or a benchmark with a known-good baseline. State what counts as failing and passing. For intermittent issues, record conditions and failure counts; a passing run alone is not proof. Prefer local and reversible observations. Redact credentials and personal data before reporting logs or artifacts.

## Isolate the cause

1. List the most plausible explanations and what each predicts you would observe.
2. Change one relevant condition at a time. Use focused logs, a smaller input, or a known-good revision if it can discriminate between hypotheses.
3. Record which observations support or rule out each explanation. Check what the evidence actually proves. If the signal is unreliable or the environment is unavailable, say what remains unknown and ask for the smallest missing piece of evidence.

## Report and hand off

Report the reproduction, what you observed, the supported cause or remaining hypotheses, and the smallest recommended next step. Do not change product code on a diagnosis-only request. If a fix is already requested and the cause is isolated, preserve the signal as a failing regression test when feasible, then verify that the fix clears that same failure. No separate command is required.

Inspired by [Matt Pocock's diagnosing-bugs skill](https://github.com/mattpocock/skills/tree/255351f0a1d3a3a1b6fcf87200c1110f5e8c5777/skills/engineering/diagnosing-bugs).
