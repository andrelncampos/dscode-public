# Qwen on vLLM — local operations (Qwen 3.8 27B · Qwen 4 35B-A3B)

Operational contract for serving Qwen checkpoints on a self-hosted vLLM endpoint
and using them from DsCode as agentic coding models.

Two checkpoints are specialized today, each with its OWN wire vocabulary:

| Checkpoint     | Specialization id    | Wire levels        | Thinking off            |
| -------------- | -------------------- | ------------------ | ----------------------- |
| Qwen 3.8 27B   | `qwen3.8-27b-vllm`   | low, medium, xhigh | `enable_thinking=false` |
| Qwen 4 35B-A3B | `qwen4-35b-a3b-vllm` | low, high, xhigh   | native effort `off`     |

Qwen 3.8 is documented in sections 1–10, Qwen 4 in sections 11–13, and the
comparative benchmark protocol in section 14.

DsCode does **not** create a provider per model. `LocalProvider` remains the
transport; the checkpoint's semantics live in one registry
(`src/common/local-vllm-model-specializations.ts`), and one conformance runner
verifies whichever checkpoint was selected.

---

## 1. Productive profile — Qwen 3.8 27B

| Item                    | Value                                                                                                  |
| ----------------------- | ------------------------------------------------------------------------------------------------------ |
| Model                   | Qwen 3.8 27B (`Qwen/Qwen3.8-27B`, `-FP8`, `nvidia/…-NVFP4`, `local-qwen3.8-27b`)                       |
| Runtime                 | vLLM, OpenAI-compatible `/v1`                                                                          |
| Specialization id       | `qwen3.8-27b-vllm`                                                                                     |
| Context                 | `262144` native (no YaRN)                                                                              |
| Output budget           | `65536` default, up to what the instance declares                                                      |
| Reasoning               | wire levels `low`, `medium`, `xhigh`; default `xhigh`                                                  |
| Thinking                | enabled                                                                                                |
| Preserve thinking       | enabled (`chat_template_kwargs.preserve_thinking`)                                                     |
| Sampling (thinking)     | temperature `1.0`, top_p `0.95`, top_k `20`, min_p `0`, presence_penalty `0`, repetition_penalty `1`   |
| Sampling (non-thinking) | temperature `0.7`, top_p `0.80`, top_k `20`, min_p `0`, presence_penalty `1.5`, repetition_penalty `1` |
| Tools                   | `tool_choice: "auto"`, `parallel_tool_calls: true`                                                     |
| Prefix cache            | enabled on the server                                                                                  |
| KV cache                | FP8                                                                                                    |
| MTP                     | enabled (speculative decoding)                                                                         |
| Multimodal              | per instance, never inferred from the family                                                           |
| YaRN                    | disabled by default                                                                                    |
| DFlash2 / DSpark        | experimental, not default                                                                              |

## 2. Recommended server startup

Candidate baseline for a GB10 / DGX Spark class machine with the NVFP4 checkpoint. These flags are starting points, not measurements or a validated deployment:

```bash
vllm serve nvidia/Qwen3.8-27B-NVFP4 \
  --tensor-parallel-size 1 \
  --max-model-len 262144 \
  --kv-cache-dtype fp8 \
  --gpu-memory-utilization 0.7 \
  --max-num-seqs 8 \
  --max-num-batched-tokens 8192 \
  --enable-chunked-prefill \
  --async-scheduling \
  --enable-prefix-caching \
  --load-format fastsafetensors \
  --reasoning-parser qwen3 \
  --enable-auto-tool-choice \
  --tool-call-parser qwen3_coder \
  --speculative-config '{"method":"mtp","num_speculative_tokens":5}'
```

Adjust on different hardware:

- `--gpu-memory-utilization`, `--max-num-seqs`, `--max-num-batched-tokens`
  depend on VRAM and concurrent users. Start conservative and measure.
- Compare MTP off, `3` and `5` on the same tasks. Prefer the run that completes
  correct tasks sooner, not the one with the fastest decode alone.
- `--max-model-len` must match the context the client declares. DsCode never
  enables YaRN on the server for you.

`--language-model-only` (text-only deployment) is supported: declare
`multimodal: false` on the DsCode instance.

## 3. Version contract

Record the deployed tuple in your operations log. The runner reads `/version`
when exposed (`VERSION_UNVERIFIED` otherwise) and `/v1/models` for announced
context. A version string alone does not validate a deployment. Record the
remaining values from the actual server configuration, including checkpoint
revision:

