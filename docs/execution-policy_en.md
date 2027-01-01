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
winner `/openrouter-adjust` persists. That election maximizes the **cost-benefit
score** (a fixed weighted geometric mean with fixed references of 0.01 USD per
million input tokens, 100 tok/s and 1 s; only the named weight profile varies:
`balanced` — the default — cost 60%, speed 35%, latency 5%; `power` cost 35%,
speed 55%, latency 10%; `economic` cost 80%, speed 19%, latency 1%)
subject to proven identity, proven eligibility, representative evidence, correct
answers, reliability and operational limits (70% of the median throughput and
24h availability of at least 99%; official latency is not eliminatory — it is
weighted by the active profile and used as a tie-break). The score never
compensates an incompatible endpoint, an invalid answer or inadequate
performance, and it applies nowhere else. Outside those
three places ADR-047 applies in full: no other operational path uses price to
select, limit, degrade, reorder or interrupt anything.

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

Compaction is technical. The decision uses a single measurement authority
per session, revision and route: $L$ is the effective total window (a more
restrictive observed provider limit wins); $I$ is the safe input ceiling
(`allowedInputTokens`, the minimum of any declared real input cap and $L$ minus
the effective reserves for output, protocol-appropriate reasoning, measured tool
schemas and safety margin); the threshold is
$T = \min(\lfloor 0.85L \rfloor, 250\,000, I)$ without an explicit ratio and
$T = \min(\lfloor 0.85L \rfloor, \text{explicit ratio} \times L, I)$ with one; the
post-compaction target is $A = \min(\lfloor 0.8T \rfloor, I)$, or 150,000 when the
250,000 ceiling is the binding limit (bounded by a
proven irreducible floor). The three automatic triggers keep their precedence:

1. **technical pressure** — the prepared request does not fit $I$;
2. the user's **explicit threshold** (`compactionThresholdRatio`, 0.20–0.80);
3. the **preventive limit**: 85% of the effective window or 250,000 tokens,
   whichever is lower, never above $I$. An explicit ratio replaces the ceiling.

A useful partial reduction is progress under **any** reason, including an
explicit one: after every commit the projection is re-evaluated and coordination
continues while estimated input is at or above $T$ and useful units remain, up
to target $A$ or a finite limit derived from the volume to reduce. There is no
fixed attempt count; the same revision/route/cut is never repeated and below $T$
the prefix is not rewritten. The episode ceiling is derived from volume and real
compactor capacity and bounded by a documented safety cap. An explicit ratio
never vetoes partial reduction; price, cache hit rate, message count or tool-call
count never decide compaction.

**Old results before the summary.** On reaching $T$, the session first replaces
old read-only tool results (files, searches and web pages) with a short
reference, all in one commit. The latest batch is never included, because the
model has not seen it yet. If that alone reaches $A$, no summary call is made; if
not, nothing is replaced and the normal summary runs over the untouched history.
The original content stays in the session record (ADR-064).

**Unit planning.** The planner measures indivisible replay units with the same
projection as the guard: active human request, protected instructions,
structural markers, complete `assistant + tool results` batches paired by the
converter authority, replies, summaries and non-replayable messages. An isolated
tool result is never estimated as if its call did not exist; the five-message
minimum does not exist — one large old message is already a candidate. Active
summaries participate in consolidation and are excluded from replay in the same
commit; history before a summary never becomes eternally ineligible. The planner
prefers the largest useful reduction, preserves the recent work tail while the
result stays below the hard technical ceiling, and includes that tail only when
it itself occupies the window. It never compacts the active human request,
pending batch, open authorization, partial stream or incomplete/non-replayable
message.

**Effective capacity and progressive compaction.** The compaction model comes
from the authorized `compaction` operation in the matrix and its hydrated
capabilities; an absent/revoked route preserves the originals and never
authorizes using the owner by improvisation. Every summarizer call receives an
explicit output cap (`maxTokens`) and an input budget derived from the real
compactor window; the 40% limit is a per-call budget, not a veto over the slice.
When the selected history does not fit one call, its representation is split
into fragments referencing the original, summarized and hierarchically
aggregated; batches remain atomic in replay, only the representation is sliced.
A context rejection from the compactor itself shrinks the slice and retries;
commit happens only after a complete, validated representation. The summarizer
prompt includes materialized expansion text, SDD segments, original IDs,
confirmed effects, pending errors and the output budget; it never includes
credentials, private reasoning, signatures or opaque continuation blocks.

**Summary, validation and transaction.** A summary is accepted only with proven
termination, non-empty content and a positive real reduction computed with the
ACTUAL summary by the owner's projection; an empty, truncated, invalid, equal or
larger summary never authorizes discard. The `SessionStore` transaction verifies
range IDs/order/digests, protected facts, complete-history digest and row count,
inserts/replaces the summary and marks originals and consolidated summaries in
the same commit; cancellation or divergence leaves the previous active history
intact. The same commit invalidates, without deleting, continuation envelopes
(OpenAI/Responses, DeepSeek/Meta and Anthropic) of retained turns so an old
chain cannot reintroduce archived history. Results distinguish
below-threshold, partial-reduction, target-reached, irreducible-floor,
no-candidate, compactor-failure, divergence and cancellation.

**Saturation recovery.** Context rejection confirmed by a structured provider
code/field, declared total/input limit or specific finish reason
(`model_context_window_exceeded` and equivalents) is classified separately
from `max_tokens`, quota, schema, rate limit or authentication. Before generic
retry, the session compacts on the SAME route and resends a demonstrably smaller
request without re-executing tools. Learned limits are scoped by
model/instance/provider/protocol/endpoint (secret-free) and do not contaminate
other routes; when the provider gives no number, the rejection proves the
projection failed and a bounded conservative session+route calibration shrinks
the next attempt without fabricating an observed limit. A request that does not
fit is never sent; an irreducible floor (active request, instructions and
schemas larger than $I$) stops recoverably, preserves the work and explains how
to reduce the input or configure the compactor — never recommending `/clear`
as routine treatment. Native compaction supported by the protocol is used only
with proof of effective reduction and is never forwarded to another provider;
locally compacted history is not reintroduced through an opaque chain.

**UX and observability.** One snapshot per session/revision/route feeds TUI and
`/context`: effective window, estimated or measured effective input, unclamped
percentage, safe ceiling, reserves, margin, threshold, target, coverage,
before/after and last compaction state. The TUI keeps one simple line (prefixed
with `~` when it is a local projection) and signals an action when needed;
detail lives in `/context`. Starting compaction emits discreet feedback
"Compacting context to continue…"; completion reports the reduction and automatic
continuation. Structured logs carry session/execution/request, purpose,
limits/provenance, selection, fragment/slice, compactor capacity, before/after,
progress, result and error class, without prompts or secrets.

**Declared limitations.** The local projection is fast (0.3 token/non-CJK character, 0.6 CJK) and records
non-text multimodal parts and unmeasured legacy renders as diagnostic facts,
without converting bytes to tokens by an arbitrary ratio; it is not an exact
tokenizer guarantee for every provider. Observed limits and calibration are per
route; changing route/configuration invalidates the old fact. A provider without
an authorized counting API is not called only to measure; real usage from the
same route calibrates diagnostics and never reduces margin from one sample. Real
provider homologation of a long session with effective compaction is a separate
step and must be recorded as such when not executed.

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
