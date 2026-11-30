# design-antipatterns

给 coding agent 装一道闸门，拦三类"能跑但会变贵"的代码债。**编号即优先级**：D1 最该先查，D8 最后；P1 最该先查，P10 最后；F1 最该先查，F10 最后。三个编号空间独立。

- **D · 结构债（D1–D8）** — 设计腐化：过度设计、过度防护与吞错、晦涩、重复、脆弱、僵化、粘滞、固化。它不制造 bug，只让"改一次动一片"成为常态，或者把故障藏起来。
- **P · 后端性能债（P1–P10）** — 请求与资源被放大：循环体里逐条写库、每个请求 new 一次客户端、无退避的重试、同步阻塞占线程……单次浪费很小，乘上频率就是延迟、账单和故障放大，且功能测试全绿、上线后才显形。
- **F · 前端债（F1–F10）** — 渲染与 effect 生命周期写错：useEffect 取数/竞态/自触发循环/stale closure、RSC 边界错位、串行取数、重渲染放大、包体过大、长列表未虚拟化、只有 happy path。类型检查、构建、happy-path 测试全绿，只在连续输入和慢设备上显形。

每条都写成三段：**问题 / 检出（能在代码或指标里看到的形状）/ 修法**，D 系列另加"好设计在这个维度长什么样"。没有"应该更优雅"这类不可执行的话。

## 为什么 D 排在最前

结构债整体排在性能债前面，理由是三条结构性差异，不是频率排名：

- **结构债没有告警**。性能债会在延迟、账单、错误率上自己冒出来；结构债只在"下次改它"时收账，写的时候不拦就再也拦不住。
- **它会扩散**。一个为"可能用到"建的抽象、一个吞掉错误的 `catch`，会被后续每次改动当成范例复制；一次话痨 I/O 只脏一个函数。
- **性能债的触发条件明确**。位置表按"你要动哪一层"索引，能快速落到具体条目；结构债没有位置线索，只能靠默认顺序兜住。

D1–D4（过度设计 → 过度防护 → 晦涩 → 重复）的顺序来自一线评审里反复出现的同一批形状：为加两个 header 生成一整套鉴权、给没有消费方的值算校验和、对类型系统已保证非空的变量判空。

这是优先级判断，不是测出来的频率。P 系列单条命中的代价通常更高，命中时按档位表定级，不因为排在大号就放过。

## 两个动作

| 场景 | skill 要求 agent 做什么 |
|---|---|
| 写/改代码 | **写之前** 5 行预检（碰哪层 → 读对应的 2–3 条检出 → 会不会命中红线）；**写之后**只扫自己新增的行 |
| 审代码 | 先圈定范围并说出来 → 按位置定向读取 → 只收落得成 `file:line` 的命中 → 每条给 证据/影响/方案/改法，分 `[必修]`、`[建议]`、`[观察]` 三档 → 收尾统计，等确认再动手 |

## 为什么是 skill 而不是一个 md 清单

清单本身是参考资料，读完了 agent 仍然可能不照着做。做成 skill 多出来的是强制动作：

| 只有清单 | 这个 skill |
|---|---|
| 想起来了才查 | **动作 A**：动手前预检，写完自查 diff |
| "原则上不要这么写" | **红线表**：坏形状逐条给出替代写法，命中就必须换 |
| 通读两页，随机挑刺 | **动作 B**：先圈定范围，按位置定向读取，只查相关的 2–3 条 |
| "这个设计可能有问题" | 命中必须落到 `file:line` + 证据 + 影响 + 可执行方案 |
| 每次都报一堆低置信度发现 | 明确写了误报边界（小批量 ETL 不算 P1、边界判空不算 D2……） |
| 命中后静默放过 | 不换写法就必须写明"已知命中 P1，因为 X 本次保留" |
| 被自己说服"先跑通再说" | **借口表**：8 条常见的自我说服逐条驳回 |
| 顺手把整个文件重排了 | **判定纪律第一条**：先量改动半径，再谈反模式 |
| 审查完直接开改 | 给方案 → 等确认 → 再改 |

