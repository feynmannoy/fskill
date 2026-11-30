#!/usr/bin/env bash
# Check the skill header, references, numbered entries, and required fields.
set -euo pipefail
cd "$(dirname "$0")/.."

python3 - <<'PY'
from pathlib import Path
import re
import sys

skill = Path('SKILL.md').read_text(encoding='utf-8')
header = skill.split('---', 2)[1] if skill.startswith('---\n') else ''
errors = []

if not re.search(r'^name: code-smells-skill$', header, re.M):
    errors.append('Expected name: code-smells-skill')
description = re.search(r'^description: (\S[^\n]*)$', header, re.M)
if not description or len(description[1]) > 1024:
    errors.append('Expected a nonempty description of at most 1024 characters')
if not re.search(r'^license: CC-BY-4\.0$', header, re.M) or not Path('LICENSE').is_file():
    errors.append('Expected the CC BY 4.0 declaration and license file')

for path in sorted(set(re.findall(r'references/[a-z-]+\.md', skill))):
    if not Path(path).is_file():
        errors.append(f'Missing reference: {path}')

series = {'design-decay': ('D', 8), 'performance': ('P', 10), 'frontend': ('F', 10)}
expected = set()
for stem, (prefix, count) in series.items():
    ids = {f'{prefix}{n}' for n in range(1, count + 1)}
    expected.update(ids)
    path = Path(f'references/{stem}.md')
    if not path.is_file():
        continue
    entries = re.split(r'^## ([DPF]\d+) · [^\n]+\n', path.read_text(encoding='utf-8'), flags=re.M)
    actual = entries[1::2]
    if set(actual) != ids or len(actual) != count:
        errors.append(f'{path}: expected each of {", ".join(sorted(ids))} exactly once')
    for entry, body in zip(actual, entries[2::2]):
        if '- **Detect**:' not in body:
            errors.append(f'{entry}: missing detection signal')
        if entry.startswith('D') and '- **Healthy signal**:' not in body:
            errors.append(f'{entry}: missing healthy signal')

if set(re.findall(r'\b[DPF]\d+\b', skill)) != expected:
    errors.append('SKILL.md and the reference indexes use different IDs')

if errors:
    sys.exit('\n'.join(errors))
print('Code Smells checks passed: header, license, references, and 28 numbered entries.')
PY
