---
name: code-smells-skill
description: Use when you’re about to change code or want to check an existing diff for design and performance problems. This skill explains what to watch out for, checks the changed lines, and points out problems with evidence and a suggested fix.
license: CC-BY-4.0
metadata:
  version: "2.3.0"
---
# Code Smells

Look for observable patterns that raise change, request, or interaction costs. Correctness, security, accessibility, data races, data consistency, test quality, and style are out of scope.

Check structural debt first: it spreads through copying without triggering alerts. Within each list, check lower IDs first; these indicate order, not frequency or severity.

| ID | Pattern | What to avoid or change |
|---|---|---|
| D1 | Needless Complexity | Wait for a second real use before adding an interface, base class, option, or plugin layer. |
| D2 | Over-Protection | Validate at boundaries; do not recheck a non-null contract, hide errors behind defaults, or keep fallbacks no one can observe. Handle failures or propagate them with context. |
| D3 | Opacity | Use domain names instead of `data`, `process`, `handle`, or `Manager` when those names obscure intent. |
| D4 | Needless Repetition | Keep one business rule in one place; do not merge unrelated concepts just because their code looks alike. |
| D5 | Fragility | Remove implicit dependencies that make unrelated behavior break when this code changes. |
| D6 | Rigidity | Avoid small changes that require coordinated edits across many files. |
| D7 | Viscosity | Make the correct path easier than the shortcut, including fast local verification. |
| D8 | Immobility | Separate reusable logic from irrelevant dependencies. |
| P1 | Chatty I/O | Batch per-record I/O; accumulate high-frequency events and write once on a meaningful action. |
| P2 | Extraneous Fetching | Select only needed rows and fields; paginate rather than loading the whole object graph. |
| P3 | Improper Instantiation | Reuse clients and pools instead of constructing them on every request. |
| P4 | Retry Storm | Use bounded retries with backoff, jitter, and idempotency where needed. |
| P5 | Synchronous I/O | Do not block request threads or use `.Result`, `.Wait()`, or synchronous sleep inside async flows. |
| P6 | No Caching | Cache expensive repeated work only with a complete key and an explicit invalidation policy. |
| P7 | Busy Front End | Queue heavy work for a worker instead of starting it from a web request thread. |
| P8 | Busy Database | Keep business computation out of the database when it bottlenecks storage and queries. |
| P9 | Noisy Neighbor | Isolate or limit tenants when one can degrade service for the rest. |
| P10 | Monolithic Persistence | Separate storage workloads when conflicting access patterns materially interfere. |
| F1 | Effect Fetching | Prefer a server component, loader, or query library to hand-rolled fetch state in `useEffect`. |
| F2 | Effect Race | Cancel obsolete requests, check request identity, or delegate to a query library. |
| F3 | Effect Loop | Derive state during render or update it in an event instead of feeding an effect its own dependency. |
| F4 | Stale Closure | Use accurate dependencies, functional updates, refs, or `useEffectEvent` as appropriate. |
| F5 | Client/Server Misplacement | Push `"use client"` down to interactive leaves and pass only needed fields across the RSC boundary. |
| F6 | Render Waterfall | Run independent requests in parallel rather than serially awaiting them. |
| F7 | Unnecessary Re-render | Profile before memoizing; stabilize props or split Context when evidence points there. |
| F8 | Oversized Bundle | Prefer direct imports, lazy loading, and deferred noncritical third-party scripts. |
| F9 | Unvirtualized List | Virtualize, paginate, or skip offscreen rendering for large lists. |
| F10 | Missing States | Cover loading, error, empty, and success; contain rendering failures with error boundaries. |

Read only the relevant entries in [design-decay](references/design-decay.md), [performance](references/performance.md), or [frontend](references/frontend.md). See [worked examples](references/worked-example.md) for findings and false positives.

## Action A: Before and after writing code

1. **Before the first implementation edit**, identify the touched layers using the table below and read only their relevant detection signals. Write a preflight of at most five lines in the plan or progress update: turn the applicable pattern IDs into concrete constraints for this change (e.g., `P1: one bulk lookup per export, not one query per row`). If none apply, say why. If a constraint cannot be met within scope or compatibility limits, name the exception and its cost before editing.
2. **Implement the change.** Use [TDD](../tdd/SKILL.md) when appropriate to drive the red → green slices. The preflight constrains the implementation; it does not prescribe the editing or testing method. If the touched layers change, update the preflight before editing those layers.
3. **Before handoff**, check each preflight constraint against the added or changed lines. Follow a changed call into its surrounding code only as needed to verify the constraint. Record `met`, `fixed`, or `open` with brief evidence; if nothing applied, say so. Fix violations introduced by this change when in scope and recheck; report any remaining exception. Passing tests alone are not evidence that a smell constraint was met.

| Where you are working | Read |
|---|---|
| Module, interface, abstraction, or config | D1, D3 |
| Validation, error handling, fallback, or retries | D2 first, then P4 |
| Queries, listing, reports, or exports | P2, P6 |
| Writes, schema, or migrations | P1, P10 |
| External calls, queues, webhooks, or loops | P1, P4, P5 |
| New clients, connections, or pools | P3 |
| Background work in the web layer | P7 |
| Boundaries, reuse, or dependencies | D4, D5, D6, D8 |
| Component data loading or refetching | F1, F2, F3 |
| Effects, subscriptions, timers, or callbacks | F3, F4 |
| Client/server splits or RSC props | F5 |
| Request order in pages, routes, or trees | F6 |
| Memo, Context, lists, or input responsiveness | F7, F9 |
| Dependencies, bundles, or third-party scripts | F8 |
| Async UI or error handling | F10 |

## Action B: Review code

1. State the scope: user-specified paths, then uncommitted `git diff`, then `git diff main...HEAD`. Narrow with the table above. If unclear, ask rather than scanning the whole repository.
2. Check the reference's false positives before reporting. Keep only findings backed by a specific line or metric.
3. Sort by severity. Give each finding's `file:line`, pattern, evidence, impact, and smallest concrete fix.

| Severity | Typical findings |
|---|---|
| **Must fix** | Hot-path cost amplification or hidden failures: D2, P1, P3, P4, P5, F1, F3, F10 |
| **Recommended** | Higher extension or change cost: D1, D4, P2, P6, P7, F2, F6, F8 |
| **Watch** | A trend that needs confirmation: D3, D5, D6, D7, D8, P8, P9, P10, F4, F5, F7, F9 |

For **Watch** findings, name a concrete cost (e.g., files and tests affected by the next change). Close with coverage, counts by severity, and the biggest risk. Ask before refactoring unless changes were requested.

## Judgment rules

- Keep the diff proportional to the request; separate formatting, bulk renaming, and unrelated cleanup.
- Do not justify a speculative wrapper with future flexibility or a silent fallback with resilience. Ask about unstated requirements. If a failure cannot be handled here, propagate it rather than hiding it.
- If suggesting a cache, specify its complete key and freshness window. If removing a check, identify the layer that guarantees the invariant.
- Judge by evidence, not by who or what wrote the code. Describe the smallest fix; label optional refactors separately.

## Sources

The P list draws from Microsoft Azure Architecture Center's *Performance antipatterns*. Seven D entries draw from Davis (1988), as discussed by Robert C. Martin in *Agile Software Development*; D2 comes from reviewing generated code. The frontend reference lists its sources. The numbering reflects review priority, not the source ordering; cite source entries by name. Translated and adapted from the original `code-smells-skill` documentation for fskill.
