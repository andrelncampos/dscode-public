# Muse Glimmer 1.5 30B on vLLM — local operations

Operational contract for serving Meta Muse Glimmer 1.5 30B (open weights) on a
self-hosted vLLM OpenAI-compatible endpoint and using it from DsCode as an
agentic coding model.

The checkpoint's model facts live in `src/common/muse-glimmer-family-definition.ts`
(family → line → version). The vLLM wire facts live in
`src/common/local-vllm-muse-glimmer-specializations.ts`; the registry
`src/common/local-vllm-model-specializations.ts` only aggregates families.
`LocalProvider` remains the single transport.

---

## 1. Facts

| Item | Value |
| --- | --- |
| Model | Muse Glimmer 1.5 30B (dense 29.6B + ~1.8B ViT-G/14, 1M context) |
| Checkpoints (vLLM) | `meta-models/Muse-Glimmer-1.5-30B` (BF16) and `meta-models/Muse-Glimmer-1.5-30B-NVFP4` (Blackwell/GB10). **INT4 does not load in vLLM**; GGUF/ExecuTorch are for other runtimes. `-assistant` / `-NVFP4-assistant` are drafter checkpoints, never primary models. Others (`INT4`, `GGUF`, `-assistant`, unknown variants) are recognised Glimmer 1.5 checkpoints WITHOUT primary-vLLM compatibility — an explicit specialization declaration never homologates them. NVFP4 is the recommended checkpoint on GB10. |
| Specialization id | `muse-glimmer-1.5-vllm` |
| Catalog id / aliases | `local-muse-glimmer-1.5`, `muse-glimmer-1.5`, `muse-glimmer-1.5-30b` |
| Native context | `1,048,576` tokens |
| Operational default | DsCode seed `262,144` tokens; **GB10 starting recommendation `131,072` tokens** (keep 128K–256K on shared small GPUs; evolve to 262,144 only after measuring the server; never default to 1M operationally) |
| Reasoning | Always on; `low` 8 · `medium` 32 · `high` 256 · `xhigh` 512 |
| Model omission default | `xhigh` |
| DsCode declared default | `high` (official coding/agentic recommendation; `xhigh` is one selection away) |
| Sampling | `temperature 1.0`, `top_p 0.95`, `top_k 64` |
| Chat format | Muse Spark Open (channels `self` / `commentary` / tool recipient / `user`, ATEM tool calls) |
| Modalities | Input text + image + video; output text. DsCode forwards **images**; video is not forwarded by the message converter yet. |
| Parallel tool calls | Supported and requested (`parallel_tool_calls: true`) whenever tools are present |
| Speculative decoding | DFlash2 drafter per checkpoint (`-assistant` repo) |
| Prefix cache / prefill | Server-side prefix caching + chunked prefill expected |
| Server contract status | `VERSION_UNVERIFIED` — no live vLLM run was executed when this integration landed |

## 2. Serve with vLLM

Use vLLM `0.36.0+nightly` (or the published image `vllm/vllm-openai:muse-glimmer-15`).
NVFP4 and vision/video need the engine patches for those releases; text on BF16
runs on released vLLM.

```bash
vllm serve meta-models/Muse-Glimmer-1.5-30B \
  --generation-config auto \
  --max-model-len 131072 \
  --tensor-parallel-size 1 \
  --gpu-memory-utilization 0.7 \
  --enable-auto-tool-choice \
  --reasoning-parser muse \
  --tool-call-parser muse \
  --max-num-seqs 8
```

### Recommended starting configuration for a GB10

Start conservative; measure before widening:

- tensor parallel = 1 (single GB10);
- context `--max-model-len 131072` initially; evolve to `262144` only after
  measuring memory/latency/TTFT on the actual server (the checkpoint's declared
  native window stays untouched);