| Field                  | Value                                                  |
| ---------------------- | ------------------------------------------------------ |
| vLLM version validated | `VERSION_UNVERIFIED`                                   |
| Model checkpoint       | `Qwen/Qwen3.8-27B`                                     |
| Quantization           | per checkpoint (`FP8`, `NVFP4`, …)                     |
| Reasoning parser       | `qwen3`                                                |
| Tool-call parser       | `qwen3_coder`                                          |
| Speculative config     | disabled / `mtp` with 3 or 5 (record the actual value) |
| Context length         | `262144`                                               |
| KV cache dtype         | `fp8`                                                  |

The machine-readable twin lives in `QWEN38_VLLM_SERVER_CONTRACT`
(`src/common/local-vllm-model-specializations.ts`).

## 4. Context profiles

| Profile  | Window    | When                                                          |
| -------- | --------- | ------------------------------------------------------------- |
| `normal` | `262144`  | Default. Native window, no YaRN.                              |
| `long`   | `524288`  | Only if the server was started with a longer window and YaRN. |
| `ultra`  | `1000000` | Only for an explicitly configured deployment.                 |

These are model profiles, not observed server limits. Declare the actual
instance window (see section 10); DsCode never enables YaRN per request.

## 5. Configuring the instance in DsCode

`/model add local` → kind `vllm` → model id `Qwen/Qwen3.8-27B`. Entering the
model id seeds:

- `contextWindow` `262144`
- `maxOutput` `65536`
- reasoning dial `low, medium, xhigh`
- `specialization: "qwen3.8-27b-vllm"`

The exact served alias `Qwen3.8-27B` also resolves automatically for vLLM,
including on existing registrations. When reasoning is enabled and no level list
was declared, `/model` and `/thinking` offer `low`, `medium`, and `xhigh` without
editing the registration. The server still receives the exact configured `modelId`.
For an id the registry does not know, declare the specialization explicitly in
`.dscode/settings.json`:

```json
{
  "modelInstances": {
    "qwen-prod": {
      "name": "Qwen 3.8 27B (GB10)",
      "modelId": "spark-agentic",
      "provider": "local",
      "apiKey": "local",
      "apiKeyEncrypted": false,
      "baseURL": "http://gpu-box.internal:8000/v1",
      "priority": 1,
      "capabilities": { "contextWindow": 262144, "maxOutput": 65536, "source": "manual" },
      "localConfig": {
        "kind": "vllm",
        "specialization": "qwen3.8-27b-vllm",
        "multimodal": false,
        "tools": true,
        "reasoning": true,
        "reasoningEfforts": ["low", "medium", "xhigh"],
        "cache": true,
        "timeoutMs": 600000,
        "health": "untested"
      }
    }
  }
}
```

Use the exact `--served-model-name` as `modelId`, even if it contains no Qwen
substring. An explicit `maxTokens` takes precedence over the default, within
the effective instance output and context budgets. The catalog and
specialization both default to 65,536 output tokens. If a lower window observed
from vLLM makes the explicit output reservation impossible, that request uses
the regular output reservation on subsequent requests. The numeric limit is
learned in memory from an explicit server rejection and scoped to the registered
instance and endpoint. Renaming the instance preserves it; changing the endpoint
or registration does not reuse it. The saved configuration is not rewritten.

## 6. Wire contract — Qwen 3.8 27B

Per request, in thinking mode:

```json
{
  "model": "Qwen/Qwen3.8-27B",
  "messages": ["…"],
  "tools": ["…"],
  "tool_choice": "auto",
  "parallel_tool_calls": true,
  "reasoning_effort": "xhigh",
  "chat_template_kwargs": { "enable_thinking": true, "preserve_thinking": true, "reasoning_effort": "xhigh" },
  "temperature": 1.0,
  "top_p": 0.95,
  "top_k": 20,
  "min_p": 0.0,
  "presence_penalty": 0.0,
  "repetition_penalty": 1.0,
  "stream": true,
  "stream_options": { "include_usage": true },
  "max_tokens": 65536
}
```

All fields are **top-level**. `extra_body` is a Python SDK argument, not an HTTP
nesting: the Node OpenAI client serializes the params object verbatim, so a
nested `extra_body` key is accepted-and-ignored by vLLM. The specialization never
emits it.

`high` and `max` are never sent to this checkpoint: `high`/`deep`/`max` map to
`xhigh`, `medium`/`balanced` to `medium`, `low`/`fast`/`minimal` to `low`.

