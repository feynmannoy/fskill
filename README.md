# fskill

A personal collection of Pi skills. This package loads only `skills/`; it does not install extensions, workflow commands, or personal settings.

## Install

```sh
pi install git:github.com/feynmannoy/fskill
```

Restart Pi or run `/reload` after installing. Use `/skill:<name>` to invoke a skill explicitly. To install from a local checkout instead, run `pi install "$HOME/fskill"`. Do not install both sources at once.

## Included skills

`code-review`, `codebase-design`, `domain-modeling`, `handoff`, `impeccable`, `interview-me`, `pr`, `prototype`, `research`, `retro`, and `tdd`.

[`codegraph`](https://github.com/feynmannoy/codegraph-skill) and [`design-antipatterns`](https://github.com/feynmannoy/code-smells-skill) are maintained separately. Licenses and attribution are kept with their respective skills.