- reasoning default `high` (DsCode default; `xhigh` stays one selection away);
- streaming enabled (DsCode always streams);
- prefix caching and chunked prefill enabled when supported by the deployed
  build (DsCode-declared cache is configuration, never a claim the server has
  it enabled — observe the server metrics before claiming it);
- `--reasoning-parser muse --tool-call-parser muse` when the build provides
  them (validate with `vllm serve --help`; `muse_glimmer` is the recipe
  spelling, `muse-glimmer` is never valid);
- low initial concurrency (`--max-num-seqs` low, e.g. 8) on a shared GB10;
- official sampling recipe only (`temperature 1.0`, `top_p 0.95`, `top_k 64`
  through `--generation-config auto`); do not apply Qwen optimization
  parameters without validation;
- speculative decoding (DFlash2 + the checkpoint's `-assistant` drafter, e.g.
  `meta-models/Muse-Glimmer-1.5-30B-NVFP4-assistant`) only when the deployed
  build's compatibility is actually proven; otherwise leave it off.
- `--generation-config auto` makes vLLM read the checkpoint's stop tokens and
  sampling defaults from `generation_config.json`.
- On an NVIDIA Blackwell / DGX Spark, serve
  `meta-models/Muse-Glimmer-1.5-30B-NVFP4`; add its `-NVFP4-assistant` drafter
  only under the proven-build condition above.
- `meta-models/Muse-Glimmer-1.5-30B-INT4` stores Meta's packed INT4 scheme for
  engine authors and **cannot be loaded by vLLM**. Use BF16 elsewhere or NVFP4
  on Blackwell/GB10. GGUF (`llama.cpp`) and ExecuTorch (`muse-inference`) are
  different runtimes, not vLLM checkpoints.
- Always use the server's OpenAI-compatible API; never hand-render the chat
  template.

### Parser name divergence (validate before plugging in)