The effort is sent at the body and template levels. When thinking is off,
`enable_thinking` is false, effort is omitted, and `preserve_thinking` stays true.

The provider reads `reasoning` or `reasoning_content` without duplicating output.
Replay sends both spellings, only when `meta.reasoningOrigin` matches the provider,
exact served alias, registered instance key and endpoint. Older unscoped blobs
and reasoning from a different deployment are kept locally but not replayed to
the specialization. Switching away from the local deployment retains visible
assistant text and tool history, but does not forward scoped reasoning.
Re-register under a new instance key when repointing the same
endpoint and alias to an incompatible checkpoint; that change is not visible
on the wire.

## 7. Conformance verification

The client does not re-implement the server's parsers. It verifies them
functionally:

```bash
DSCODE_QWEN38_ENDPOINT=http://localhost:8000/v1 \
DSCODE_QWEN38_MODEL=Qwen/Qwen3.8-27B \
npx tsx scripts/qwen38-vllm-conformance.mts
```

Checks A–Q cover exact answers, rendered effort controls, structured tools,
reasoning replay, SSE integrity, cold/warm cache, 20 tool loops with validated
results, server-announced context, and client cancellation/retry. Fixture tools
never inspect or modify files. The report classifies the endpoint:

| Verdict        | Meaning                                                                                    |
| -------------- | ------------------------------------------------------------------------------------------ |
| `inconclusive` | At least one check was skipped or unproven, and none failed.                               |
| `verified`     | Every check ran and passed.                                                                |
| `degraded`     | A non-essential check failed; any unproven checks remain visible.                          |
| `incompatible` | An essential check failed (wire, parser or tooling). Do not use it as an agentic endpoint. |

Exit code `1` means `incompatible`; `2` means the runner could not execute.
Exit `0` alone does **not** certify: require the `verified` verdict for approval.
Inspect failed and inconclusive checks before attributing a cause.

## 8. Observability

Specialized requests log one structured line:

```
local.vllm.specialization requestId=… model=Qwen/Qwen3.8-27B specialization=qwen3.8-27b-vllm
  thinking=true reasoning_effort=xhigh preserve_thinking=true parallel_tool_calls=true max_tokens=65536
```

Token usage, cache hits and latency continue on the existing telemetry.

## 9. Known limitation — generic vLLM

Generic vLLM endpoints (any model that is not a supported specialization) keep
the previous `extra_body` envelope and the Qwen-3-era `temperature 0.6` patch,
unchanged by this work. That envelope is ignored by vLLM, so `chat_template_kwargs`
and `reasoning_effort` do not reach the server on the generic path. This was left
untouched on purpose: changing it would alter the wire of every existing local
vLLM deployment. Declaring a specialization is the supported way to get the
correct body-level wire.

## 10. Instance capabilities and verification (2026-10-26)

### Checkpoint identification

The specialization resolves from explicit configuration first, then from a
closed set of known identities:

- `Qwen/Qwen3.8-27B`, `Qwen/Qwen3.8-27B-FP8`, `nvidia/Qwen3.8-27B-NVFP4`,
  `local-qwen3.8-27b`, and their supported quantization suffixes;
- the exact bare served alias `Qwen3.8-27B` on registrations with `kind=vllm`;
- **absolute local paths whose final segment is the checkpoint**, e.g.
  `/opt/models/Qwen3.8-27B-NVFP4` or `C:\models\Qwen3.8-27B-NVFP4`.

Absolute paths are matched case-insensitively on the final segment only. Bare
ids remain case-sensitive, so the OpenRouter slug `qwen/qwen3.8-27b`, other
families (`Qwen3.5-…`), remote URLs and nested directories never activate the
specialization. The specialization never rewrites the model id sent to the
server, and it only applies to `kind=vllm`.

### Tool calling is verified, not presumed

Connectivity (`health=verified`) means the endpoint answered. Model identity is
reported separately and remains inconclusive without proof. Neither proves agentic
compatibility. On registration, the
wizard can run a functional probe: one controlled non-stream request offering a
fictitious `ds_probe_echo` tool and asking the model to call it.

- Approval requires a complete assistant response ending in `tool_calls`,
  with the expected function and JSON arguments. Text that merely looks like
  a call and truncated responses cannot prove the capability.
- The specialized probe uses `tool_choice: "auto"`, the same parser path as
  production. A forced call can succeed through constrained decoding even
  when the automatic parser does not work. A missing call under `auto` is
  **inconclusive**. The probe uses the tested instance's effective thinking
  preference, effort and temperature, not the active instance's preference.
