# P1–P10: Backend Performance Debt

Ask how many requests touch which resource, and how often. These patterns may pass functional tests and surface only under load or when a dependency slows down. Based on Microsoft Azure Architecture Center's *Performance antipatterns*.

## P1 · Chatty I/O

- **Detect**: Per-record I/O inside loops; writes on every keystroke or failure; repeated queries against one store; high latency and low throughput for many tiny requests. Repeated object construction or string concatenation can amplify local loop costs too.
- **Fix**: Batch writes and reads. Use joins, `IN` queries, or buffered writes; use builders or `join` for repeated string operations.
- **False positives**: A small offline one-time ETL may not benefit from batching. Do not overcorrect by fetching an entire dataset (P2).

## P2 · Extraneous Fetching

- **Detect**: `SELECT *` with mostly unused fields, unbounded list responses, entire object graphs loaded to save requests, or application filtering the database could do.
- **Fix**: Project the needed fields and rows, limit and paginate lists, and push filtering into the query.

## P3 · Improper Instantiation

- **Detect**: Clients, pools, or expensive objects are recreated per request or inside loops; open connections grow with traffic; sockets or handles leak.
- **Fix**: Reuse or inject process-level clients and connection pools where the documented lifecycle permits it.
- **False positives**: Short-lived scripts, isolated tests, or workers that genuinely require separate connections.

## P4 · Retry Storm

- **Detect**: Fixed-interval or unbounded retries, retries around whole transactions instead of idempotent operations, or an increase in traffic when the service is degraded.
- **Fix**: Use exponential backoff, jitter, and a retry budget; use idempotency keys or a circuit breaker where appropriate. Check backoff, bounds, and idempotency independently.

## P5 · Synchronous I/O

- **Detect**: Blocking database, HTTP, queue, or file I/O on the request path; `.Result`, `.Wait()`, or synchronous sleep in async code; threads rise while throughput stalls.
- **Fix**: Make the path async end to end or move the blocking work off the request path.

## P6 · No Caching

- **Detect**: The same expensive query is repeated within a request, or expensive reads and computations repeat across requests.
- **Fix**: Choose an appropriate cache layer. Include every input that affects the result, such as tenant, locale, permissions, and feature flags. Specify the invalidation policy and acceptable staleness.
- **False positives**: No cache can be safer than one you cannot invalidate correctly.

## P7 · Busy Front End

- **Detect**: Web handlers launch resource-intensive background threads or jobs using `Task.Run` or `go func`; unrelated endpoints slow down together under load.
- **Fix**: Put heavy work on a queue for a separate worker; the web tier just enqueues it.

## P8 · Busy Database

- **Detect**: Branching business logic in stored procedures or triggers, disproportionate database CPU, or scaling blocked by database computation.
- **Fix**: Move business computation to the application layer when it interferes with the database's storage and query workload.

## P9 · Noisy Neighbor

- **Detect**: A spike from one tenant increases others' latency; resource use clusters around a small number of tenants or keys.
- **Fix**: Use tenant isolation, dedicated pools or shards, quotas, or rate limits.

## P10 · Monolithic Persistence

- **Detect**: Hot and cold data share one table, logs or large objects crowd transactional storage, or an index for one workload hurts another's writes.
- **Fix**: Separate storage by access pattern when workloads conflict: transactional, analytical, object, search, or queue.

A later entry is not necessarily less severe. Unbounded retries and blocking I/O can cost more than any single structural finding.
