#!/usr/bin/env bash
# 验收：SKILL.md 与 references 的编号/链接/字段必须一致，description 必须能被解析。
# 用法：bash scripts/check.sh   （在仓库根目录或任意位置均可）
set -uo pipefail

cd "$(dirname "$0")/.."
SKILL_ROOT="."
SKILL="SKILL.md"
fail=0
say() { printf '  %s\n' "$*"; }
bad() { printf '\033[31m  ✗ %s\033[0m\n' "$*"; fail=$((fail + 1)); }
ok()  { printf '\033[32m  ✓ %s\033[0m\n' "$*"; }

echo "1) frontmatter"
name=$(awk '/^name:/{print $2; exit}' "$SKILL")
[ "$name" = "design-antipatterns" ] && ok "name=$name" || bad "name 应为 design-antipatterns，实际 '$name'"

echo "1b) 许可证"
grep -q '^license:' "$SKILL" && ok "SKILL.md 声明了 license" || bad "SKILL.md 缺 license 字段"
[ -f LICENSE ] && ok "LICENSE 存在" || bad "缺 LICENSE 文件"

# description 支持折叠块（>- / |）与单行两种写法；只校验解析后长度 ≤1024
desc=$(python3 - "$SKILL" <<'PY'
import re, sys
s = open(sys.argv[1]).read()
if not s.startswith("---"):
    print("NO_FRONTMATTER"); raise SystemExit
fm = s.split("---")[1]
m = re.search(r"^description:[ \t]*([>|][-+]?)?[ \t]*\n((?:[ \t]+.*\n)+)", fm, re.M)
if m:
    print(" ".join(l.strip() for l in m.group(2).splitlines()).strip())
else:
    m = re.search(r"^description:[ \t]*(.+)$", fm, re.M)
    print(m.group(1).strip().strip('"') if m else "")
PY
)
if [ -z "$desc" ] || [ "$desc" = "NO_FRONTMATTER" ]; then
  bad "description 解析失败（frontmatter 缺失或不可解析）"
else
  n=${#desc}
  [ "$n" -le 1024 ] && ok "description ${n} 字符（≤1024）" || bad "description ${n} 字符，超过 1024"
fi

echo "2) 引用文件存在"
for f in $(grep -o 'references/[a-z-]*\.md' "$SKILL" | sort -u); do
  [ -f "$SKILL_ROOT/$f" ] && ok "$f" || bad "$f 不存在"
done

echo "3) 编号一致性（SKILL.md ↔ references 条目）"
in_skill=$(grep -oE '\b(P|D|F)[0-9]+\b' "$SKILL" | sort -u)
in_d=$(grep -hoE '^## (P|D|F)[0-9]+ ·' "$SKILL_ROOT"/references/*.md | grep -oE '(P|D|F)[0-9]+' | sort -u)

missing=$(comm -23 <(echo "$in_skill") <(echo "$in_d"))
extra=$(comm -13 <(echo "$in_skill") <(echo "$in_d"))
[ -z "$missing" ] && ok "SKILL.md 的编号都在 references 里有条目" \
  || bad "SKILL.md 有、references 缺：$(echo "$missing" | tr '\n' ' ')"
[ -z "$extra" ] && ok "references 没有多余条目" \
  || bad "references 有、SKILL.md 未提及：$(echo "$extra" | tr '\n' ' ')"

echo "4) 每条 reference 条目都有「检出」，D 系列另有「反向指标」"
while IFS= read -r hdr; do
  id=${hdr%% *}
  body=$(awk -v id="$id" 'index($0, "## " id " ·"){f=1; next} /^## /{f=0} f' "$SKILL_ROOT"/references/*.md)
  echo "$body" | grep -q '检出' || bad "$id 缺「检出」"
  case "$id" in
    D*) echo "$body" | grep -q '反向指标' || bad "$id 缺「反向指标」" ;;
  esac
done < <(grep -hoE '^## (P|D|F)[0-9]+ ·' "$SKILL_ROOT"/references/*.md | sed 's/^## //')
[ "$fail" -eq 0 ] && ok "所有条目字段齐全"

echo
if [ "$fail" -eq 0 ]; then
  echo "通过。"
else
  echo "失败 $fail 项。"
  exit 1
fi