- Local requests and probes do not follow HTTP redirects. Configure the final
  endpoint URL so the request and its evidence stay bound to that deployment.
- EVERY returned call is validated against the fictitious tool contract: function
  type, exact name, non-empty unique `tool_call_id`, valid JSON and a string
  `message` with no extra properties. A single malformed call rejects the
  response — it never approves the capability. Parallelism additionally requires
  EXACTLY two distinct calls carrying the requested `one`/`two` messages; one
  call, three calls or wrong messages leave basic tool calling verified and
  parallelism inconclusive.
- Tool HTTP failures are classified by demonstrated cause: 401/403, 429, 5xx and
  ambiguous 400/422 stay **inconclusive**; only an explicit rejection of the
  tool parameter (body naming it plus a rejection keyword) is **failed**.
- When `tools` is requested and the probe fails, nothing is saved; the wizard
  reports `failed` or `inconclusive` and the user may still save explicitly with
  `s` (without a false approval).
- For a new Qwen/vLLM instance, a successful basic probe enables `tools=true`.
- Existing instances are never modified automatically.
- Parallel support is reported only when two structured calls return.

### Native vs operational context

The checkpoint's native window (262,144) is a suggestion. vLLM may be started
with a smaller window, announced as `max_model_len` on `GET /v1/models`. On
**creation and edit**, an explicit test action reconciles the effective context:
it is clamped **downward** to the announced value (a smaller manual value is
preserved and is never raised), and `max_output` is clamped to the same ceiling.
Metadata is matched to the EXACT model id; an absolute checkpoint path may match
the server's final path segment only when that alias is unambiguous (two
ambiguous entries are rejected as unknown). A missing id never inherits another
model's window, and the first listed model is never used as a fallback. When the server does not announce it, the manually declared
window is preserved and reported as **unverified** — never presented as
server-validated.

When the requested id is an absolute path and only its final segment is listed,
availability is NOT inferred from the alias: the client sends one controlled
request with the EXACT identifier it would use in production. Only a USABLE
Chat Completions response proves the identifier: a choice with an assistant
message carrying non-empty text (or structurally valid content parts), a
structurally valid function tool call (id, type, name and JSON arguments), or
non-empty reasoning content. An HTTP 200 with `choices: []`, an empty message,
`content:[null]`, `tool_calls:[{}]` or a wrong role is inconclusive. The id is
never rewritten and alias-derived metadata is used only after that proof.

### Prefix caching

The generic local profile remains `prefixCache=none`. A vLLM instance created
with `cache=true` declares Automatic Prefix Caching and may use `cacheMode`
`aware`/`strict`. `cacheMode=off` is always preserved. Ollama, generic
OpenAI-compatible endpoints and every remote provider keep their previous
behavior. This is a **declaration**, not a server-side proof; no financial
savings are inferred for self-hosted servers.

### Multimodal authority

Images are forwarded only when the selected local instance declares
`multimodal=true`. The converter receives that instance-level override; a
checkpoint name containing “vision” is not evidence. When an image is dropped,
the provider logs `local.multimodal.rejected` with the reason. System-role
image restrictions and remote provider behavior are unchanged.

### Sampling precedence

The specialized recipe remains the reference: thinking `temperature 1.0`,
non-thinking `0.7`, plus `top_p`, `top_k`, `min_p`, `presence_penalty` and
`repetition_penalty`. The global `temperature` setting never replaces the
recipe. Only an explicit per-instance `temperature` (0–2, offered in the edit
flow) overrides it. Generic local models and remote providers keep the previous
precedence.

### Diagnostics and conformance

Functional evidence is persisted per instance in `localConfig.conformance`
(optional, retrocompatible): the instant, the exact model id and endpoint, and
one state per capability — **verified / failed / inconclusive / not_tested** —
for tool calling, parallel tools, streaming tools, model identity and the
detected context limit. `health` remains connectivity only; cache and multimodal
stay **declared** unless a functional check proves them. Evidence is dropped
or reset **per capability** when a parameter that its check actually used
changes, so an old result is never reused for a different configuration:
server identity (model id + endpoint) governs the announced context; tool
evidence additionally depends on specialization, reasoning/thinking, declared
efforts, effective effort, temperature and the tools flag. Changing only the
display name preserves evidence. A record written by an older version without
signatures is treated as unproven for the current configuration; the instance
configuration itself is never touched. No prompt, token or secret is stored,
and nothing is tested automatically at load time.

