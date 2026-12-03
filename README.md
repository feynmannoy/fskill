# fskill

A personal collection of Pi skills. This package loads only `skills/`; it does not install extensions, workflow commands, or personal settings.

## Install

```sh
pi install git:github.com/feynmannoy/fskill
```

Restart Pi or run `/reload` after installing. Use `/skill:<name>` to invoke a skill explicitly. To install from a local checkout instead, run `pi install "$HOME/fskill"`. Do not install both sources at once.

## Included skills

`code-review`, `code-smells-skill`, `codebase-design`, `codegraph-skill`, `diagnosing-bugs`, `domain-modeling`, `handoff`, `interview-me`, `pr`, `prototype`, `research`, `retro`, `tdd`, and `web-design-guidelines`.

All included skills are available in this package; no separate skill repositories need to be installed. `codegraph-skill` still requires the CodeGraph CLI. Licenses and attribution are kept with their respective skills.

Impeccable is not bundled. To use it, run the [upstream installer](https://github.com/pbakaus/impeccable#installation) with `npx impeccable install`.
