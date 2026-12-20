# Execution policy — AI-first, cache-first, financially independent

> **Canonical authority.** This document defines how DsCode decides to execute an
> LLM call. It supersedes older cost-optimization descriptions in README,
> settings docs, skills and templates. ADR-047 records the architectural decision.

## 1. Principle

DsCode maximizes each model's technical capability, agentic quality, effective
cache reuse and performance, within its real capabilities — **never using
financial prices as execution criteria**.

Price is human information. The runtime never selects, limits, modifies,
degrades, interrupts or reorders an execution because of tariffs, costs or a
monetary budget.

## 2. Priority order

1. Correctness and integrity.
2. Response and artifact quality.
3. Native LLM capability usage.
4. Correct context and tool continuity.
5. Maximum useful cache reuse.
6. Lower latency and no redundant processing.
7. Context, token and call efficiency.
8. Safe resilience and recovery.

Price is not part of this hierarchy.

## 3. Financial independence

### 3.1 What price may do

Prices, input/output/cache tariffs, provider-reported cost, estimated cost, cost
per request/session/model/project, usage history and reports belong to the
**human observability layer**. They are still collected, persisted and shown
(`/cost`, `/cost-plan`, `/context`, `exit-summary`, `budget.md`).

### 3.2 What price may not do

Price must never: select or replace a model/provider/upstream; order providers;
change the API or protocol; change reasoning effort; reduce the context window,
`maxTokens` or toolset; reduce required checks; change cache mode; decide
compaction; select subagents; change SDD; interrupt, degrade, apply fallback,
throttling or Batch API; or decide whether a task runs.

No operational algorithm depends on USD, tariffs, price per million tokens,
financial pressure, monetary budget or economic ranking.

### 3.2.1 Scoped exception: OpenRouter endpoint election (ADR-054)

The owner authorizes economic criteria in exactly three places: `/endpoint-measure`
planning (finalist formation), the single `/endpoint-choice` election and the
winner `/openrouter-adjust` persists. That election minimizes the **projected
effective cost** subject to proven identity, proven eligibility, representative
evidence, correct answers, reliability and operational performance/latency limits
(150% of the median total time, 150% of the median TTFT and 70% of the median
effective throughput). No weighted sum of dollars, milliseconds and tokens per
second exists, and price never compensates an incompatible endpoint, an invalid
answer or inadequate performance. Outside those three places ADR-047 applies in
full: no other operational path uses price to select, limit, degrade, reorder or
interrupt anything.

### 3.3 Unknown price

`pricingKnown = false` means only **unknown tariff**. It never means unavailable
model, forbidden execution, reduced quality, disabled cache, reduced reasoning
or mandatory fallback. `unknown != free` remains a financial-report distinction,
never an operational authorization.

### 3.4 Alerts and legacy settings

Budget alerts remain human information and never change execution. Legacy
settings (`costOptimization.*`, economic profiles) are still **read** for
compatibility, but their financial effects on the runtime are disabled. The
migration is logged (`policy.migration`) and reflected in settings text. User
values are not deleted.

## 4. Cache-first

Cache-first means preserving the largest reusable prefix **without** sacrificing
correctness, quality, privacy or isolation. It does not mean maximizing the hit
percentage at any cost.

Principles: stable prefixes stay stable; dynamic information comes after them;
history is append-only; tools keep identity, order and schema while their
capability is unchanged; compaction follows real technical need, never a tariff;
model/provider changes respect cache identity and isolation; affinity is
preserved when the route proves support; explicit cache is used only where the
provider supports it and a technical benefit is demonstrable; semantic content
is never changed to force a hit.

Useful metrics: cache read/miss tokens, reusable prefix tokens, TTFT, total
latency, useful throughput, calls per completed task and recoveries. Cache
percentages across structurally different tasks are not comparable; missing
telemetry is not zero. No automatic prewarm, keep-warm polling or artificial
traffic competes with useful execution.

## 5. Context composition