Conformance outcomes are `PASS` (behavior proven), `FAIL` (incompatible behavior
proven), `INCONCLUSIVE` (the protocol returned too little evidence) and `SKIP`.
Checks B–E use the server's optional Chat Completions `/render` route and
`/detokenize` when the renderer returns token IDs. For Qwen 3.8 the official
template adds distinct instructions for `low` and `xhigh`; `medium` is that
checkpoint's neutral control. The runner also checks an exact arithmetic answer
and records metrics at a fixed seed. Neither HTTP 200 nor reasoning-token counts
prove internal reasoning intensity. Missing rendered evidence remains
inconclusive. For Qwen 3.8, thinking `off` is proven by the pre-closed template
block and a clean exact response; Qwen 4 proves it through its own `off` marker
(section 13).

Check J requires an exact tool continuation and a marker from the prior
reasoning in the rendered history. Check O additionally verifies that each of
20 exact answers uses the current and preceding fixture outputs, with real
assistant reasoning replayed on the wire before each tool result. Neither
proves hidden model state. Check Q proves client abort after output and a clean
retry of unchanged input; it does not prove GPU work stopped on the server.

The tool chain check requires a real structured first call with unique ids, the
result sent back for **every** pending call with its own `tool_call_id`, and a
second structured call for the expected tool. Tool names, JSON validity,
required arguments, their TYPES and nested values are validated against the
tool's own JSON Schema (strings/enums, integers, booleans, arrays and nested
required objects); id reuse and textual descriptions never count. Ordering of
parallel calls is irrelevant.

The battery checks use the same validator with EXPLICIT expected values:
`read_file(path="package.json")`, `search_code(pattern="scripts")` and the full
literal `explain_plan` payload. A structurally valid call with different values
does not pass. The streaming check reconstructs calls from SSE fragments by
`index`/id, concatenates argument fragments, and validates the final JSON and
values; an incomplete or interrupted stream never passes. The reasoning
terminator check requires the literal `a</think>b` and `x</think>y` values.

Streaming also requires protocol integrity: `[DONE]` or an INTEGRAL finish
reason (`tool_calls`/`stop`). `length`, `content_filter`, unknown reasons and a
stream with no terminal signal are inconclusive; data after `[DONE]`, data after
a finish reason, multiple distinct reasons, or a malformed `data:` frame —
invalid JSON or a structurally incompatible envelope — are failures. Fragments
must keep a consistent `index`/`tool_call_id`/`type`/`name`,
and contradictory metadata never produces approval.

The functional tool probe reproduces the instance's effective parameters:
specialization recipe, thinking mode, the effective reasoning effort, and an
explicit per-instance temperature when configured (otherwise the recipe). The
application of those parameters is recorded non-sensitively in the conformance
record.

### Controlled GB10 comparison (operator only)

Run section 7 on the existing deployment with `DSCODE_QWEN38_EFFORT=medium`,
then `xhigh` (default); this chooses the effort for the 20-loop workload, not
for the entire compatibility battery. Measure real tasks separately using the
existing DsCode reasoning selector (`/thinking`). Use fresh sessions, the same
fixtures and acceptance criteria, and alternate run order. Compare completion
rate and total workload seconds divided by correctly completed tasks; with zero
completions, report no valid time per success. Keep TTFT, approximate decode TPS,
input/output/reasoning tokens, cached input and invalid tools as diagnostics.

Check N uses a unique prefix followed by an identical warm request. Check O
compares the actual serialized history, IDs, argument strings, tool results,
schemas and template settings, without normalizing text. Wire stability is not
proof of a cache hit. Check P records the announced context, not the largest
request executed.

Compare MTP off/3/5 and NVFP4/official FP8 one variable at a time. Repeat at
measured input sizes of about 32K, 64K, 128K and, only where configured and with
room for output, near the native 262K. The fixture loop is not a context-capacity
benchmark: use a matched long-context task and verify the server's measured
`prompt_tokens` and completion at each size. Treat DFlash2 as experimental only;
validate it independently before comparing. No server configuration is changed
by this script.

Optionally set `DSCODE_QWEN38_METRICS=1` to read `/metrics` before and after the
battery. The deltas and acceptance rate are server-wide; isolate the server from
other traffic for attribution. Missing metrics or reset counters are not zero.
Use `DSCODE_QWEN38_DEPLOYMENT` for a non-secret label with the observed deployment
configuration (vLLM version, checkpoint revision, quantization, both parsers,
context and speculation). Neither is required for production operation.

