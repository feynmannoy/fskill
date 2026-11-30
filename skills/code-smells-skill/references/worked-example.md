# Worked Examples

## Report: P1 Chatty I/O

A spelling practice feature should record how many attempts a review took. The preflight identifies a storage write and a high-frequency UI event, checks P1, and plans to accumulate attempts in memory until submission.

Do not persist a separate record on every incorrect keypress:

```ts
onKeyDown: async (event) => {
  if (!isCorrect(event.key)) {
    await repo.insertAttempt({ sessionId, key: event.key, at: Date.now() })
  }
}
```

**[Must fix] `src/session/typing.ts:88` — P1 Chatty I/O**

- **Evidence:** The handler calls `insertAttempt` on each incorrect keypress rather than on submission.
- **Impact:** At 20,000 incorrect keypresses per day, this creates 20,000 small transactions.
- **Fix:** Accumulate attempts in the browser and send them once with `submitReview`. Assert `expect(repo.recordReview).toHaveBeenCalledTimes(1)` at the submission seam.

## Report: D2 Over-Protection

```ts
async function loadSession(id: string): Promise<Session> {
  try {
    const session = await db.session.findById(id) // Returns a non-null Session.
    if (session == null) return createEmptySession()
    return session
  } catch (error) {
    log.debug("load failed", error)
    return createEmptySession()
  }
}
```

**[Must fix] `src/session/load.ts:12` — D2 Over-Protection**

- **Evidence:** The contract guarantees a non-null result, and the catch block converts a load failure into an empty session.
- **Impact:** Callers cannot distinguish a database outage from a new user's empty session. That can show up later as apparent data loss.
- **Fix:** Remove the redundant check. Throw `new SessionLoadError(id, { cause: error })` and let the caller present an error state.

## Do not report: Small, one-time migration

```ts
for (const row of rows) await db.insert(row)
```

A one-off offline script with about 200 rows does not necessarily need batching. If the workload is unclear, ask whether the job will run regularly rather than assuming a hot path.

## Do not report: Validation at a boundary

```ts
function parseConfig(raw: unknown): Config {
  if (typeof raw !== "object" || raw === null) throw new Error("config must be an object")
  // Validate fields and construct Config.
}
```

The input comes from outside the typed system. This layer owns the check. D2 asks whether the invariant is already guaranteed, not whether there is an `if`.