Meta's documentation for **1.5** specifies `--reasoning-parser muse
--tool-call-parser muse`. The published vLLM recipe still names the parsers
`muse_glimmer` (underscore). In the `muse-glimmer-15` image both names exist
and implement the same ATEM format, but:

- `muse` is the parser to prefer: it keeps string arguments and multi-call
  streams intact more reliably;
- `muse` surfaces `to=commentary` notes as assistant `content`;
  released `muse_glimmer` parsers drop them;
- `muse-glimmer` (hyphen) is never a valid parser name;
- Muse Glimmer **1.0** uses `muse_glimmer` only and a different chat template.

Validate the deployed spelling with `vllm serve --help | grep -E 'muse'` and a
real structured tool-call probe before relying on the endpoint.

### Stop tokens — never stop on `<|eom|>`

Muse Glimmer 1.5 ends a finished **turn** with `<|eot|>` (or end-of-text) and an
intermediate **message** — reasoning, commentary, a tool call followed by
another call — with `<|eom|>`. The client never sends a `stop` field, and the
server must take the stop tokens from the checkpoint (`--generation-config
auto`). Stopping on `<|eom|>` cuts the turn before the tool call or the final
answer.

## 3. DsCode configuration

`/model add local` → kind `vllm` → model id `meta-models/Muse-Glimmer-1.5-30B`
(or the NVFP4 checkpoint). The draft seeds from the specialization:

- `specialization: "muse-glimmer-1.5-vllm"` (also inferred from the model id);
- `reasoning: true`, levels `low, medium, high, xhigh`;
- `multimodal: true` (image input);
- `contextWindow: 131072` for a GB10 start (the draft seeds the specialization's
  `262144` operational default; the instance and the server remain authoritative
  — set 131072 initially and evolve after measurement); `maxOutput: 65536`;
- `cache: true` recommended for this checkpoint (prefix-caching recipe) — this is
  the DECLARED setting; observed cache requires server evidence and is recorded
  separately (`cache.observed` starts `not_tested`).

Reasoning is always on: an `off` request is normalized — `none` maps to the
lowest native level (`low`) and is never sent. Both `reasoning_effort` (top
level) and `chat_template_kwargs.reasoning_effort` carry the SAME native value
so the template can never see a contradictory level.

### Optional operational settings (all optional; absent keeps the historical behavior)

In the local-model wizard (`/model-add-local`, `/model-add-vllm`) and edit flow
(`/model-local-edit <name>`) a specialized instance offers an extra **Advanced
options** step after the timeout. Enter comma-separated `key=value` pairs (Enter
keeps the current values; `default` clears a field):

| Key | Meaning | Example |
| --- | --- | --- |
| `system` | `legacy` or `preserve-late` (requires a specialization that declares support, as Glimmer 1.5 does) | `system=preserve-late` |
| `images` | `maxImagesPerPrompt` — integer >= 0 (0 blocks every image) | `images=8` |
| `trpp` | `off` disables ONLY the semantic auxiliary inference when it targets the same endpoint | `trpp=off` |
| `firstMs` | first-event timeout override (ms, 1 000-900 000; env override still wins) | `firstMs=300000` |
| `idleMs` | inactivity timeout override (ms, 1 000-900 000; env override still wins) | `idleMs=90000` |

The same fields live in `localConfig` and are validated by
`localModelConfigurationSchema`/`validateLocalModelDraft`:
`systemMessagePolicy`, `maxImagesPerPrompt`,
`disableSameEndpointSemanticTrpp`, `firstEventTimeoutMs`, `idleTimeoutMs`.

- `systemMessagePolicy` is fixed per logical session AND effective route
  (provider + instance + endpoint + effective model + specialization): the
  first use of a route in a modern session resolves that route's configuration,
  returning to a previously used route recovers its fixed policy, and a route's
  configuration change never rewrites the prefix of an active session. Legacy
  sessions without route metadata stay `legacy`; the old session-wide scalar
  migrates only with persisted route proof (otherwise `legacy` with a
  `local.system-message-policy` diagnostic).
- `preserve-late` keeps late system messages in their role/position and only
  consolidates the contiguous leading system block; legacy semantics stay the
  default and are used whenever the resolved specialization does not declare
  support (the request logs a `local.system-message-policy` warning).
- `maxImagesPerPrompt` protects both at context evaluation (one existing
  compaction recovery attempt for older images, never the active human turn)
  and again immediately before the HTTP send (deterministic pre-effect block,
  no HTTP retry).
- Image accounting adds the specialization-declared reserve (4 096 tokens per
  image for Glimmer 1.5) ONCE to the input budget when the image's individual
  visual cost is unknown. `/context` shows projected image parts, the image
  reserve and the effective input limiter (e.g. `output-reserve`).
- `disableSameEndpointSemanticTrpp` only suppresses the auxiliary LLM
  compression/web-fetch summary/search enrichment when the auxiliary client
  provably resolves to the same canonical endpoint; deterministic compression,
  raw store and `Expand` continue to work.
- `firstEventTimeoutMs` / `idleTimeoutMs` precedence: operational environment
  override (`DEEPCODE_API_FIRST_EVENT_TIMEOUT_MS` /
  `DEEPCODE_API_IDLE_TIMEOUT_MS`) > explicitly configured instance value >
  transport profile default. The total timeout remains the authority and is
  never disabled to accommodate a phase timeout.

Operational configuration for this environment (all client-side; nothing here
changes the server):

- select `medium` explicitly with `/thinking medium` (the server template's
  default is not changed automatically; DsCode's declared default stays `high`);
- `/model-doctor` shows the resolved specialization and its origin, protocol,
  context window/max output, requested reasoning level, cache declaration,
  image limit, system-message policy, auxiliary inference policy and effective
  timeouts - server-side facts the client cannot observe stay `unknown`;
- `/cache-doctor` shows the per-session cache diagnostics (tokens, ratio,
  effort, latency).

### `--served-model-name`

The following names are recognized automatically for a `vllm` instance:
`meta-models/Muse-Glimmer-1.5-30B`, `meta-models/Muse-Glimmer-1.5-30B-NVFP4`,
`local-muse-glimmer-1.5`, `Muse-Glimmer-1.5-30B`, `muse-glimmer-1.5`,
`muse-glimmer-1.5-30b` (plus absolute checkpoint paths).

Any **other** opaque served name (for example `gb10-glimmer`) is not inferred:
either use one of the names above or bind the instance explicitly with
`localConfig.specialization: "muse-glimmer-1.5-vllm"` (`/model edit` or
settings). Without that binding, DsCode falls back to the **generic vLLM**
behavior — no specialized sampling, reasoning control or reasoning replay.

## 4. Wire behavior

- Sampling body fields: only `temperature`, `top_p`, `top_k`. Fields Meta does
  not publish (`min_p`, penalties) are omitted so the server config governs.
  `top_k` is emitted at the top level of the JSON body; the OpenAI Node SDK
  serializes it verbatim (asserted against the raw HTTP body received by the
  mock server in `muse-glimmer-15-vllm-wire-e2e.test.ts`), so no `extra_body`
  wrapper is needed.
- `parallel_tool_calls: true` and `tool_choice: "auto"` whenever tools exist.
- Reasoning replay: the previous turn's reasoning round-trips in the assistant
  message's `reasoning_content` field (the template renders it back to `self`),
  scoped to specialization + endpoint + instance.
- Commentary: when the server returns commentary as `content` together with
  `tool_calls`, the content is preserved and the loop continues until a
  response without tool calls arrives.
- The provider reads the response reasoning from either `reasoning` or
  `reasoning_content` (`readVllmReasoning` checks `reasoning` first), in both
  streaming and non-streaming paths. vLLM 0.36+ moved the Glimmer output to
  `reasoning`; clients that read only `reasoning_content` silently lose it.

## 5. Operational notes (shared GB10)

- Keep the operational context at 128K–256K and compact; the model's quality
  and latency degrade above ~364K and long prefill queues hurt a shared server.
- Keep the system prompt and tool schemas stable across the team so prefix
  cache reuse is maximised; truncate huge shell logs before they enter context.
- **Keep `reasoning_effort` fixed within a session.** The official
  `chat_template.jinja` renders the date and the `Reasoning strength` line
  after the system prompt and tool catalog; changing the effort mid-session
  changes that line and forces a full prefill from there, invalidating prefix
  cache. The template also injects the server date, so a day change re-prefills
  once.
- Parallel read-only tool calls are safe; serialize writes to the same file
  through the normal permission/execution layer.
- Audio is not supported by the model.

### Status honesty

No live vLLM server was available when this integration and its consolidation
landed. Intrinsic capabilities (`low|medium|high|xhigh`, image input, parallel
tool calls) are documented model facts; parser/deployment conformance and cache
behaviour remain `VERSION_UNVERIFIED` until a real endpoint provides evidence.

## 6. Validation

- Focused tests: `npm run test:single -- --file=src/tests/muse-glimmer-15-vllm-specialization.test.ts`
  and `--file=src/tests/muse-glimmer-15-vllm-wire-e2e.test.ts`.
- On a real endpoint, run a structured tool-call check (the `/model` test flow
  or `verifyLocalToolCalling`) with `reasoning_effort: "high"` and confirm one
  structured call, then a two-call parallel probe.
- Reported live status must stay `VERSION_UNVERIFIED` until that run provides
  current proof.

## References

- Meta Model API — Muse Glimmer: https://dev.meta.ai/docs/muse-glimmer
- Recommended settings: https://dev.meta.ai/docs/muse-glimmer/settings
- Prompting guide / Muse Spark Open format: https://dev.meta.ai/docs/muse-spark-open/prompting
- Model card: https://huggingface.co/meta-models/Muse-Glimmer-1.5-30B
- vLLM recipe: https://recipes.vllm.ai/meta-models/Muse-Glimmer-1.5-30B