The automated test suite uses simulated endpoints and never contacts a GPU
host. Running this battery against a real NVIDIA GB10/DGX Spark server is a
separate operator homologation step; its result must be recorded from the
actual run, never inferred from the simulated suite.

Server-side limits (context length, prefix caching enablement, tool parser,
reasoning parser) are administrator responsibilities. The client does not
reconfigure vLLM, Docker, CUDA or GPU settings.

---

## 11. Productive profile — Qwen 4 35B-A3B

| Item                    | Value                                                                                                  |
| ----------------------- | ------------------------------------------------------------------------------------------------------ |
| Model                   | Qwen 4 35B-A3B (`Qwen/Qwen4-35B-A3B`; official FP8 `Qwen/Qwen4-35B-A3B-FP8`; `local-qwen4-35b-a3b`)    |
| Runtime                 | vLLM, OpenAI-compatible `/v1`                                                                          |
| Specialization id       | `qwen4-35b-a3b-vllm`                                                                                   |
| Context                 | `1048576` native (capacity, never configured by DsCode; `131072` is a suggested benchmark start)       |
| Output budget           | `65536` default, up to what the instance and the server allow                                          |
| Reasoning               | wire levels `low`, `high`, `xhigh`; default `high`                                                     |
| Thinking off            | native effort `off` (`chat_template_kwargs.reasoning_effort`)                                          |
| Preserve thinking       | enabled (`chat_template_kwargs.preserve_thinking`)                                                     |
| Sampling (thinking)     | temperature `1.0`, top_p `0.95`, top_k `20`, min_p `0`, presence_penalty `0`, repetition_penalty `1`   |
| Sampling (non-thinking) | temperature `0.7`, top_p `0.80`, top_k `20`, min_p `0`, presence_penalty `1.5`, repetition_penalty `1` |
| Tools                   | `tool_choice: "auto"`; `parallel_tool_calls` sent only for VERIFIED evidence, omitted otherwise        |
| Reasoning parser        | `qwen4`                                                                                                |
| Tool parser             | `qwen4`                                                                                                |
| Prefix cache            | enabled on the server                                                                                  |
| KV cache                | FP8 on DGX Spark/GB10 (see below); per deployment on other hardware                                    |
| MTP                     | per the official serving recipe of this checkpoint                                                     |
| YaRN                    | not applicable — the window is native                                                                  |
| Multimodal              | per instance, never inferred from the checkpoint                                                       |

Everything above is a REQUIREMENT or a declared default, never a homologation:
no vLLM version is validated for this checkpoint here
(`QWEN4_VLLM_SERVER_CONTRACT.versionValidated` is `VERSION_UNVERIFIED`).

### Deployment checklist

1. Confirm the vLLM build actually supports this checkpoint. Do **not** assume
   the build that serves Qwen 3.8 does: verify version, build and the presence
   of the `qwen4` reasoning and tool parsers before pointing DsCode at it.
2. Start the server with `--reasoning-parser qwen4 --enable-auto-tool-choice
--tool-call-parser qwen4`. Without the parsers the checkpoint answers in
   prose and tool calling is not exercised.
3. Leave the context at a value the machine supports. `1048576` is the
   checkpoint's native window, not a recommendation to configure that length.
4. Set the indexer, MTP and MTP index sharing according to the official serving
   recipe of this checkpoint. When sharing the MTP index is supported it is a
   server decision; DsCode neither reads nor changes it.
5. Prefer the checkpoint's NATIVE tokenizer. The repository ships a
   `tokenizer-compat/` template for compatibility; it can produce different
   token ids than the native tokenizer for the same text, so identical rendered
   text is not identical tokenization. Compare `prompt_tokens` only between runs
   that used the same tokenizer.
6. Do not replace or reconfigure the existing Qwen 3.8 deployment as part of
   this work. Two checkpoints can be served side by side; DsCode isolates them
   by endpoint and instance.
7. On DGX Spark / GB10 use KV cache FP8 with `--gpu-memory-utilization 0.75`;
   NVFP4 KV cache is not supported on SM121 in the documented deployment. This
   is a hardware fact of that deployment, not a DsCode default and not a
   statement about other Blackwell parts.

Multimodal is a per-instance declaration. A checkpoint that _supports_ vision
does not mean the server was _configured_ with vision, and a checkpoint that
supports tools does not mean the parser is operational.

### NVIDIA GB10 / DGX Spark — deployment facts

The official vLLM serving recipe states that **NVFP4 KV cache is not supported
on SM121** (DGX Spark / GB10) in the deployment it documents. The GB10 variant
therefore uses:

