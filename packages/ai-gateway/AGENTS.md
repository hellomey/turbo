# AGENTS.md: packages/ai-gateway

Owner: `ai-gateway`. Root rules apply.

- The ONLY place that talks to OpenRouter. dependency-cruiser forbids AI SDK imports anywhere else.
- `redact()` before every request; no personal data leaves the server. Cache shareable outputs by `cacheKey`.
- Model routes come from the database (`ai` module), with fallbacks; writer and verifier tasks use different model families.
- Enforce per-user limits and the monthly budget; degrade with `AiUnavailableError` → API returns `AI_BUSY`.

## Agent and tool loops (`src/agent-guard.ts`)

Any agent or tool-calling loop MUST run through `AgentRunGuard`. Do not write a bare `while` loop around a model.

- Create one `new AgentRunGuard(limits, { signal })` per request. Defaults: 6 iterations, 12 tool calls, recursion depth 2.
- Reserve a slot first with `acquireRun(counter, subjectId, max)` and call the returned release in `finally`.
- Call `guard.beforeModelCall()` before every model call and `guard.beforeToolCall(name, args)` before every tool call.
  They throw `AgentLimitError` with a `reason` code (iteration, tool, token, cost, time, repeat, cycle, failure, cancel).
  Treat any `AgentLimitError` as the end of the run and return the written fallback (`AI_BUSY` where user-facing).
- After each call use `recordUsage({ tokens, costMicroUsd })`, then `recordSuccess()` or `recordFailure()`.
- Wrap every awaited model or tool call in `guard.race(promise, { timeoutMs })` so cancel and the wall clock are observed.
- Sub-agents use `guard.child()`. Children share the parent budget and depth, so recursion cannot reset limits.
- Retries go through `retryWithBackoff` only (hard cap 5 attempts, total time cap, retries only errors with `retryable: true`).
- Never log tool arguments or prompt text. Log `canonicalHash(...)`, reason codes and `guard.snapshot()` only.
