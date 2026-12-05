---
name: code-review
description: "Use when you need to review a PR, a diff, or local changes. This skill checks two things separately: whether the change meets the requirements and whether it follows the repo’s coding standards. It points to the relevant lines for each finding."
---

Review the requested changes along two axes:

- **Standards**: does the code conform to this repo's documented coding standards?
- **Spec**: does the code faithfully implement the originating issue / spec?

Review both axes in the current session by default. Delegate independent passes only if the user explicitly authorizes it and sub-agents are available. Use a fresh context for each delegated pass.

## Process

### 1. Identify the review scope

For a requested working-tree review, use `git status --short` and `git diff HEAD` to cover staged and unstaged edits; read relevant untracked files listed by status. For a staged-only review, use `git diff --cached`. No baseline is needed for either.

For a PR, use its base and head; for an explicit Git baseline, verify it resolves and compare from the merge base (`git diff <base>...<head>`). List the relevant commits when there are any. State the scope, report empty or invalid comparisons, and ask only if the intended scope cannot be determined.

### 2. Identify the spec source

Look for the originating spec, in this order:

1. Issue references in the commit messages (`#123`, `Closes #45`, GitLab `!67`, etc.), fetched via the workflow in the tracker doc.
2. A path the user passed as an argument.
3. A spec file under `docs/`, `specs/`, or `.scratch/` matching the branch name or feature.
4. Use requirements stated in the conversation when no formal spec is available, and label that basis. If there are no requirements to check, report "no spec available" and continue with Standards.

### 3. Identify the standards sources

Search the repo for every file that documents how code should be written. When `CODING_STANDARDS.md` or `CONTRIBUTING.md` exists, it must be on the list.

On top of whatever the repo documents, the Standards axis always carries the **smell baseline** below: a fixed set of Fowler code smells (_Refactoring_, ch.3) that applies even when a repo documents nothing. Two rules bind it:

- **The repo overrides.** A documented repo standard always wins; where it endorses something the baseline would flag, suppress the smell.
- **Always a judgement call.** Each smell is a labelled heuristic ("possible Feature Envy"), never a hard violation. Like any standard here, skip anything tooling already enforces.

Each smell reads *what it is* → *how to fix*; match it against the diff:

- **Mysterious Name**: a function, variable, or type whose name doesn't reveal what it does or holds. → rename it; if no honest name comes, the design's murky.
- **Duplicated Code**: the same logic shape appears in more than one hunk or file in the change. → extract the shared shape, call it from both.
- **Feature Envy**: a method that reaches into another object's data more than its own. → move the method onto the data it envies.
- **Data Clumps**: the same few fields or params keep travelling together (a type wanting to be born). → bundle them into one type, pass that.
- **Primitive Obsession**: a primitive or string standing in for a domain concept that deserves its own type. → give the concept its own small type.
- **Repeated Switches**: the same `switch`/`if`-cascade on the same type recurs across the change. → replace with polymorphism, or one map both sites share.
- **Shotgun Surgery**: one logical change forces scattered edits across many files in the diff. → gather what changes together into one module.
- **Divergent Change**: one file or module is edited for several unrelated reasons. → split so each module changes for one reason.
- **Speculative Generality**: abstraction, parameters, or hooks added for needs the spec doesn't have. → delete it; inline back until a real need shows.
- **Message Chains**: long `a.b().c().d()` navigation the caller shouldn't depend on. → hide the walk behind one method on the first object.
- **Middle Man**: a class or function that mostly just delegates onward. → cut it, call the real target direct.
- **Refused Bequest**: a subclass or implementer that ignores or overrides most of what it inherits. → drop the inheritance, use composition.

**Term drift is a Standards finding.** If the diff changes the behaviour of a domain concept, check the project glossary (the path `AGENTS.md` names) still defines that concept correctly. A stale or missing entry is reported on the Standards axis, not silently fixed.

### 4. Run two independent passes

- **Standards:** Cite the file and rule for each documented violation. For smells, name the heuristic and cite the changed lines. Do not treat heuristics as rules or duplicate findings covered by tooling.
- **Spec:** Cite the relevant requirement and changed lines for missing or partial behavior, scope creep, or incorrect implementation. If no requirements are available, mark this pass as not assessed.

If delegation is explicitly authorized and available, pass the same review scope to each reviewer, with the standards sources and smell baseline for one and the requirements for the other. Otherwise do both passes here.

### 5. Aggregate

Present the two reports under `## Standards` and `## Spec` headings, verbatim or lightly cleaned. Do **not** merge or rerank findings, because the two axes are deliberately separate (see _Why two axes_).

End with a one-line summary: total findings per axis, and the worst issue _within each axis_ (if any). Don't pick a single winner across axes: that's the reranking the separation exists to prevent.

## Why two axes

A change can pass one axis and fail the other:

- Code that follows every standard but implements the wrong thing → **Standards pass, Spec fail.**
- Code that does exactly what the issue asked but breaks the project's conventions → **Spec pass, Standards fail.**

Reporting them separately stops one axis from masking the other.