- **KV cache FP8** (`--kv-cache-dtype fp8`);
- **`--gpu-memory-utilization 0.75`**.

Four different quantizations are involved and they are NOT interchangeable:

| What is quantized | Example                  | Where it is decided        |
| ----------------- | ------------------------ | -------------------------- |
| Model WEIGHTS     | `Qwen/Qwen4-35B-A3B-FP8` | which checkpoint you serve |
| KV CACHE          | `fp8` on GB10            | server flag                |
| INDEXER           | per the official recipe  | server flag                |
| MTP / speculation | per the official recipe  | server flags               |

An NVFP4 **checkpoint** is not an NVFP4 **KV cache**: serving an NVFP4 weight
checkpoint is compatible with an FP8 KV cache. Do not import one statement into
the other.

This SM121 limitation is specific to that hardware and that documented
deployment. It is **not** a claim about other Blackwell parts, and it is never
assumed by DsCode: DsCode sends no KV-cache, indexer, MTP or memory flag at all.
Server flags stay an administrator decision, verified against the official
recipe of the exact build in use.

### Parallel tool calls

`parallel_tool_calls` is requested only when the instance carries **verified**
evidence for the exact configuration of the request (model, endpoint, effective
specialization, reasoning, declared efforts, wire effort, temperature, tools).
Every other state — `not_tested`, `inconclusive`, `failed`, or evidence from a
different configuration — OMITS the property and leaves the vLLM default in
place.

Omission is never a request for serial execution and is never reported as
`false`. The structured log prints `parallel_tool_calls=omitted` in that case,
so a missing property is never mistaken for a disabled one.

The evidence schema does not distinguish "the property was rejected" from
"parallel execution is unsupported" from "one call returned". Because it cannot,
DsCode does not invent that precision: it keeps the server default and reports
the state as it is. The executor's own policy still decides whether returned
calls may run concurrently.

### Multimodal — verified limitation (both checkpoints)

Images attached to a USER message are forwarded when the instance declares
`multimodal=true` (section 10). Images returned inside a TOOL result are not:
the converter projects tool-result image parts only for DeepSeek vision ids, so
a Qwen endpoint never receives them, declared multimodal or not. This is the
observed behavior of the current projection, not an assumption; `multimodal=false`
instances and every other provider are unaffected.

Closing that gap means generalizing the DeepSeek-specific tool-image projection
(normalization plus the count/size guards) into a route-capability driven one —
an architectural expansion outside this work that cannot be homologated without
a vision-configured server. Until then, a task that needs an image from a tool
result must bring that image back into the conversation as a user message.

## 12. Wire contract — Qwen 4 35B-A3B

Per request, in thinking mode:

```json
{
  "model": "Qwen/Qwen4-35B-A3B",
  "messages": ["…"],
  "tools": ["…"],
  "tool_choice": "auto",
  "chat_template_kwargs": { "preserve_thinking": true, "reasoning_effort": "high" },
  "temperature": 1.0,
  "top_p": 0.95,
  "top_k": 20,
  "min_p": 0.0,
  "presence_penalty": 0.0,
  "repetition_penalty": 1.0,
  "stream": true,
  "stream_options": { "include_usage": true },
  "max_tokens": 65536
}
```

Differences from section 6 that are deliberate, not stylistic:

- the effort travels ONLY inside `chat_template_kwargs`; there is no top-level
  duplicate that could contradict it;
- `enable_thinking` is not sent — the disabled state has exactly one control;
- when thinking is off the same field carries the native value:
  `{ "preserve_thinking": true, "reasoning_effort": "off" }`;
- `parallel_tool_calls` is omitted until a conformance run proves it;
- `medium` is never emitted. `balanced`/`medium` resolve to `high`,
  `deep`/`max`/`xhigh` to `xhigh`, and `minimal`/`fast`/`low` to `low`.

`extra_body` is never emitted (it is a Python SDK argument, not an HTTP field).

Reading reasoning accepts `reasoning_content` and `reasoning`. Replay sends
`reasoning_content` only, because that is the field the official request example
documents; the redundant `reasoning` copy is not sent where it was never proven
necessary. Replay remains scoped to provider, checkpoint, endpoint and instance,
exactly as in section 6. If the checkpoint behind an alias changes, re-register
the instance: the alias alone is not identity.

An instance temperature still wins over the recipe; the global
`settings.temperature` never replaces an official sampling recipe.

## 13. Selecting the checkpoint in the conformance runner

One runner verifies both checkpoints. The Qwen 3.8 invocation is unchanged:

