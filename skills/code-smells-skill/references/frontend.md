# F1–F10: Frontend Debt

Look for extra requests, renders, DOM nodes, bundle bytes, and effect lifecycle issues that show up during sustained input or on slower networks and devices. This list does not replace accessibility, security, or correctness review.

Sources: Chrome's [Top 10 things AI gets wrong in web dev](https://developer.chrome.com/blog/top-10-things-ai-gets-wrong-in-web-dev), Vercel's [React best practices](https://github.com/vercel-labs/agent-skills), React's effect documentation, and write-ups from LogRocket and ReactSquad.

## F1 · Effect Fetching

- **Detect**: Components using `useEffect` and `fetch` with bespoke loading, error, and retry state. Other components repeat the same request without a shared cache.
- **Fix**: Use server components, route loaders, SWR, or TanStack Query. At minimum put shared data-fetching concerns in one hook.
- **False positives**: Subscriptions, DOM measurement, and one-time non-data setup are legitimate effects.

## F2 · Effect Race

- **Detect**: A response unconditionally sets state without an abort signal, request ID, or ignore flag. Rapid searches or tab changes make old responses overwrite newer ones.
- **Fix**: Abort on cleanup, compare request identity, or use a query library with appropriate race handling.
- **False positives**: Deliberate serialization is valid when requests really depend on each other's results.

## F3 · Effect Loop

- **Detect**: An effect updates state it depends on, or depends on a fresh object or function on each render. Requests or logs repeat on every render.
- **Fix**: Derive state during rendering or update it in event handlers. Use stable primitive dependencies and checks such as `set-state-in-effect` and `exhaustive-deps`.
- **False positives**: An effect can update independent state without causing a feedback loop.

## F4 · Stale Closure

- **Detect**: Timers, subscriptions, or callbacks read stale state or props because a dependency is missing. Async callbacks use a captured value when they need the latest one.
- **Fix**: Use functional updates, refs, `useEffectEvent`, or complete dependency lists as appropriate.
- **False positives**: An intentional snapshot, such as the initial value for analytics, is fine.

## F5 · Client/Server Misplacement

- **Detect**: A root route or layout is marked `"use client"`; pure presentational components join a client subtree; whole records cross the RSC boundary although only a few fields are used.
- **Fix**: Place the client boundary at the smallest interactive subtree and pass only needed fields.
- **False positives**: A genuinely interactive SPA can need a client root.

## F6 · Render Waterfall

- **Detect**: Independent `await` calls run in sequence, a child cannot fetch until its parent finishes, or a loader awaits each independent loop iteration.
- **Fix**: Parallelize with `Promise.all`, start work in route loaders, or use Suspense and streaming when useful.
- **False positives**: Keep real data dependencies sequential.

## F7 · Unnecessary Re-render

- **Detect**: Inline objects and callbacks defeat memoized children; context values change identity each render; effects schedule redundant renders; a keystroke rerenders a long list.
- **Fix**: Profile first. Stabilize hot props with memoization, split Context, or derive state during render.
- **False positives**: Memoizing without evidence can itself be D1. Report this only when profiling supports it.

## F8 · Oversized Bundle

- **Detect**: Barrel or whole-library imports, heavy components loaded eagerly, or analytics and chat scripts blocking the initial view. Check bundle size and LCP or INP.
- **Fix**: Import specific modules, use `dynamic()` or `React.lazy()`, and defer noncritical scripts.
- **False positives**: Small imports may not materially affect size, and code needed for the first view should not be deferred.

## F9 · Unvirtualized List

- **Detect**: A list maps thousands of records directly into the DOM with no pagination, virtualization, offscreen rendering control, or cap.
- **Fix**: Use a virtual list, pagination, or `content-visibility: auto` with `contain-intrinsic-size`.
- **False positives**: Rendering a bounded list of fewer than about 100 items may be simpler.

## F10 · Missing States

- **Detect**: Only success renders; `catch` silently returns `null` or only logs; an async region has no failure feedback; a rendering error blanks the page.
- **Fix**: Show loading, error, empty, and success states, and put error boundaries around critical subtrees.
- **False positives**: A static presentation component does not need async states.
