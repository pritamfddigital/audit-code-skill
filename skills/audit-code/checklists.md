# Audit Checklists (per dimension)

Apply each dimension to every changed file where it's relevant. Skip dimensions with no surface in the diff — say so, don't pad.

## Correctness & business logic
- Does the implementation match the stated requirement/ticket — fully, not a subset?
- Every branch reachable? Every early return justified? Off-by-one on boundaries (limits, cursors, durations, indexes)?
- Does the change actually fix the bug it claims to fix — on **all** execution surfaces (e.g., both the queue worker AND the request handler that share a code path)?
- Numeric/derivation logic duplicated across files? Grep for the same formula/constant arithmetic re-derived elsewhere — divergence scenarios.
- Legacy/in-flight data: rows/jobs/clients created before this deploy — do they still flow through the new code correctly?

## Security
- All input validated at the boundary (body, query, params, headers, uploads)? Schema `.strict()` where the repo convention demands it?
- AuthN/AuthZ on every touched endpoint; per-resource ownership (IDOR); tenant isolation on every query (`userId`/`orgId` in WHERE).
- Injection: parameterized SQL only; no user input into `spawn`/`exec` args or shell strings; path traversal on filenames; SSRF on user-supplied URLs (allowlist).
- Secrets: none in code/logs/fixtures/errors; new `process.env.*` documented; no tokens/PII in logging added by the diff.
- XSS/CSRF for FE-facing changes; webhook signature verification, timing-safe compares, timestamp freshness, idempotency by eventId.

## Concurrency & race conditions
- Two invocations of the same flow at once (double-click, retry, cron + request, worker + poller): is the write CAS-guarded / locked / idempotent?
- Check-then-act gaps (read row → decide → write) without transaction or conditional UPDATE.
- Fan-out: independent awaits parallelized (`Promise.all`/`gather`); no unbounded concurrency; timeouts on every external call; cancellation propagated.
- Refund/charge/credit paths: can a race double-refund, double-charge, or mark a delivered result failed?

## Data & migrations
- Migration reversible? Reviewed as SQL, not just ORM diff? Journal/versioning consistent (monotonic timestamps, correct sequence)?
- What does the migration do to rows that DON'T match the happy-path shape (missing keys, NULLs, hand-edited rows)? Reproduce the expression logic on the edge case.
- N+1 introduced? Indexes for new WHERE/ORDER BY/JOIN columns? Unbounded lists paginated? Transactions around multi-write?

## API contracts
- Status codes correct; error envelope consistent; no raw exception messages to clients.
- Backward compatibility: old clients/bundles sending the old value mid-deploy — rejected loudly, aliased, or silently misbehaving? (Silent is the bug.)
- Response shape forward-compatible; pagination enforced; idempotency keys on retryable non-GET.

## Frontend behavior
- All states: loading / empty / error / success / partial / unauthorized.
- Effects cleaned up (listeners, timers, sockets, observers, in-flight fetch aborts); stale-closure and unmount-race checks.
- Stale/optimistic cache: does mutation invalidate what the change touched?
- a11y on new interactive elements (keyboard, labels, focus); responsive at small widths; user-facing strings not hardcoded against repo convention.

## Performance & memory
- Complexity of hot paths stated/acceptable; no accidental O(n²), no unbounded in-memory accumulation (arrays, caches without TTL+max, buffers).
- Serverless/worker sizing: does new CPU/memory-heavy work (media, crypto, compression) run on an instance actually sized for it — on EVERY surface where it can run?
- Time budgets: sum worst-case of sequential external calls + subprocess timeouts vs the function's maxDuration; what happens when killed mid-way?
- Repeated expensive work (double encode/parse/download) that could be folded; streaming vs buffering for large payloads.

## Error handling & observability
- No swallowed exceptions; errors wrapped with context; expected (4xx) vs unexpected (5xx) distinguished.
- Failure paths that touch money/state: is the compensating action (refund, rollback, status flip) itself guarded and observable?
- Structured logs with operation/userId/entityId on new business events; no new `console.*` where the repo has a logger; silent fallbacks that mask corrupt state (a `return DEFAULT` hiding bad data) get at least a warn log.

## Tests
- New logic has tests per the repo's own standards; every error branch introduced is asserted.
- Mocks only at boundaries (DB, HTTP, fs, time, child_process); no mocking the module under test's internals.
- Tests assert behavior, not implementation echoes; boundary values covered; flake sources (time, randomness, network) controlled.
- What is conspicuously NOT tested — and is that the risky part?

## Dependencies & build
- Why is each dependency bump in this PR? Needed for the change, or smuggled? Lockfile churn proportional?
- New deps: maintained, pinned, bundle impact (FE), transitive risk.
- Build/deploy config changes (vercel.json, next.config, CI): verify each key against the platform's CURRENT docs/schema — this is where stale-knowledge bugs live (settings that moved to a dashboard, deprecated keys that silently no-op).

## Maintainability & scope
- File/function size vs repo limits; single responsibility; naming honest (a function named `get*` that writes is a lie).
- Repo conventions followed (folder-by-feature, query/service layout, styling tokens) — same standard the reviewer is applying.
- Dead code, commented-out blocks, `*-new`/`*-v2` duplicate variants, premature abstraction (interface with one impl).
