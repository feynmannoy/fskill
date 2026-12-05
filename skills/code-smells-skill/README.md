# Code Smells Skill

Help coding agents catch three kinds of debt in otherwise working code: structural debt (D1–D8), backend performance debt (P1–P10), and frontend debt (F1–F10). The checklists describe observable patterns, false positives, and concrete fixes. Check earlier items first within each category; review order is not severity.

Before editing, turn the relevant checks into concrete constraints for this change. After editing, use the diff to verify those same constraints and report any exception. [TDD](../tdd/SKILL.md) is the implementation method between these checks. In a standalone review, report evidence, impact, and the smallest useful fix with a `file:line` reference. Ask before refactoring if the user did not request changes.

## Install and use

```sh
pi install git:github.com/feynmannoy/fskill
```

Reload Pi and run `/skill:code-smells-skill`. Start with [SKILL.md](SKILL.md); read the references only as needed:

- [Structural debt](references/design-decay.md)
- [Backend performance](references/performance.md)
- [Frontend debt](references/frontend.md)
- [Worked examples](references/worked-example.md)

Run `bash scripts/check.sh` from this directory to check the description, license, references, numbered entries, and required fields.

Originally published as [code-smells-skill](https://github.com/feynmannoy/code-smells-skill). This English adaptation retains the original [license and attribution](LICENSE).