## 结构

这个目录是 `fskill` 包中的 `design-antipatterns` 技能入口，原仓库为 [`code-smells-skill`](https://github.com/feynmannoy/code-smells-skill)。

```
SKILL.md                      # 三张清单 + 排查优先级 + 红线表 + 动作 A/B + 借口表 + 判定纪律
references/
├── design-decay.md           # D1–D8 详情（编号即优先级）+ 反向指标 + 误报边界
├── performance.md            # P1–P10 详情（编号即优先级）+ 误报提醒
├── frontend.md               # F1–F10 详情（编号即优先级）+ 检出与误报边界
└── worked-example.md         # 四个判例：P1、D2 该报；一次性脚本、边界判空不该报
agents/openai.yaml            # 部分客户端读的展示元数据
scripts/check.sh              # 验收：编号/链接/字段一致性
README.md  LICENSE  package.json
```

`SKILL.md` 是入口，reference 按需加载——避免每次都把三页清单塞进上下文。

## 验收

改动后跑：

```bash
bash scripts/check.sh
```

它校验：frontmatter 可解析且 description ≤1024 字符、SKILL.md 引用的 reference 都存在、**SKILL.md 提到的编号与 references 里的条目一一对应**（D 系列条目必须带「反向指标」）。新增或改名条目时这是最容易漏的地方。

## 安装

```bash
pi install git:github.com/feynmannoy/fskill
```

在 Pi 中运行 `/reload` 或重启后，可用 `/skill:design-antipatterns`。

## 出处

- P 系列：Microsoft Azure Architecture Center, *Performance antipatterns* — <https://learn.microsoft.com/en-us/azure/architecture/antipatterns/>
- D 系列中七条：L. Davis (1988) 的 design smells；"design smell" 一词由 Tom Gilb 提出；Robert C. Martin 在 *Agile Software Development: Principles, Patterns, and Practices* 中将其与依赖管理联系起来。D2 Over-Protection 由对 LLM 生成代码的评审实践归纳。
- **F 系列**：Chrome *Modern Web Guidance*, [Top 10 things AI gets wrong in web dev](https://developer.chrome.com/blog/top-10-things-ai-gets-wrong-in-web-dev)（a11y / UX / 性能 / 安全四类，本体只取性能与 effect 生命周期）；Vercel Engineering, [react-best-practices](https://github.com/vercel-labs/agent-skills)（8 类 70 条，按影响排序）；React 官方文档 *You Might Not Need an Effect*、*set-state-in-effect*、*Removing Effect Dependencies*；LogRocket / ReactSquad 对 AI 生成 React 代码的缺陷复盘。
- **三套编号都按排查优先级重排过，与原文顺序不同**——引用原文献时用条目名，不要用编号。
- 全部条目文本收在 `references/` 里，skill 不依赖任何外部文件。

## 刻意不做的事

- **不收录正确性 bug、并发安全、安全漏洞、可访问性、测试质量、数据一致性**。它们各有专门工具链（测试、race detector、SAST、linter），混进来只会稀释判据：这里每一条都必须能落到"下一次改动要付多少代价"或"每单位流量放大多少成本"。前端 a11y / 安全（CSP、DOM XSS、passkey）同样不收——Chrome 的 Modern Web Guidance 已经覆盖。
- **不负责测试驱动开发流程**：测试先行的循环、接缝怎么定、测试本身的坏形状（耦合实现、同义反复、横向切片）都不在这里判断。本 skill 只审产品代码的形状。
- **不收录代码级坏味道**（长函数、参数爆炸、命名风格）。交给通用 clean-code 工具和 linter。
- **不做"改动半径"的独立条目**。它描述的是 diff 的范围而不是代码的结构，所以放在判定纪律第一条——那里才是它起作用的位置。
