# fskill

A personal collection of Pi skills. This package loads only `skills/`; it does not install extensions, workflow commands, or personal settings.

## Install

```sh
pi install git:github.com/feynmannoy/fskill
```

Restart Pi or run `/reload` after installing. Use `/skill:<name>` to invoke a skill explicitly. To install from a local checkout instead, run `pi install "$HOME/fskill"`. Do not install both sources at once.

## Included skills

| Skill | Use it to |
| --- | --- |
| `codegraph-skill` | Trace unfamiliar code, callers, and change impact across files. Requires the CodeGraph CLI. |
| `grill-with-docs` | Stress-test a plan against the code and domain language. Record agreed terms in `CONTEXT.md` and significant decisions as ADRs. |
| `prototype` | Compare UI ideas or try tricky interactions in a disposable demo. |
| `retro` | Review a coding session and decide what to improve for future runs. |
| `tdd` | Build or fix behavior through small red → green slices, testing through public interfaces. |
| `writing-for-agents` | Write or revise skills and agent instructions. `retro` uses it as a shared reference. |

`grill-with-docs` bundles [Matt Pocock's standalone upstream version](https://github.com/mattpocock/skills/tree/694fa30311e02c2639942308513555e61ee84a6f/skills/engineering/grill-with-docs) unchanged, including its templates. Licenses and attribution are kept with each skill.

## Optional: Impeccable

Impeccable is not bundled. To use it, run the [upstream installer](https://github.com/pbakaus/impeccable#installation) with `npx impeccable install`.
