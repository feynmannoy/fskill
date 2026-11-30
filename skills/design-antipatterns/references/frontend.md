# F1–F10 · 前端债

这十条回答的是「**这段 UI 代码以什么频率、向哪个资源、发多少次请求/重渲染**」，以及「编译和类型检查都过、上线才显形」的那类形状。编号即优先级：F1 最该先查，F10 最后。

它们和后端 P 系列同源：功能测试全绿、构建通过、代码 review 看不出问题，只在真实流量、慢设备、老输入上暴露。但检出的对象不同——P 看的是请求次数和连接，F 看的是渲染次数、DOM 规模、bundle 体积、以及 effect 的生命周期。

**来源**：Chrome *Modern Web Guidance* 对 AI 在 web 开发上最常犯错的评估（[Top 10 things AI gets wrong in web dev](https://developer.chrome.com/blog/top-10-things-ai-gets-wrong-in-web-dev)）、Vercel Engineering 的 [react-best-practices](https://github.com/vercel-labs/agent-skills)（8 类 70 条，按影响排序）、React 官方文档（*You Might Not Need an Effect*、*set-state-in-effect*、*Removing Effect Dependencies*），以及 LogRocket / ReactSquad 对 AI 生成 React 代码的缺陷复盘。

**刻意不做**：可访问性（键盘焦点、reduced-motion、表单 autofill）、安全（DOM XSS、CSP、passkey/WebAuthn）、CSS 命名与设计 token。它们是正确性、合规和风格，各有专门工具链；Chrome 的 Modern Web Guidance 已经覆盖。混进这张清单只会稀释「能落到下一次改动代价或每单位流量成本」这条判据。

**一个前提**：以下前四条（F1–F4）常被当成「bug」，但它们和 bug 的区别是——编译器、类型检查、Happy-path 测试全都不报，只在交互序列、并发输入、慢网络下显形。这正是要机械拦住的原因。

---

## F1 · Effect Fetching（用 effect 取数）

- **问题**：在组件里用 `useEffect` + `fetch` + 手写 `loading` / `error` / 重取，替代框架或库的取数层。缓存、去重、竞态、重试、卸载后 setState 全靠自己写，且每个组件各写一份。
- **检出**：
  - `useEffect(() => { fetch(...).then(setX) }, [...])`
  - 组件里围绕一次请求手工维护 `const [loading, setLoading]`、`const [error, setError]`
  - 同一接口在多个组件各自取一次，没有共享缓存
  - 取数逻辑散落在组件内部，没有单独的 query/hook 层
- **修法**：交给取数层（server component / route loader / SWR / TanStack Query）；至少抽成一个 hook，把 loading / error / 缓存集中在一处。
- **误报边界**：一次性初始化、非数据的副作用（订阅、DOM 测量）用 effect 是正常的；请求的是本地状态或已缓存的常量不算。

## F2 · Effect Race（取数竞态）

- **问题**：输入变化触发多次请求，晚发出的先返回、早发出的后返回，旧结果覆盖新结果。
- **检出**：
  - effect 里 `fetch` 没有 `AbortController`、请求 id 或 `ignore` 标志
  - 快速切换 tab / 连续搜索时结果错位
  - `then` 里无条件 `setState`，不检查这次响应是否还是「最新那次」
- **修法**：`AbortController` + cleanup 里 abort；或比对请求 id；或直接交给取数库（它替你处理竞态）。
- **误报边界**：请求之间确实有严格先后（后一个必须等前一个结果）时，串行是刻意的，不算竞态。

## F3 · Effect Loop（effect 自触发）

- **问题**：effect 更新了它自己依赖的状态，触发下一次渲染 → 再跑 effect → 无限请求或无限重渲染。
- **检出**：
  - effect 里 `setX`，而 `x` 或其派生值出现在依赖数组
  - effect 依赖一个每次渲染都新建的对象或函数
  - 请求 / 日志在每次渲染都发一次
- **修法**：在 render 期派生 state（不要用 effect 同步 state）；依赖只用原始值；开 lint 规则 `set-state-in-effect`、`exhaustive-deps`。
- **误报边界**：effect 里 set 的是和依赖无关的独立状态（例如错误计数器），不会形成回路，不算。

## F4 · Stale Closure（闭包捕获旧值）

- **问题**：回调、定时器、订阅在创建时捕获了那一刻的 props / state，之后一直读旧值。
- **检出**：
  - `setInterval` / 事件订阅里读 state，但依赖数组为空
  - `useCallback` 依赖漏项，导致调用方拿到旧闭包
  - 异步回调里使用创建时的局部变量，而非最新值
- **修法**：函数式 `setState`；需要最新值时用 `useRef`；订阅回调用 `useEffectEvent`；补全依赖。
- **误报边界**：确实需要「创建时快照」的场景（埋点记录初次值、一次性初始化）不算错误。

## F5 · Client/Server Misplacement（RSC 边界错位）

- **问题**：`"use client"` 标得太高，或把整个数据对象送过 RSC 边界，导致首屏 JS 和序列化成本被放大。
- **检出**：
  - `"use client"` 标在路由根 / 整个 layout
  - 纯展示、不交互的组件也标了 client
  - 把整条 DB 记录 / 整个对象图传给 client component，而实际只用两三个字段
  - client 子树里塞了大段不交互的静态内容
- **修法**：client 边界下沉到最小的交互叶节点；只传需要的字段；能用 server component 的留在 server。
- **误报边界**：整个页面本来就是交互式应用（SPA 模式）时，`"use client"` 在根是合理的。

## F6 · Render Waterfall（串行取数）

- **问题**：本可并行的请求被写成串行；或父组件取完子组件才开始取，层层叠加延迟。
- **检出**：
  - `await a(); await b();` 之间没有数据依赖
  - 组件树里父 fetch 完成后才渲染子，子再 fetch
  - API 路由 / loader 里 `for` 循环 `await`，循环体互不依赖
- **修法**：`Promise.all` 并行；Suspense + 流式渲染；把取数提到路由 loader 层。
- **误报边界**：后一个请求的入参确实来自前一个结果时，串行是必须的。

## F7 · Unnecessary Re-render（重渲染放大）

- **问题**：每次渲染新建引用，让 memo 失效，或让整棵子树无谓重渲染。
- **检出**：
  - 行内 `style={{}}` / `onClick={() => {}}` 传给 `memo` 子组件
  - Context value 每次 `{}` / `[]` 新建，订阅它的组件全部重渲染
  - effect 里 `setState`，多出一次渲染
  - 长列表里每项没有 memo，一次输入重渲染整表
- **修法**：`useMemo` / `useCallback` / `memo` 只用在 profiler 测出的热点；拆 Context 或稳定 value；派生 state 在 render 期算。
- **误报边界**：**没有测量就加 memo 是另一种债（D1）**。只有 React DevTools Profiler 显示热点时才报这条。

## F8 · Oversized Bundle（包体放大）

- **问题**：把不该进首屏的代码打进首屏，拖慢 LCP / INP。
- **检出**：
  - barrel import（`import { x } from "./index"` 把整个模块图拉进来）
  - 整库 import（`import _ from "lodash"`、`import * as`）
  - 重组件未 `dynamic()` / `React.lazy()`
  - 分析、聊天等第三方脚本在首屏同步加载
- **修法**：直接导入具体文件；按需 import；`next/dynamic` / `React.lazy`；第三方脚本 `defer` / `async` 或延后到 hydration 之后。
- **误报边界**：小工具函数从 barrel 导入没有实质影响；首屏确实需要的组件不能懒加载。

## F9 · Unvirtualized List（长列表全量渲染）

- **问题**：长列表一次性渲染全部 DOM，内存、布局、滚动成本随数据量线性涨。
- **检出**：
  - `items.map(...)` 直接渲染上千行
  - 无分页、无虚拟化、无上限
  - 长列表没有 `content-visibility: auto` + `contain-intrinsic-size`
- **修法**：虚拟化（react-window / TanStack Virtual）；分页；或 `content-visibility: auto` 让浏览器跳过屏外渲染。
- **误报边界**：列表有硬上限（< 100 项）时，全量渲染更简单，不算。

## F10 · Missing States（只有 happy path）

- **问题**：只写成功态，loading / error / empty 缺失，或没有 Error Boundary，一个子组件抛错整页白屏。
- **检出**：
  - 组件只渲染成功结果，没有 loading / error / empty 分支
  - `catch` 后 `return null`、`console.log` 或静默吞掉
  - 异步区域没有可见的失败反馈
  - 根节点 / 关键子树没有 Error Boundary
- **修法**：四态齐全（loading / error / empty / success）；关键子树加 Error Boundary；失败给用户可见反馈。
- **误报边界**：纯静态展示组件没有异步态，不算。