Stable-prefix order, when protocol-compatible: permanent instructions → agent
contracts → tool definitions → stable project rules → shared references →
preserved history → turn-specific information.

Unnecessary volatility (timestamps, request IDs, counters, transient
diagnostics) stays out of the stable prefix. Serialization is deterministic:
stable order, formatting, schemas and identifiers; persisted messages are not
rewritten; tool content is never normalized in a way that changes semantics.

The `memory-context` block treats `memory.maxContextChars` as a TOTAL budget,
including the fixed consultation rule: the most recent turns are included up to
the budget, older turns are elided by count and the newest turn is always
represented. When that turn alone exceeds the limit, it is projected field by
field — the request, the result and every present change, failure or pending
item keep at least an excerpt or a useful reference, with the omission declared.
Cuts are made in Unicode code points, never UTF-16 units; stored transcripts
remain complete. Elision is declared, never silent.

## 6. Per-provider strategy

Strategy derives from model + provider + endpoint + protocol + declared
capabilities + user configuration + security. There is no rigid universal
strategy and no selection by model-name substring.

- **Direct DeepSeek:** Responses when it is the effective route; automatic
  context cache; full prefixes and continuous history; no invented cache
  parameters.
- **OpenRouter:** stable session/affinity identity; explicit user
  `provider.order`; fallback for real unavailability/errors; no `sort: "price"`.
- **Gemini:** native and aggregator routes are distinct; preserve the existing
  continuation projection (`runtimeContinuation`), canonical history, tool
  calling and reasoning metadata.
- **OpenAI:** implicit prompt caching, supported breakpoints, append-only
  history, stable tools; generation differences respected.
- **Anthropic:** the `anthropic-version` header uses the same version (`2026-10-21`)
  as the Messages body and cache identity. `cache_control` on stable blocks stays
  within API limits and preserves `tool_use`, `tool_result` and thinking.
  The effective policy comes from the instance (`anthropicPromptCache`: `auto`, `explicit`, `hybrid` or `none`, with
  `5m` or `1h` TTL, and a `1h` stable head only in `hybrid` with a `5m` tail)
  and is the same for chat, continuation, SDD and local compaction. At most four
  markers; `1h` ones precede the `5m` ones; a global `cacheMode: "off"`
  prevails. A cache hit is only claimed with `usage.cache_read_input_tokens > 0`;
  native cache diagnostics (`diagnostics.previous_message_id`) is not emitted by
  this version. Cache read/write prices are information, never a criterion for
  choosing strategy, TTL, model, effort or compaction.
- **Local/vLLM:** Automatic Prefix Caching only when the instance declares it;
  loaded-model identity; session/project isolation; no presumed server
  configuration.

When the cache mechanism is unknown, DsCode neither claims compatibility nor
invents parameters.

## 7. Reasoning, context and compaction

Reasoning follows technical need, model capability and user configuration —
never price. There is no arbitrary universal cap; long reasoning is not a defect
because of its duration; truncation and no-progress repetition are diagnosed as
facts.

Tool calls are counted for observability — never as a budget. No model family
has a local tool-call ceiling: `UpdatePlan` and `stabilize-cycle` may reconcile
and persist whenever the invocation has authority, and an investigation may run
many read-only rounds before any edit. Admission and refusal belong to the
executor's real rules (permissions, cancellation, scope, execution failure) and
to effective repetition detection (ADR-048).

Compaction is technical. The automatic decision has exactly three triggers, in
this precedence:

1. **technical pressure** — the next request does not fit the effective window's
   safe budget, computed by `evaluateBudget` (the same authority as the budget
   guard). The observed provider limit wins when more restrictive; the reserve
   includes output, reasoning, tool schema and the safety margin;
2. the user's **explicit threshold** (`compactionThresholdRatio`, 0.20–0.80)
   when it is lower than the preventive limit;
3. the **85% preventive limit** of the effective window, never above the safe
   input budget.

