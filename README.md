# fskill

A personal collection of Pi skills. This package loads only `skills/`; it does not install extensions, workflow commands, or personal settings.

## Install

```sh
pi install git:github.com/feynmannoy/fskill
```

Restart Pi or run `/reload` after installing. Use `/skill:<name>` to invoke a skill explicitly. To install from a local checkout instead, run `pi install "$HOME/fskill"`. Do not install both sources at once.

## Included skills

`code-review`, `code-smells-skill`, `codebase-design`, `codegraph-skill`, `diagnosing-bugs`, `domain-modeling`, `grill-with-docs`, `handoff`, `pr`, `prototype`, `research`, `retro`, `tdd`, `web-design-guidelines`, and `writing-for-agents`.

Use `/skill:grill-with-docs` to stress-test a plan against the code and domain language, recording agreed terms in `CONTEXT.md` and significant decisions as ADRs. This is [Matt Pocock's standalone upstream version](https://github.com/mattpocock/skills/tree/694fa30311e02c2639942308513555e61ee84a6f/skills/engineering/grill-with-docs), bundled unchanged with its templates.

`retro` uses `writing-for-agents` as a shared reference for improving agent instructions and skills. For coding, `code-smells-skill` sets and checks change-specific constraints before and after implementation; `tdd` drives implementation through small red → green slices.

All included skills are available in this package; no separate skill repositories need to be installed. `codegraph-skill` still requires the CodeGraph CLI. Licenses and attribution are kept with their respective skills.

Impeccable is not bundled. To use it, run the [upstream installer](https://github.com/pbakaus/impeccable#installation) with `npx impeccable install`.
