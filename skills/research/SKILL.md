---
name: research
description: Use when you need an answer you can verify against official docs, specs, source code, or first-party APIs. This skill writes a Markdown note with the findings and links to the sources that support them.
---

Do the research in the current session by default. Use a background agent with a fresh context only if the user explicitly authorizes delegation and the tool is available.

In either case:

1. Investigate the question against **primary sources** (official docs, source code, specs, first-party APIs), not a secondary write-up of them. Follow every claim back to the source that owns it.
2. Write the findings to a single Markdown file, citing each claim's source.
3. Save it where the repo already keeps such notes; match the existing convention, and if there is none, put it somewhere sensible and say where.