**Between tool rounds.** A long turn may cross the user's explicit threshold
after the executor has persisted every result of a batch and before the next
request is prepared. That boundary consumes the **same diagnostic** as the
per-request guard: messages actually replayed, measured tool schemas, effective
output and reasoning reserves, observed limit and safety margin. The explicit
threshold is the **minimum** between the instance ratio applied to the effective
window and that diagnostic's safe input. Technical pressure keeps its
precedence: when the request does not fit, the boundary does not decide and the
existing guard compacts. The 85% preventive limit keeps its checkpoints. The
early attempt:

- requires an eligible range and a projection that actually reduces the context
  below the explicit limit; otherwise the normal path proceeds;
- uses the effectively eligible range AFTER active-request protection, complete
  tool batches and the summarizer pre-flight size bound;
- forecasts the next request with the SAME replay projection as the guard:
  persisted system and memory blocks, the active request with its goals and
  expansions, the tail, paired call/result messages and the request schemas
  enter once; the estimated summary is added. Resulting projection >= limit →
  no early call; the reason is recorded and the normal path proceeds;
- preserves the active human request (content, id, role, expansion and SDD
  metadata) and never compacts it; when the range collides with it, selects the
  larger eligible side and keeps the most recent results;
- preserves ids, call/result order, markers and durable evidence, and never
  splits a tool batch;
- runs at most once per candidate (history revision + eligible range); a new
  batch is a new candidate;
- is serialized with every other compaction of the session; the diagnostic is
  recomputed over the history revision the serialized decision persists;
- works with cache on and off using the same projection (the cache-off branch
  receives the request projection, never a zero basis);
- re-reads the compacted history and reprojects the request and the diagnostic
  before sending; before and after measure the same components; the cache epoch
  follows its existing derivation.

Without an explicit ratio this boundary does nothing. It never uses price, cache
hit rate or message count.

Technical pressure is computed over the **prepared request**, not over the
persisted `activeTokens` counter — which remains diagnostic only. The guard
projects the messages actually replayed:

- persisted expansion + `sddContextPack` + `sddStageFeedback`, counted once; the
  short command never stands in for the expansion;
- tool results **only when paired** with the corresponding call by the same
  converter authority; orphan results consume no budget;
- compacted and `nonReplayable` entries excluded;
- legacy dynamically rendered commands declared as `unmeasuredRenderMessages`:
  the known part is counted and the template uncertainty is recorded, never
  pretended. New commands (`/init`, `/quickstart`, `/spec-plan`, `/spec-status`,
  `/spec-stabilize` and interactive SDD) are materialized ONCE when the message
  is created, with the converter's own renderers; the persisted bytes are what
  feed budget, payload and history.

The real tool-schema size, the effective output reservation and the declared
reasoning reserve enter the same calculation. The historical 2,000-token tool
floor is used only when the real toolset cannot be measured; it is never added
twice. `agentOutputBudget` and the 50% fraction are the **default policy**; with
an explicit `maxTokens`, the reservation represents the output actually allowed
up to the real `maxOutput`. If input + requested output does not fit, the guard
reports real pressure and never silently shrinks the output. The checkpoint
stays anticipatory; before I/O the guard re-evaluates and compacts once through
the existing path.

Multimodal content is declared, not invented: text parts inside `contentParams`
are counted; images and other non-text parts are reported as **unquantified
consumption** (`multimodal-partial`), never as zero. DsCode does not convert
bytes to tokens by a universal ratio, does not call the provider to measure, and
does not block a valid request merely because its multimodal cost is unknown;
the existing safety margin remains. Over-budget notices are human diagnostics
(log and ephemeral surface) and never enter the history sent to the LLM.

The old anticipation triggers of 60% (remote) and 75% (local) were retired. No
price, cache tariff, reprocessing cost, cache hit or missing telemetry
participates. The financial compaction report is observational and never changes
the decision.

