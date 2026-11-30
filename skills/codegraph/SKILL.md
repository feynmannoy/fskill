---
name: codegraph
description: Use CodeGraph to trace symbols, call paths, change impact, and affected tests.
---

# CodeGraph · 结构检索

`codegraph` 是本地离线的代码知识图谱。索引建好后，一条命令返回符号、源码和调用链，不用逐文件爬。通过 `bash` 工具调用。

## 什么时候用它

问题**关于结构**才用：谁调用 X、改 X 会崩什么、这功能端到端走哪、哪些测试覆盖这些改动。这类问题用 `grep` 会漏——同名重载、接口实现、动态 dispatch、跨文件链路都搜不到。

## 红线：这些情况不要用

| 情况 | 改用 |
|---|---|
| 改动只碰一个**已知路径**的文件 | `read` 直接读 |
| 搜字符串、日志、配置值、文档、非代码文件 | `rg` |
| 仓库没有 `.codegraph/` 且是**小仓库**（几十个文件） | `rg` + `read`，别为它建索引 |
| 问「这行代码怎么写」这类知识问题 | 不需要检索 |
| 只是想知道目录长什么样 | `ls`，不要为了看树去建索引 |

**一个动作对一个问法**：问「谁调用 X」却跑 `rg "X("` 是漏报的典型来源，该用 `callers`。

## 失败回退纪律

- 报错 / 提示 "no index"：先 `codegraph init`，**一次**。还不成就退回 `rg`/`read`。
- 大重构后可能过期：`codegraph sync`，**一次**。不要反复重试，不要把同一个失败命令跑两遍。
- 退回文本检索后，需要报告：「索引不可用，用文本搜索近似」。

## 命令表（唯一事实源）

| 问题 | 命令 |
|---|---|
| 端到端怎么走 | `codegraph explore "X"` |
| 为任务建上下文 | `codegraph context "任务描述" --format markdown` |
| 按名找符号 | `codegraph query "<name>"` |
| 一个符号的源码 + 上下游 | `codegraph node "<name>"` |
| 谁调用 X | `codegraph callers "<symbol>"` |
| X 调用谁 | `codegraph callees "<symbol>"` |
| 改 X 影响什么 | `codegraph impact "<symbol>" -d 3` |
| 哪些测试受影响 | `codegraph affected <file1> <file2>` |
| 目录结构 | `codegraph files` |

通用开关：`-l/--limit` 限条数、`--no-code` 只要结构不要源码、`-j/--json` 机器可读。`-f <file>` 消歧同名符号。`-d` 是 `impact` 的遍历深度。

## 结论引用纪律

- 用 `callers` / `impact` / `affected` 下的断言，必须带 `file:line` 或符号名，让人能复核。
- `explore` / `context` 产出很长，只引用**和决策相关的那几段**，不要把整段输出抄进回复。
- 用 `impact` 定出「改动半径」后，只改半径内的行；半径外的顺手清理另开改动，不要混进本次 diff。

## 用法要点

- 优先一次 `explore` / `context`，而不是多次 `read` / `grep`——这是它存在的意义。
- 输出太长：`| grep`、加 `-l`、或 `--no-code`。
- 只在 CLI 层用。**不要**跑 `codegraph install` 或配置 MCP server，除非用户明确要求。

## 前置条件

- 索引：`codegraph init`（创建 `.codegraph/`）。默认自动同步；怀疑过期跑 `codegraph sync`（重建用 `codegraph index`）。`.codegraph/` 是本地产物，通常加进项目 `.gitignore`（团队要共享索引时除外）。
- 状态：`codegraph status` 看索引统计和是否最新。
- 所有命令作用于当前工作目录，`-p <path>` 指向别的项目。