```bash
DSCODE_QWEN38_ENDPOINT=http://localhost:8000/v1 \
DSCODE_QWEN38_MODEL=Qwen/Qwen3.8-27B \
npx tsx scripts/qwen38-vllm-conformance.mts
```

Select Qwen 4 explicitly:

```bash
DSCODE_VLLM_SPECIALIZATION=qwen4-35b-a3b-vllm \
DSCODE_QWEN38_ENDPOINT=http://localhost:8001/v1 \
npx tsx scripts/qwen38-vllm-conformance.mts
```

`DSCODE_QWEN38_MODEL` and `DSCODE_QWEN38_EFFORT` keep working and override the
checkpoint defaults (`Qwen/Qwen4-35B-A3B` and `high`). The reasoning fields of
every request are built by the same builder the runtime uses, so the battery
never probes a body the product would not send.

Checks B/C/D are named in the selected checkpoint's own vocabulary (`low`,
`high`, `xhigh` for Qwen 4). Each checkpoint is judged by ITS OWN rendered
markers, never by the other's:

| Checkpoint     | Markers                       | Unmarked control             |
| -------------- | ----------------------------- | ---------------------------- |
| Qwen 3.8 27B   | `low`, `xhigh`                | `medium`                     |
| Qwen 4 35B-A3B | `low`, `high`, `xhigh`, `off` | none — every level is marked |

Qwen 4 CONFORMANCE therefore relies on rendered template evidence for every
level, including the disabled one. A correct answer with no rendered evidence
that the requested level was applied remains `inconclusive`: HTTP acceptance and
a correct answer prove generation, not the applied level. `inconclusive` is a
first-class outcome and is never counted as a pass.

Textual equality of a rendered prompt is not proof of tokenization equality: the
checkpoint's native tokenizer and the compatibility template can produce
different token ids for the same text, so rendered comparison and `prompt_tokens`
comparison never substitute for each other.

## 14. Comparative benchmark protocol

Reuses the existing agent battery (`src/benchmarks/agent-task-battery.ts`).
Nothing here runs automatically, inside the test suite or during a productive
turn, and no routing decision is derived from it.

### Homologation sequence

Run these in order, one deployment at a time. Every step records evidence; none
of them changes a server or a DsCode configuration.

1. Identify the server and the checkpoint (`GET /v1/models`, `GET /version`).
2. Verify the vLLM version and build actually support this checkpoint.
3. Run the protocol battery with the selected specialization (section 13).
4. Read the graded-reasoning checks: only a RENDERED match at each level passes.
5. Read the thinking-off check: only template evidence passes; a quiet answer
   proves nothing.
6. Read the tool-calling checks (structured calls with valid arguments).
7. Read the parallel-tool evidence and decide whether the instance may request
   it. Absence of a second call is `inconclusive`, never a failure.
8. Read the cache checks: a missing metric is unknown, never a miss.
9. Run comparable real tasks with the protocol below.

Suggested initial strategies: `qwen38-medium`, `qwen38-xhigh`, `qwen4-high`,
`qwen4-xhigh`.

### Measurement protocol

1. Prepare one observation file per strategy. A strategy is one (checkpoint,
   quantization, context, effort, MTP) combination, for example `qwen38-medium`,
   `qwen38-xhigh`, `qwen4-high`, `qwen4-xhigh`. Evaluate `low` separately when
   it matters; `medium` does not exist for Qwen 4.
2. Use the same tasks, initial state, acceptance criteria, environment,
   permissions and eligible tools for every strategy, with fresh isolated
   sessions, enough repetitions and alternating run order.
3. Never change two deployment characteristics at once. Compare checkpoint,
   quantization, context, reasoning, MTP and cache separately.
4. Aggregate and render through the existing authority, with the battery opt-in
   enabled: `DSCODE_AGENT_BATTERY=1 npx tsx scripts/benchmark-agent-tasks.mts
<observations.json>`.
5. Primary metric: total execution time divided by the number of correct
   deliveries. With zero correct deliveries the result is undefined — never
   `0` seconds per delivery.
6. Secondary metrics: completion rate, correction rate, TTFT, TPS, total
   tokens, reasoning tokens, cache-hit ratio, invalid calls, retries,
   compactions, execution time and failures.
7. A higher TPS alone never declares a winner, and results never change
   routing automatically.

If no GPU host is available, the simulated suites still validate the
infrastructure; the real comparison is then recorded as NOT EXECUTED, together
with the command above and the evidence file it would produce.