Technical-pressure compaction is mandatory and is never deferred by cache.
Context is preserved while technically safe, regardless of whether the provider
reported a cache hit. Continuity proof and `cacheEpoch` remain cache-regression
diagnostics — they are neither a trigger nor a veto for compaction.

Continuity has its own proof and is not a count:

- the previous active prefix remains byte-identical at the head of the current
  history — a history fingerprint, not `cacheEpoch`;
- same model, provider, endpoint and **observed** protocol (unknown never counts
  as equal);
- the canonical prefix hash (system/agent-contract/tools) is unchanged;
- no recognized compaction since the measurement.

`cacheEpoch` is a summary counter, not proof of immutability. Message or token
counts are not identity either.

Two token bases are never compared: the provider's prompt tokens (hit+miss,
including instructions and tools) and the local history estimate. Reported cache
read is retrospective, stays in the report and never becomes a promise of future
reuse. The checkpoint uses the SAME policy as the inner decision — including when
`compactSession()` is called without `modelRuntime`. A forced compaction the
automatic policy did not request is recorded as `manual-force`.

## 8. Model selection and routing

Automatic selection considers technical capability, tool compatibility,
demonstrated quality, window, observed latency, throughput, stability,
availability, protocol reliability, cache reuse and explicit user configuration.
Never price.

Legacy profiles: `lowest-price` (OpenRouter) is kept for reading and resolves to
the same technical set as `reliable-economy`; `sort: "price"` is not sent; the UI
marks it legacy and asks for a technical choice. SDD profiles (`economic`,
`balanced`, `quality`, `single`) are static per-stage route tables chosen
explicitly by the user; they never consult prices. `economic` is a historical
name whose route is DeepSeek V4 Pro for every stage. Explicit user model/provider
selections are preserved.

`max_price` remains readable in legacy settings and is **never** sent to
OpenRouter on any route or profile; `sort: "price"` (string or object) is stripped
by the same authority that builds the policy. Technical preferences — `order`,
`only`, `ignore`, fallbacks, `require_parameters`, quantizations,
`data_collection`, `zdr`, preferred throughput and latency — are preserved.

## 9. SDD

The policy does not change SDD semantics: `/spec-plan`, `/spec-pipe`
(Delivery-First through `implemented`), `/spec-test` (independent diagnostics),
`/spec-stabilize`, NONSTOP, KISS, frozen contracts, certification and execution
authorities remain. No financial gate exists or will be created. SDD never
reduces quality, context, reasoning, tools or checks because of price.

## 10. Settings, UI and migration

Settings and UI reflect the technical priority. Financial information is shown
as information, not as a command. Legacy settings remain recognized;
`costOptimization.mode = "active"` is observational; the migration warns once per
process. `openaiBatch` is explicit and never auto-selected for savings.

Financial accounting is observation: one ledger read per request, no duplicated
aggregation, and a financial-layer failure never interrupts execution. Batch is a
**technical** capability: authorized by its own `openaiBatch.enabled` plus
descriptor/provider eligibility, without requiring
`costOptimization.mode = "active"`.

## 11. Observability and security

Telemetry distinguishes observed, estimated and unknown data. It never records
complete prompts, private files, sensitive tool results, API keys, credentials,
private reasoning, thought signatures or external content; it uses digests and
structural measures. Causal diagnosis preserves the fingerprint/route/compaction
corrections: legitimate growth is not a rewrite, a dynamic change is not an
identical payload, an unknown route stays unknown, and no cause is invented.

## 12. Acceptance

The policy is verifiable with deterministic tests and no paid calls: financial
independence (a changed tariff does not change the plan/payload); unknown price
does not change execution; legacy economic configuration does not route by
price; multi-turn stable prefixes; stable tools; technical compaction without a
financial veto; OpenRouter profiles without `sort: "price"`; cache diagnostics
without invented causes; SDD and governance unchanged.

No cache or cost gain is claimed without real measurement. No provider is
promised a guaranteed hit. Upstream behavior remains outside DsCode's control.
