---
name: codegraph-skill
description: Use when you need to understand unfamiliar code, follow a feature across files, or check what a change might affect. CodeGraph shows where functions and types are defined, what calls what, and which code and tests may be affected.
---

# CodeGraph: Structural Search

Use the local, offline `codegraph` CLI through the shell. A single indexed query can return symbols, source, and call relationships without opening files one by one.

## When to use it

Use it for structural questions: who calls X, how a feature flows end to end, what a change could affect, and which tests cover that change. Text searches can miss overloaded names, interface implementations, dynamic dispatch, and cross-file paths.

| Situation | Use instead |
|---|---|
| One known file | Read it directly |
| Strings, logs, config values, documentation, or non-code files | `rg` |
| A small repo with no `.codegraph/` index | `rg` and file reads; don't build an index just for this |
| A general coding question | No repository search |
| A directory listing | `ls` |

## Commands

| Question | Command |
|---|---|
| How does it work end to end? | `codegraph explore "X"` |
| What context does this task need? | `codegraph context "task" --format markdown` |
| Where is a named symbol? | `codegraph query "<name>"` |
| What is this symbol and what surrounds it? | `codegraph node "<name>"` |
| Who calls it? | `codegraph callers "<symbol>"` |
| What does it call? | `codegraph callees "<symbol>"` |
| What might a change affect? | `codegraph impact "<symbol>" -d 3` |
| Which tests might be affected? | `codegraph affected <file1> <file2>` |
| What files are indexed? | `codegraph files` |

Use `-l` / `--limit` to cap results, `--no-code` for structure only, `-j` / `--json` for machine-readable output, and `-f <file>` to disambiguate a symbol. `-d` controls impact depth. Commands target the working directory; use `-p <path>` for another project. Prefer one `explore` or `context` query to repeated text searches.

## Indexing and fallback

- `codegraph status` shows index statistics and freshness. `codegraph init` creates `.codegraph/`; it is normally a local artifact, not a tracked file unless the team shares the index.
- If the index is missing or a query fails, try `codegraph init` once when indexing is warranted. After a large refactor, try `codegraph sync` once if the index seems stale. `codegraph index` rebuilds it.
- If the index still cannot be used, fall back to `rg` and file reads and say that text search is an approximation. Do not keep retrying the same failed command.
- Use the CLI only. Do not run `codegraph install` or configure MCP unless explicitly requested.

## Reporting

Cite `file:line` or symbol names for claims from `callers`, `impact`, or `affected`. Quote only the parts of `explore` or `context` that inform the decision. Use `impact` to bound your edits; leave unrelated cleanup for a separate change.
