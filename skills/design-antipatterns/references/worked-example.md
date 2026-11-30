# 判例（两个该报，一个不该报）

**动作 A 的预检只需要三行**（在写「拼写错误次数」功能之前）：

```
碰的层：写库路径 + 前端事件。
已读：P1 的检出。风险：把 insert 放进 onKeyDown —— 命中红线表。
打算：按键只累计 attempts，submitReview 时一次写入；不会走循环体内单条写库。
```

---

## 判例一：该报 · P1 Chatty I/O

**错误实现**——预检就是为拦住它：

```ts
// 命中 Chatty I/O
onKeyDown: async (e) => {
  if (!isCorrect(e.key)) {
    await repo.insertAttempt({ sessionId, key: e.key, at: Date.now() })
  }
}
```

**怎么判的**（读检出 → 对形状 → 定性 → 定修法）：

1. 改动位置 = 写库路径 → 先看 P1 的检出。
2. 检出信号：「写库调用在『每次失败』的事件处理器里」——形状完全对上。
3. 定性：写入频率跟随**数据变化次数**（每次按键）而非**用户意图**（一次评分）。这就是 Chatty I/O 的本质。
4. 修法（最小改动）：浏览器累计，评分成功时一次写入并带上 `attempts`。

**审查输出长这样**（动作 B 的完整一条）：

```
[必修] src/session/typing.ts:88 — P1 Chatty I/O
证据：键盘事件里 await insertAttempt(...)，写库频率跟随按键而非提交次数
影响：每次拼错写一行；日均 2 万按键 = 2 万次小事务，写库路径成瓶颈
方案：客户端累计 attempts，submitReview 时一次写入
      改法：删掉 onKeyDown 里的 insert，改在 submitReview 里带 { attempts }；
            repo.recordReview 加期望次数断言
```

**证据行速记**（缺任何一样就不要报）：`file:line` + 形状 + 频率/量级 + 最小改法。

**断言兜底**：这种改动光看代码容易回退，用测试钉住次数：

```ts
expect(repo.recordReview).toHaveBeenCalledTimes(1)
```

---

## 判例二：该报 · D2 过度防护

```ts
async function loadSession(id: string): Promise<Session> {
  try {
    const raw = await db.session.findById(id)   // 返回 Session，签名已保证非空
    if (raw == null) return createEmptySession()          // ① 不可能分支
    return raw
  } catch (e) {
    log.debug("load failed", e)                            // ② 吞掉
    return createEmptySession()                            // ③ 伪装成功
  }
}
```

1. ① 是 D2：`findById` 的契约已经保证非 null，这一层再判空等于在内层防外层的事。
2. ②③ 是 D2 的核心：失败被改写成一个看起来正常的空会话。调用方分不清"新用户"和"数据库挂了"。
3. 后果链条：D2 → 一个"用户数据偶尔丢失"的报障，半年后在别处出现，D5（脆弱）。

**审查输出**：

```
[必修] src/session/load.ts:12 — D2 过度防护
证据：catch 里 log.debug 后 return createEmptySession()，把读取失败伪装成"空会话"
影响：DB 抖动时用户看到空数据而非错误页；线上无法区分"新用户"与"故障"，排错成本高于原始 bug
方案：删除 ①（契约已保证）；catch 改为抛出带上下文的错误，由调用方决定展示
      改法：`throw new SessionLoadError(id, { cause: e })`；页面层加一次错误态
```

---

## 判例三：不该报

```ts
// 一次性数据迁移脚本，200 行，跑完即删
for (const row of rows) await db.insert(row)
```

形状上是「循环体内单条插入」，但频率与用户意图无关、量级在几百行、离线一次性执行。**不报**。若不确定是否真一次性，问一句"这个脚本会长期跑吗"，不要直接当缺陷写进 review。

```ts
// 同样的判空，这次是边界
function parseConfig(raw: unknown): Config {
  if (typeof raw !== "object" || raw === null) throw new Error("config must be an object")
  ...
}
```

`unknown` 来自文件/网络，这一层判空/判型**就是**它的职责，属于正确做法。**D2 判的是"这一层能不能保证它非空"，不是"有没有 if"。**
