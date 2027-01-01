# DsCode Configuration

Reference for every key accepted by `.dscode/settings.json`. The list mirrors
`src/common/settings-schema.ts` (75 top-level keys) and the runtime behavior in
`src/settings.ts`.

---

## 1. Where settings live

| Item      | Value                                  |
| --------- | -------------------------------------- |
| File      | `<project root>/.dscode/settings.json` |
| Scope     | One project only                       |
| Versioned | No — DsCode creates `.dscode/.gitignore` (only `skills/` stays versionable) |
| Format    | JSON object                            |

There is **no user/global layer** for model routing, endpoints or LLM credentials:
`resolveProjectSettings()` reads only the project file and never merges
`~/.dscode/settings.json`. A missing file means immutable defaults. The general
external search-service settings (`docs`) are the only exception:
when the project does not declare them, `resolveDocsServiceSettings()` inherits
them from `~/.dscode/settings.json` (project fields still win, field by field).

## 2. How the file is read

- **Strict top level.** An unknown key is reported with a "did you mean…?"
  suggestion and ignored; the rest of the file keeps working.
- **Per-field recovery.** A field with an invalid type is reported and ignored;
  valid sibling fields are preserved.
- **Two fail-closed exceptions.** An invalid `engineEscalation` subtree or an
  invalid `credentialRevision` rejects the load instead of being silently
  dropped.
- **Sparse by design.** Missing keys stay missing; defaults are applied in
  memory and are never written back. A minimal file is a valid file.
- **Writes are atomic.** Commands (`/model`, `/sdd`, `/docs-*`)
  update the file through a lock plus write-and-verify. Credentials are stored
  as `aes256:...` with `apiKeyEncrypted: true`.
- **Settings lock recovery.** `.dscode/settings.json.lock` (and the global
  sibling) is an exclusive directory; `owner.json` v2 records the generation,
  PID, platform, hashed local environment identity and local-volume proof.
  Active, legacy, incomplete or indeterminate locks are never removed
  automatically; only a provably abandoned lock (complete v2 metadata, matching
  local environment, verified local volume, confirmed-dead PID and a verified
  rename-no-replace filesystem) is quarantined at
  `.dscode/settings.json.lock.stale.<sha256(ownerToken)>` by the runtime. Use
  `dscode --settings-lock-status` (read-only) to diagnose and
  `dscode --settings-lock-recover` to recover (exit 0 clear, 2 impediment or
  assisted recovery needed, 1 procedure error; rejected with `--audit` or
  `--safe`).
- **Model turns cannot write it.** The trust-configuration guard blocks
  `write`/`edit`/`apply_patch`/`batch`/`format`/`reflect`/`snapshot` calls that
  name the file, shell commands that name it and are not provably read-only,
  and any snapshot whose manifest carries it. git is not inspected at all:
  `checkout <ref>`, `switch <ref>`, `branch -d`, `restore`, `reset`, `stash`,
  `merge`, `rebase`, `pull`, `clean`, `read-tree` and `update-index` run
  normally. The decision that matters is enforced where it is _made_: a trust
  decision widened during the turn is refused in the same process (a restart is
  required) and the certification transaction refuses a change between the gate
  and the commit. Only the user (or a command you invoke) can change it.

> A single invalid entry inside `modelInstances` invalidates the whole map,
> because the map is validated as one field. Validate with `/model` after
> hand-editing.

## 3. Minimal configuration

Only what differs from the default needs to be present:

```json
{
  "model": "deepseek-flash",
  "modelInstance": "my-instance",
  "maxTokens": 128000,
  "reasoningEffort": "max",
  "modelInstances": {
    "my-instance": {
      "name": "my-instance",
      "modelId": "deepseek-flash",
      "provider": "deepseek",
      "apiKey": "aes256:...",
      "apiKeyEncrypted": true,
      "priority": 1
    }
  },
  "trust": {
    "tools": {
      "bash": { "approved": true, "approvedAt": "2026-01-01T00:00:00.000Z" }
    }
  },
  "sdd": { "profile": "economic" }
}
```

Prefer `/model` → **Adicionar modelo** for credentials: it tests the model and writes the encrypted
value for you.

---

## 4. Key reference

### 4.1 Model and provider

| Key                                       | Type                     | Default           | Effect                                                                                                                                       |
| ----------------------------------------- | ------------------------ | ----------------- | -------------------------------------------------------------------------------------------------------------------------------------------- |
| `model`                                   | string                   | `deepseek-v4-pro` | Active model id. Takes precedence over `env.MODEL`. Also derives the provider.                                                               |
| `modelInstance`                           | string                   | —                 | Pins the active `modelInstances` entry.                                                                                                      |
| `modelInstances`                          | object                   | `{}`              | Canonical runtime registry: credentials, provider, priority, capabilities. See §5.1.                                                         |
| `engines`                                 | object                   | `{}`              | **Deprecated** per-provider credentials (`apiKey`, `baseURL`, `apiKeyEncrypted`). Kept for legacy read compatibility; `modelInstances` wins. |
| `modelPreset`                             | object                   | —                 | `{ "id": "...", "instanceKeys": ["..."] }`. Presets: `economico`, `qualidade`, `local-first`, `openrouter-resilient`, `sdd-heavy`.           |
| `engineEscalation`                        | object                   | —                 | Versioned escalation schemes bound to SDD stages. Fail-closed validation. See §5.4.                                                          |
| `failoverEnabled`                         | boolean                  | `true`            | Allows switching to another instance when the active one fails.                                                                              |
| `allowContributorModelsWithDataUsePolicy` | boolean                  | `false`           | Required for OpenRouter Contributor models whose prompts may be used to improve products.                                                    |
| `modelPricing`                            | object                   | built-in catalog  | Cost table in **USD per million tokens**. See §5.2.                                                                                          |
| `notify`                                  | string                   | —                 | Full path to a script executed when the turn ends. Receives `DURATION`, `STATUS`, `FAIL_REASON`, `BODY`, `TITLE`.                            |
| `githubToken`                             | string                   | —                 | Token used **only** by the update checker for private releases.                                                                              |
| `repositoryVisibility`                    | `"public"` / `"private"` | `private`         | When `public`, DsCode ensures `/management/`, `/.agents/` and `.dscode/settings.json` are gitignored.                                        |

### 4.2 Generation and reasoning

| Key                | Type                                  | Default                              | Effect                                                                                                                                                                                    |
| ------------------ | ------------------------------------- | ------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `temperature`      | number 0–2                            | `0.3`                                | Sampling temperature (not sent while thinking mode is active for some providers).                                                                                                         |
| `maxTokens`        | integer > 0                           | per model                            | Output cap. Defaults: `deepseek-flash` 262144; `deepseek-v4-pro` 131072; other `deepseek-*`, `claude-*`, `gpt-*` 65536; local specializations their declared budget; anything else 32768. |
| `thinkingEnabled`  | boolean                               | catalog                              | Enables reasoning. Defaults to `true` unless the catalog declares the model as non-reasoning.                                                                                             |
| `reasoningEffort`  | enum                                  | `high` (`max` for `deepseek-v4-pro`) | `none`, `minimal`, `low`, `medium`, `high`, `max`, `xhigh`.                                                                                                                               |
| `reasoningMode`    | `standard` / `pro`                    | —                                    | Optional OpenAI reasoning mode. Absent = not requested.                                                                                                                                   |
| `reasoningContext` | `auto` / `current_turn` / `all_turns` | —                                    | Optional reasoning context scope.                                                                                                                                                         |
| `reasoningSummary` | `auto` / `concise` / `detailed`       | —                                    | Optional reasoning summary.                                                                                                                                                               |
| `textVerbosity`    | `low` / `medium` / `high`             | —                                    | Optional output verbosity.                                                                                                                                                                |
| `cacheMode`        | `off` / `aware` / `strict`            | `aware`                              | Prefix-cache awareness. `strict` adds stderr warnings when the stable prefix or volatile content changes; it degrades to `off` for providers without automatic prefix caching.            |

### 4.3 Permissions and trust

| Key                       | Type                     | Default    | Effect                                                                                                                                                                                           |
| ------------------------- | ------------------------ | ---------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `permissions.allow`       | scope[]                  | `[]`       | Scopes always allowed.                                                                                                                                                                           |
| `permissions.deny`        | scope[]                  | `[]`       | Scopes always denied — **deny wins over everything**.                                                                                                                                            |
| `permissions.ask`         | scope[]                  | `[]`       | Scopes that always prompt.                                                                                                                                                                       |
| `permissions.defaultMode` | `allowAll` / `askAll`    | `allowAll` | Fallback when no list matches.                                                                                                                                                                   |
| `trust.tools.<name>`      | `{approved, approvedAt?}` | —          | Per-tool project approval. Satisfies the `unknown` scope without prompting.                                                                                                                      |
| `trust.mcpServers.<name>` | `{approved, approvedAt}` | —          | Legacy MCP trust entries, ignored: MCP trust is identity-bound and stored in `~/.dscode/mcp-trust.json` (see `docs/mcp.md`).                                                                |
| `trustedReadRoots`        | string[] (max 32)        | `[]`       | Compatibility declaration of external roots. Reads are **not** confined, so this is never required to read outside the project; it never authorizes writes, shell, snapshots or artifact access. |

Permission scopes: `read-in-cwd`, `write-in-cwd`, `delete-in-cwd`,
`query-git-log`, `mutate-git-log`, `network`, `mcp`.

### 4.4 MCP, docs search and tool output

| Key                              | Type                   | Default   | Effect                                                                                                                                                                      |
| -------------------------------- | ---------------------- | --------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `mcpServers.<name>`              | object                 | —         | **Legacy, ignored** (`MCP-LEGACY-IGNORED`). Accepted without validation so old files still load; never starts a server. Configure servers in `.dscode/mcp.json` (see §5.3). |
| `docs.enabled`                   | `off` / `ask` / `auto` | `ask`     | `off` disables the tool; `ask` allows only manual `/docs-search`; `auto` lets the model search automatically.                                                               |
| `docs.maxSearchesPerTask`        | integer 1–10           | `3`       | Per-task search budget.                                                                                                                                                     |
| `docs.maxResults`                | integer 1–10           | `5`       | Results per search.                                                                                                                                                         |
| `docs.cacheTtlHours`             | integer 1–168          | `24`      | Cache lifetime.                                                                                                                                                             |
| `docs.exaApiKey`                 | string                 | —         | Exa API key used by WebSearch and DocsSearch. Optional: without it Exa's free keyless limit applies; with it the full Exa search is unlocked.                                 |
| `trpp.enabled`                   | boolean                | `true`    | Compresses large tool output before it reaches the model.                                                                                                                   |
| `locale`                         | `en` / `pt` / `es`     | automatic | UI and prompt language.                                                                                                                                                     |
| `agent.maxIterations`            | integer 1–10000        | `250`     | Maximum model/tool steps per turn. The turn may be extended by up to two segments of the same size.                                                                         |

### 4.5 Memory

| Key                               | Type               | Default           | Effect                             |
| --------------------------------- | ------------------ | ----------------- | ---------------------------------- |
| `memory.enabled`                  | boolean            | `true`            | Enables turn transcripts.          |
| `memory.mode`                     | `turn-transcript`  | `turn-transcript` | Only supported mode.               |
| `memory.recentTurns`              | integer 1–100      | `10`              | Turns kept in the working context. |
| `memory.maxTurnFiles`             | integer 1–10000    | `500`             | Retention on disk.                 |
| `memory.maxContextChars`          | integer 100–200000 | `30000`           | Context budget.                    |
| `memory.maxUserCharsPerTurn`      | integer 100–50000  | `6000`            | Per-turn clipping.                 |
| `memory.maxAssistantCharsPerTurn` | integer 100–50000  | `8000`            | Per-turn clipping.                 |
| `memory.maxStdoutCharsPerTurn`    | integer 100–50000  | `4000`            | Per-turn clipping.                 |
| `memory.maxStderrCharsPerTurn`    | integer 100–50000  | `6000`            | Per-turn clipping.                 |
| `memory.maxDiffCharsPerTurn`      | integer 100–50000  | `8000`            | Per-turn clipping.                 |
| `memory.compression`              | `zstd` / `brotli`  | `zstd`            | On-disk compression.               |
| `memory.compressionLevel`         | integer 1–22       | `10`              | Compression level.                 |
| `memory.stripAnsi`                | boolean            | `true`            | Removes ANSI escapes.              |
| `memory.collapseWhitespace`       | boolean            | `true`            | Collapses repeated whitespace.     |
| `memory.dedupeRepeatedLines`      | boolean            | `true`            | Removes repeated lines.            |
| `memory.storeTurnTranscripts`     | boolean            | `true`            | Persists transcripts.              |

### 4.6 Budget and financial observation

Preços, tarifas e orçamentos são **informação para o humano**. Eles nunca
selecionam, limitam, degradam, reordenam ou interrompem uma execução. Veja
`docs/execution-policy.md`.

| Key                                             | Type                        | Default | Effect                                                                                                  |
| ----------------------------------------------- | --------------------------- | ------- | ------------------------------------------------------------------------------------------------------- |
| `budget.dailyLimit`                             | number                      | —       | Emite um alerta informativo quando o total diário excede. **Nunca** bloqueia nem altera o plano.        |
| `budget.monthlyLimit`                           | number                      | —       | O mesmo, por mês.                                                                                       |
| `costOptimization.enabled`                      | boolean                     | `false` | Legado: habilita o relatório financeiro observacional (`/cost-plan`). Sem efeito na execução.           |
| `costOptimization.mode`                         | `off` / `shadow` / `active` | `off`   | Valor de compatibilidade legada. `active` é observacional; a execução segue as capacidades do provedor. |
| `costOptimization.dryRun`                       | boolean                     | `false` | Legado: imprime o plano diagnóstico.                                                                    |
| `costOptimization.decisionLog.enabled`          | boolean                     | `true`  | Diário do plano diagnóstico (observacional).                                                            |
| `costOptimization.decisionLog.maxEntries`       | integer 1–10000             | `500`   | Tamanho do diário.                                                                                      |
| `costOptimization.openaiBatch.enabled`          | boolean                     | `false` | Processamento em lote OpenAI **explícito**. Nunca é selecionado automaticamente por economia.           |
| `costOptimization.openaiBatch.pollIntervalMs`   | integer ≥1000               | `30000` | Poll interval.                                                                                          |
| `costOptimization.openaiBatch.maxPollAttempts`  | integer ≥1                  | `120`   | Poll cap.                                                                                               |
| `costOptimization.openaiBatch.maxRetryAttempts` | integer ≥0                  | `3`     | Retry cap.                                                                                              |
| `costOptimization.openaiBatch.completionWindow` | `"24h"`                     | `"24h"` | Fixed window.                                                                                           |

### 4.7 SDD

Without a bound scheme, the selected model and `/thinking` level apply to every `/spec-pipe` stage, direct stage execution, compaction and supporting model calls. Legacy SDD profiles do not override them. A bound scheme can route to a configured model; it changes the thinking level only if the binding declares an effort. Model capabilities still apply.

| Key                                                  | Type                                                      | Default                                                           | Effect                                                                                                                                                                                                                                                                                      |
| ---------------------------------------------------- | --------------------------------------------------------- | ----------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `sdd.depth`                                          | `light` / `standard` / `deep`                             | `standard`                                                        | Recorded by `/sdd` and shown in status/recovery hints. It does not change stage behavior.                                                                                                                                                                                                   |
| `sdd.profile`                                        | `economic` / `balanced` / `quality` / `single` / `custom` | auto                                                              | Legacy profile shown by `/sdd`; not an execution route.                                                                                                                                                                                                                                     |
| `sdd.customProfile`                                  | object                                                    | —                                                                 | Validated against the model catalog when `profile` is `custom`.                                                                                                                                                                                                                             |
| `sdd.profileSuggestionShown`                         | boolean                                                   | —                                                                 | Onboarding marker written after the profile suggestion.                                                                                                                                                                                                                                     |
| `sdd.cascade`                                        | boolean                                                   | `false`                                                           | Recorded by `/sdd cascade` and shown in status; it does not route execution.                                                                                                                                                                                                                |
| `sdd.cloudModel`                                     | string                                                    | —                                                                 | Cloud model recorded for cascade; shown in status.                                                                                                                                                                                                                                          |
| `sdd.pendingStateHardening`                          | boolean                                                   | off                                                               | Enables hardened persistence of pending SDD state.                                                                                                                                                                                                                                          |
| `sdd.stageEffortCap`                                 | `off` / `high`                                            | `off`                                                             | `high` caps a scheme's explicit effort on supported stages. It never changes the selected level in the absence of a scheme effort.                                                                                                                                                          |
| `sdd.validationExecution.allowTrustedLocalExecution` | boolean                                                   | absent = legacy                                                   | Durable authorization for running validation on the host.                                                                                                                                                                                                                                   |
| `sdd.validationExecution.requiredCapabilities`       | string[] (max 16)                                         | `[]`                                                              | Extra capabilities an isolated backend must provide. Valid values: `process-execution`, `filesystem-isolation`, `read-confinement`, `write-confinement`, `network-isolation`, `resource-limits`, `disposable-environment`, `credential-free`, `trusted-host`. An unknown value is rejected. |
| `sdd.autonomousCorrection`                           | boolean                                                   | `false`                                                           | Enables autonomous correction inside `/spec-pipe`.                                                                                                                                                                                                                                          |
| `sddIsolatedRuntime`                                 | boolean                                                   | `true`                                                            | One technical session per SDD stage.                                                                                                                                                                                                                                                        |
| `sddPlanQualityGate`                                 | boolean                                                   | `true`                                                            | Deterministic `/spec-plan` quality checks.                                                                                                                                                                                                                                                  |
| `claudeCodeIntegration`                                 | boolean                                                   | `true`                                                            | Write the Claude Code skills in `.claude/` when Claude Code is detected.                                                                                                                                                                                                                                                  |
| `sddPlanDeterministicValidation`                     | boolean                                                   | `true`                                                            | Lane numbering, umbrella and execution-order checkers before a roadmap commit.                                                                                                                                                                                                              |
| `sddCompactProtocol`                                 | boolean                                                   | `true`                                                            | `response_format: json_object` on SDD stage chats.                                                                                                                                                                                                                                          |
| `sddActionableDiagnostics`                           | boolean                                                   | `false`                                                           | Actionable denial diagnostics.                                                                                                                                                                                                                                                              |
| `sddPromptSingleSource`                              | boolean                                                   | `true`                                                            | Single source for isolated stage prompts.                                                                                                                                                                                                                                                   |
| `sddLifecycleGovernance`                             | boolean                                                   | `true`                                                            | Lifecycle governance gate.                                                                                                                                                                                                                                                                  |
| `specPipelineTimeouts`                               | object                                                    | `tsc` 120000, `eslint` 120000, `test` 120000, `tracer` 60000 (ms) | Pipeline gate timeouts. Resolved through the typed settings resolution.                                                                                                                                                                                                                     |
| `roadmapResolutionMode`                              | `tolerant` / `exact`                                      | `tolerant`                                                        | Spec-number resolution in `management/roadmap.md`.                                                                                                                                                                                                                                          |

### 4.8 OpenAI / Responses

All keys are rollback switches: `false` reconstructs the payload used before the
corresponding spec.

| Key                                      | Default             |
| ---------------------------------------- | ------------------- |
| `openaiResponsesProtocolFoundation`      | `true`              |
| `openaiResponsesNativeConversationState` | `false`             |
| `openrouterResponsesApi`                 | `true`              |
| `openaiReasoningExtensions`              | `true`              |
| `openaiNativeCodingTools`                | `true`              |
| `openaiParallelToolCalls`                | `false`             |
| `openaiToolSearch`                       | `false`             |
| `openaiProgrammaticToolCalling`          | `false`             |
| `openaiProgrammaticToolAllowlist`        | — (does not narrow) |
| `openaiProgrammaticToolDenylist`         | — (does not narrow) |
| `openaiPromptCache`                      | `false`             |
| `openaiPromptCacheMode`                  | `implicit`          |
| `openaiNativeCompaction`                 | `false`             |
| `openaiNativeCompactionProfile`          | `balanced`          |
| `openaiPromptCachePrewarm`               | `false`             |
| `openaiPromptCacheTtl`                   | `30m`               |
| `openaiResponsesWebSocket`               | `false`             |
| `openaiImageDetailTiers`                 | `false`             |
| `openaiNativeWebSearch`                  | `false`             |
| `openaiResponsesServiceTier`             | `false`             |
| `openaiSkillsNativeSurface`              | `false`             |
| `openaiMultiAgent`                       | `false`             |
| `openaiGpt56Prompt`                      | `false`             |
| `openaiGpt56Telemetry`                   | `false`             |

`openaiPromptCache` continua `false` por padrão em toda rota. Exceção
documentada: na rota oficial `openai` + endpoint oficial + `gpt-6.2-sol` ou
`gpt-6.2-astra`, a política de cache documentada é o padrão quando a opção está
ausente; um `false` explícito nunca é sobrescrito. Nessa rota,
`prompt_cache_key` **não** é derivada de `sessionId` nem de `cacheAffinityId`
(GPT-5.6+ dispensa a chave para roteamento). O DsCode não possui hoje uma
configuração de chave explícita de contabilização; por isso nenhuma chave é
emitida e as identidades internas nunca são reaproveitadas como chave.
`openaiPromptCacheTtl = "12h"` grava 12h **apenas** no breakpoint
durável do grupo inicial de instruções developer — o restante da requisição
continua em 30m; sem fronteira durável elegível, nenhum breakpoint recebe 12h e
o diagnóstico é registrado. Os `prompt_cache_diagnostics` nativos são lidos como
observação best-effort (sem requisição adicional e sem alterar `store` ou
continuidade). `configuration_update` não é emitido: o DsCode resolve uma
configuração de reasoning por requisição e uma mudança no meio da sessão
invalida a cadeia e faz replay stateless seguro, que é o mecanismo de recuperação
existente.

### 4.9 UI and runtime

| Key                     | Type        | Default            | Effect                                                               |
| ----------------------- | ----------- | ------------------ | -------------------------------------------------------------------- |
| `terminalTitleTemplate` | string      | `DsCode - {{cwd}}` | Terminal title. Placeholders: `{{session}}`, `{{model}}`, `{{cwd}}`. |
| `tui.contextSplit`      | boolean     | `false`            | Split context layout.                                                |
| `tui.visualVersion`     | `v2` / `v3` | `v3`               | TUI renderer.                                                        |
| `debugLogEnabled`       | boolean     | `false`            | Detailed debug log.                                                  |
| `telemetryEnabled`      | boolean     | `false`            | Anonymous usage report (no code, conversation or keys).              |

### 4.10 Settings center (`/settings`)

`/settings` is the discovery and management surface for every public setting. It
lists the complete catalog derived from `deepcodingSettingsSchema` — never a
parallel manual table — and shows three columns:

| Column     | Meaning                                                                                                           |
| ---------- | ----------------------------------------------------------------------------------------------------------------- |
| Configured | The value present in the project file; `—` when the key is absent. `false`, `0` and `""` are real customizations. |
| Effective  | The value this project actually resolves today.                                                                   |
| Origin     | The source that determined the effective value.                                                                   |

Origin values are proven, never guessed: `project` (the key is present in
`.dscode/settings.json`), `environment`/`project-env` (the two authorized
reasoning variables), `memory`/`instance` (reasoning preference facts reported
by the resolver), `default` (absent, and the effective value equals the
canonical resolution with no project and no environment), `derived` (absent,
and the resolution produced a value from the model/provider context), or
`unknown` when the origin cannot be proven. An unproven origin is never
displayed as `default`.

Why the file stays sparse: missing keys are resolved in memory from the
installed version's defaults, so a future release can change a default and a
project that never customized it inherits the change. Writing defaults into the
file would freeze today's values forever. The center therefore distinguishes
_default_ (what the authority resolves in the absence of customization),
_configured_ (what the project persisted) and _effective_ (what the runtime
uses) — and never conflates them.

| Key      | Action                                                                                                                   |
| -------- | ------------------------------------------------------------------------------------------------------------------------ |
| `↑`/`↓`  | Move the selection                                                                                                       |
| `Enter`  | Open the typed editor for the selected key                                                                               |
| `Esc`    | Close the detail, clear the search, reset the filter, then leave the center                                              |
| `Ctrl+D` | Open/close the navigable detail of the selected setting (full description, type, bounds, notes and specialized guidance) |
| `Ctrl+F` | Cycle the filter: All → Customized → Not customized                                                                      |
| `Ctrl+R` | Restore the selected key to the default behavior (confirmation required)                                                 |
| `Ctrl+G` | Generate/refresh `.dscode/settings.schema.json` and `.dscode/settings.reference.jsonc`                                   |

`Ctrl+D` opens a full-screen detail that scrolls with `↑`/`↓` and `PgUp`/`PgDn`: the
compact list never hides information permanently, whatever the terminal height.
Returning from it preserves the search, the filter, the selection and the row
position.

Typing searches the path, the translated label and the translated description,
ignoring case and accents. The detail panel of the selected key shows the full
path, the description, the type, the accepted values and bounds, the default (a
value, or _contextual_ when it depends on the active model/provider), the
configured and effective values, the origin, the reload requirement and the
reasoning notes reported by the resolution (preference not applied, rejected
links, envelope unavailable, reasoning required).

Opening the editor for an absent key seeds the draft with the known reference
(static default or effective value) instead of an arbitrary zero or `false`, and
opening it persists nothing: a value is written only after confirmation.

Restoring removes the property from `.dscode/settings.json`; it never writes the
current default. The write goes through the same atomic, project-confined
update authority used by every other command: siblings are preserved, the empty
parent object is dropped only when the schema declares it fully optional, and a
concurrent change to the same key aborts the operation instead of overwriting
another session's value. Configurations whose mutation belongs to a specialized
authority — credentials, instance identities and credential revisions, trust
records, structural permissions, migration markers, automatically managed
reasoning memory, engine escalation, and composed selections such as
`modelPreset` and `modelPricing` — are never removed generically; use their own
editor or command.

### 4.11 Generated reference files

Two documentation artifacts can be generated on demand (center action or
`Ctrl+G`) in the active project:

| File                               | Purpose                                                                                                                                           |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| `.dscode/settings.schema.json`     | JSON Schema of the _input_ format accepted in `settings.json`: editor completion, validation, hover descriptions and default hints.               |
| `.dscode/settings.reference.jsonc` | Complete human-readable catalog: purpose, type, accepted values, known default, contextual defaults, legacy markers and specialized-editor hints. |

Both are **documentation only**. No part of DsCode reads them for resolution,
model selection, routing, provider selection, prompt preparation, context
composition, permissions, tools or cache. Deleting, corrupting or leaving them
out of date never changes runtime behavior. They are generated from the schema,
the shared metadata and the canonical default resolution — never from the
project's real values — so they can be shared or committed without exposing
credentials, endpoints or private paths.

Generation is explicit and idempotent: identical content is not rewritten, a
file DsCode did not generate is never overwritten (the conflict is reported),
and `settings.json` is never modified. Each file has an independent result, so a
failure in one is never reported as success for the other.

Associating the schema in VS Code is an editor preference, not a DsCode setting.
Add it to your _user or workspace_ VS Code settings — never to
`.dscode/settings.json`:

```json
{
  "json.schemas": [
    {
      "fileMatch": ["/.dscode/settings.json"],
      "url": "./.dscode/settings.schema.json"
    }
  ]
}
```

Any editor that understands JSON Schema can associate the same file; no
extension or additional dependency is required, and DsCode never writes
`.vscode/settings.json`.

The schema is derived with `z.toJSONSchema` in input mode and keeps the file
sparse: no configuration becomes required and unknown top-level keys stay
rejected. Zod refinements that JSON Schema cannot express remain enforced only
by the runtime, which is still the authority — the schema is never a substitute
for operational validation.

After upgrading DsCode, regenerate both files with `Ctrl+G`; existing generated
files are updated in place and unchanged content is left untouched.

Sensitive configurations are protected by the same authority the center uses:
`engines`, `modelInstances`, `mcpServers`, `env` and every path with a
credential-bearing segment (`apiKey`, `token`, `secret`, `password`,
`credentialRevision`) never project their value in clear. The files document the
property, never its content.

---

## 5. Sub-schemas

### 5.1 `modelInstances.<key>`

| Field                                     | Type                                               | Required      | Notes                                                                                                                                                                                    |
| ----------------------------------------- | -------------------------------------------------- | ------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `name`                                    | string                                             | yes           | Friendly name, unique.                                                                                                                                                                   |
| `modelId`                                 | string                                             | yes           | Catalog id or provider-specific id.                                                                                                                                                      |
| `provider`                                | string                                             | no            | `deepseek`, `openai`, `anthropic`, `gemini`, `meta`, `openrouter`, `glm`, `openai-compatible`. Unknown values fall back to OpenAI-compatible.                                            |
| `apiKey`                                  | string                                             | yes           | `aes256:...` after encryption. Never commit plaintext.                                                                                                                                   |
| `apiKeyEncrypted`                         | boolean                                            | yes           | `true` when the value is encrypted.                                                                                                                                                      |
| `credentialRevision`                      | UUIDv4                                             | no            | Identity of the credential material; an invalid value fails the load.                                                                                                                    |
| `baseURL`                                 | string                                             | no            | Provider endpoint override.                                                                                                                                                              |
| `priority`                                | integer ≥1                                         | yes           | Failover order; lower wins. Keep values unique.                                                                                                                                          |
| `disabled`                                | boolean                                            | no            | Reversible availability gate.                                                                                                                                                            |
| `capabilities`                            | object                                             | no            | `contextWindow`, `maxOutput`, `source` (`manual`/`openrouter`), `canonicalModelId`, `updatedAt`, `tools`, `multimodal`.                                                                                         |
| `localConfig`                             | object                                             | no            | Local Ollama/vLLM endpoint controls.                                                                                                                                                     |
| `compactionThresholdRatio`                | number 0.20–0.80                                   | no            | Explicit compaction trigger override. The default policy is technical pressure plus the preventive limit: 85% of the window, at most 250,000 tokens. An explicit ratio replaces the 250,000-token ceiling: a lower one compacts earlier, and a higher one (e.g. `0.8`) keeps more context on very large windows. Never above the safe input budget. |
| `openrouterProfile`                       | enum                                               | no            | `reliable-economy`, `lowest-price`, `quality`, `performance`, `custom`.                                                                                                                  |
| `openrouterCustomPrefs`                   | object                                             | no            | Provider preferences for the `custom` profile.                                                                                                                                           |
| `modelFallbacks`                          | string[] (max 5)                                   | no            | OpenRouter `author/slug` fallbacks; duplicates rejected.                                                                                                                                 |
| `openrouterServiceTier`                   | `default` / `priority` / `flex`                    | no            | Speed/cost trade-off.                                                                                                                                                                    |
| `openrouterPlugins`                       | array                                              | no            | `response-healing`, `context-compression`.                                                                                                                                               |
| `openrouterWebSearch`                     | object                                             | no            | OpenRouter web-search server tool.                                                                                                                                                       |
| `openaiServiceTier`                       | `auto` / `default` / `flex` / `scale` / `priority` | no            | OpenAI processing tier.                                                                                                                                                                  |
| `allowContributorModelsWithDataUsePolicy` | boolean                                            | no            | Per-instance Contributor authorization.                                                                                                                                                  |
| `zaiAccessMode`                           | `coding-plan` / `payg`                             | `coding-plan` | Z.ai billing mode.                                                                                                                                                                       |
| `anthropicPromptCache`                    | object                                             | no            | Prompt-cache policy of a direct Anthropic instance (5.1.1).                                                                                                                              |

**Seleção exclusiva de endpoint (`/openrouter-adjust`).** O comando grava a rota
exclusiva do modelo OpenRouter ativo nesta mesma instância: `openrouterProfile: "custom"`,
`openrouterPinProvenance: "openrouter-adjust"` e `openrouterPinnedEndpointId` com o
identificador canônico. O armazenamento preserva as listas originais de
`openrouterCustomPrefs`; a projeção efetiva para o wire (`order`, `only`,
`allow_fallbacks: false`, `require_parameters: true`) é derivada da autorização do
proprietário ∩ pin, e `modelFallbacks` é removido.

As métricas de desempenho vêm dos **fatos oficiais** publicados por
`GET /api/v1/models/{author}/{slug}/endpoints`: `throughput_last_30m`,
`latency_last_30m`, `uptime_last_1d/30m/5m`, `supports_implicit_caching`,
`max_prompt_tokens`/`max_completion_tokens`, tarifas, quantização e status.
`throughput_last_30m` e `latency_last_30m` são objetos `PercentileStats`
(`{p50, p75, p90, p99}`) e somente o **P50** é lido; um número solto, um P50
ausente ou um P50 fora de faixa fica desconhecido, nunca zero. `latency_last_30m`
é publicado em **milissegundos** e a leitura o converte uma única vez para
segundos (`latencySeconds`); `throughput_last_30m` é tokens por segundo.
Unidades e escalas são validadas; campo ausente ou fora do contrato fica
desconhecido, nunca zero.
A ausência de métricas oficiais é diagnosticada como tal — probes não produzem
essa métrica e repetir `/endpoint-measure` não a cria.

A eleição que decide a gravação é a **mesma** do `/endpoint-choice` (ADR-047,
exceção de escopo restrito do ADR-054): uma única autoridade, sem eleição
operacional paralela. `/openrouter-adjust` apenas orquestra
`endpoint-measure` → `endpoint-choice` e persiste exatamente o vencedor
devolvido.

Além da eleição automática, `/openrouter-adjust [low|medium|high|<provider-slug>] [detail]`
aceita a seleção manual direta de um provedor OpenRouter pelo slug (`modelrun` ou
`provider:modelrun`) ou de uma variante completa (`provedor/variante`). A seleção
manual consulta os fatos oficiais uma única vez, reutiliza a mesma elegibilidade
técnica e autorização do proprietário, não executa medição, probes ou inferência e
não realiza eleição econômica: preço e desempenho não elegem nem excluem o provedor
escolhido. Provedor com múltiplas variantes é recusado por ambiguidade com a lista
de `routableId` elegíveis e autorizados; slug desconhecido, endpoint sem identidade
canônica comprovada, incompatível ou fora do escopo autorizado é recusado sem
gravar. A seleção manual aplica o mesmo pin exclusivo (`openrouterPinnedEndpointId`),
preserva privacidade, retenção, quantização e `ignore`/`only`, e recusa quando a
projeção do pin retornaria indisponível. `detail` acrescenta apenas fatos oficiais
disponíveis (endpoint canônico, protocolo, instância, escopo, preferências
efetivas, tarifas, métricas e persistência) e deixa explícito que não houve
benchmark de inferência nem homologação de performance.

A referência operacional é a **mediana de TODO o universo elegível** com
métricas oficiais válidas, calculada ANTES de qualquer redução de finalistas
(`referenceThroughput` e `referenceLatency`). Os limites eliminatórios aplicados
antes da seleção são: throughput P50 a partir de 70% da mediana
(`ENDPOINT_CHOICE_MIN_THROUGHPUT_RATIO`) e disponibilidade 24h de pelo menos 99%
(`ENDPOINT_CHOICE_MIN_UPTIME_1D_PERCENT`). A latência P50 oficial não é
eliminatória: entra com o peso do perfil aplicado na pontuação de custo-benefício
(5% em `medium`, 1% em `low`, 10% em `high`) e como desempate documentado. Endpoint sem métrica oficial válida não tem desempenho
comprovado e não é finalista. Cache desconhecido nunca vira zero.

A eleição ordena os candidatos que passaram pelos limites pela **pontuação de
custo-benefício**, uma média geométrica ponderada calculada em
`src/common/endpoint-cost-benefit.ts`:

`P = 100 × (Kr / K)^wc × (V / Vr)^wv × (Lr / L)^wl`

onde `K` é o custo efetivo em USD por milhão de tokens de entrada
(`projectedCostUsd × 1.000.000 / projection.inputTokens`), `V` é o throughput
P50 oficial (tok/s), `L` é a latência P50 oficial (s), e as referências fixas
são `Kr = 0,01 USD`, `Vr = 100 tok/s` e `Lr = 1 s`. As referências não dependem
dos concorrentes: incluir ou excluir um candidato não altera a pontuação de
outro. O cache não tem peso próprio — seu benefício já está no custo efetivo
projetado e não é contabilizado duas vezes. Endpoints comprovadamente gratuitos
(`K = 0`) formam uma categoria prioritária, ordenada pela combinação ponderada
de velocidade e latência, nunca por pontuação infinita. A pontuação é comparada
em precisão integral (sem margem percentual arbitrária); arredondamento existe
apenas na apresentação.

Os expoentes vêm de um perfil nomeado, fixo e centralizado em
`endpoint-cost-benefit.ts`: internamente `balanced` (padrão: custo 60%, velocidade
35%, latência 5%), `power` (custo 35%, velocidade 55%, latência 10%) e `economic`
(custo 80%, velocidade 19%, latência 1%), expostos publicamente como `medium`,
`high` e `low`, respectivamente. A fórmula e as referências fixas não mudam entre
perfis; apenas os pesos. `/openrouter-adjust [low|medium|high|<provider-slug>] [detail]`
seleciona o perfil daquela invocação (sem argumento, `medium`); os aliases
históricos `economic`, `balanced` e `power` continuam aceitos sem alterar o
resultado e o relatório exibe apenas a nomenclatura nova. `/endpoint-choice` usa
`balanced`. Argumento sintaticamente inválido ou conflitante é recusado sem medir,
consultar ou gravar. O relatório declara o perfil aplicado e o peso de latência
vigente. Endpoints gratuitos mantêm a proporção velocidade/latência do perfil
normalizada (`medium` 87,5%/12,5%; `low` 95%/5%; `high` ≈84,6%/15,4%).

Empates matemáticos de pontuação desempatam, nesta ordem: menor custo efetivo
(`K`), maior throughput P50 oficial, menor latência P50 oficial, maior
disponibilidade 24h e identificador canônico. Preço nunca compensa endpoint
incompatível ou desempenho inadequado, e os limites operacionais obrigatórios
(throughput e disponibilidade) continuam sendo critérios anteriores à pontuação.
Métricas ausentes, zero ou inválidas são evidência insuficiente, nunca zero;
custo desconhecido nunca vira custo zero.

A projeção usa o perfil de consumo observado do projeto quando existe; sem ele,
usa o cenário sintético declarado de 100 milhões de tokens de entrada e 1 milhão
de saída, com cenários de cache hit de 0%, 90% e 95% (`ENDPOINT_SYNTHETIC_*`).
O cenário sintético é unidade de projeção, nunca consumo real, e aparece
identificado no relatório. Endpoint sem tarifa de leitura de cache tem a entrada
cobrada pela tarifa normal, nunca com desconto presumido; preço desconhecido
nunca vira zero.

A apresentação dos três comandos (`/openrouter-adjust`, `/endpoint-choice`,
`/endpoint-measure`) instrumenta os mesmos fatos que a eleição consumiu, sem
recalcular custos nem consultar provedores: base econômica (perfil observado ou
cenário sintético, requisições encontradas/válidas, mínimo exigido e janela de
amostragem), cenário projetado (entrada, saída, aproveitamento de cache e
volume sem cache), proveniência do cache (histórico do projeto, hipótese
sintética ou observação do endpoint, nunca confundidos), composição do custo
(entrada sem cache, leitura/escrita de cache e saída, com o total produzido uma
única vez pela autoridade econômica), funil de validação (considerados,
planejados, testados, aprovados, reprovados, não testados e chamadas) e
comparação com o endpoint configurado, o mais barato e o mais rápido. A
pontuação de custo-benefício (e o custo efetivo por milhão de tokens de
entrada) aparece no resultado e nas linhas de comparação; o desempate só é
nomeado quando um empate matemático de pontuação o exigiu, e um
candidato não testado é apresentado como não testado, nunca como reprovado.
`/openrouter-adjust detail` (eleição automática) e `/endpoint-choice detail` mostram
os detalhes técnicos (protocolo, modelo no wire, identidade interna, tarifas por
token, timestamps e fingerprint da base econômica); `/openrouter-adjust <provider-slug> detail`
mostra apenas os fatos oficiais da seleção manual.

Exclusivamente informativo, o relatório do `/openrouter-adjust` acrescenta uma
estimativa de custo diário condicionada ao perfil econômico e ao aproveitamento
de cache usados na eleição, sem interferir na eleição. A base é o consumo médio
diário de tokens de entrada do modelo no projeto atual, consultado uma única vez
em `budget_calls` (`.dscode/state.db`) nos últimos sete dias completos UTC, sem
o dia corrente e sem carregar o histórico em memória. São considerados apenas
registros com telemetria válida (`cache_hit_tokens`, `cache_miss_tokens` e
`output_tokens` inteiros não negativos; entrada = cache lida + cache miss +
escrita de cache > 0), agrupados por dia. A média diária `N` é o total de
tokens de entrada observados dividido pelos dias com uso válido; o custo diário
de cada endpoint é `K × N / 1.000.000`, usando o mesmo `K` (custo efetivo por
milhão de tokens de entrada) e o mesmo `N` para o endpoint anterior e o
selecionado, com precisão integral e arredondamento apenas na apresentação. A
estimativa observada exige ao menos 2 dias completos válidos e 5 registros
válidos; sem histórico suficiente, o relatório apresenta o cenário comparativo
`Custo/100M tokens` (`N = 100.000.000`), explicitando que não é consumo
observado. O modo `detail` mostra período analisado, dias válidos, registros
válidos e descartados, tokens acumulados, média calculada, custo efetivo por
milhão, método e limitações da estimativa. Custos desconhecidos permanecem
desconhecidos e nunca viram zero.

A validação funcional é limitada por orçamento: os três melhores candidatos
preliminares, até três adicionais apenas quando nenhum dos primeiros foi
validado, e no máximo 6 candidatos x 2 probes = 12 chamadas. Cada candidato
recebe uma resposta textual determinística e um segundo probe funcional (tool
calling quando o runtime o exige; resposta estruturada caso contrário). A
validação usa a **rota real** do runtime: o mesmo protocolo (Responses ou Chat
Completions), o mesmo identificador de modelo transmitido (incluindo a
transformação do gateway DeepSeek), a base URL, a credencial, o reasoning
efetivo, as ferramentas e `require_parameters: true`, com `order`/`only`
exclusivos e `allow_fallbacks: false`. HTTP 200 não basta: o stream precisa
provar um terminal válido, a atribuição do endpoint e uma resposta correta.
Somente candidatos validados podem ser eleitos; qualquer falha, resposta
incorreta, amostra não atribuída ou execução cancelada/parcial deixa o
candidato fora da eleição e preserva a configuração anterior.

A eleição identifica a base de evidência que a produziu: instante da eleição,
instante/estado da validação consumida, janela do perfil de consumo e um digest
(`factsFingerprint`) das tarifas, bases de preço, faixas aplicadas, promoções,
workload projetado e métricas oficiais. Assim, um vencedor que muda sem nova
medição é atribuído à evidência que realmente mudou (preço, perfil ou
desempenho oficial), nunca a uma segunda interpretação do mesmo algoritmo.

Requisitos conhecidos do runtime são elegibilidade: quando o runtime envia tools
ou reasoning, o endpoint precisa declarar suporte (`tools`/`reasoning` em
`supported_parameters`) e contexto suficiente para os workloads. Quantizações só
são restringidas quando o dono as declarou.

A autorização original do dono (`only`/`ignore`/`quantizations` e demais
preferências de `openrouterCustomPrefs`) é aplicada antes da classificação e da
formação dos lotes: o universo classificado é o mesmo que pode ser medido. O pin
persistido (`openrouterPinnedEndpointId` + `openrouterPinProvenance`) nunca é
confundido com uma restrição original: uma nova invocação explícita reavalia as
alternativas permitidas pela configuração original. Os três comandos
(`/endpoint-choice`, `/endpoint-measure`, `/openrouter-adjust`) resolvem a mesma
conta efetivamente selecionada pelo usuário, incluindo a seleção temporária de
Chat autorizada para a próxima ativação (consultada sem ser consumida). O
destino da escrita é o documento proprietário da conta (global ou local), nunca
o escopo do esquema. Evidências de medição guardam a proveniência da
conta/rota (conta, revisão de credencial, protocolo, modelo no wire, reasoning e
escopo do dono), sem segredos: evidência de outra conta com o mesmo `modelId`
nunca confirma a eleição, e registros antigos sem proveniência permanecem
visíveis como históricos, sem eleger.

O identificador persistido é exatamente o identificador roteável que foi
validado: o slug do provedor quando ele identifica um único endpoint do modelo,
ou o identificador completo devolvido pela API (base igual ao slug do provedor)
quando o provedor expõe mais de uma variante. Variantes são validadas
separadamente e cada amostra só conta para a variante que a resposta comprovar;
identidade insuficiente preserva a configuração anterior.

No armazenamento, `openrouterCustomPrefs` preserva as listas originais do
proprietário (`only`, `ignore`, `order`); a projeção efetiva para o wire deriva
`order`/`only` do pin exclusivo com `allow_fallbacks: false` e
`require_parameters: true`, mantendo `data_collection`, `zdr`, `quantizations` e
os demais campos. Nenhum outro modelo, provedor ou configuração global é alterado.
Enquanto essa rota exclusiva estiver em vigor, a recuperação automática do DsCode
não transfere a requisição para outra instância, modelo, provedor ou endpoint:
retry e retomada de stream no MESMO endpoint continuam permitidos, e o erro real
é apresentado quando ele fica indisponível.

Se a medição não eleger um vencedor, ou se houver cancelamento/conflito antes da
gravação, a configuração vigente é preservada. A seleção passa a valer na próxima
vez que a configuração for resolvida para uma nova ativação de sessão/requisição;
a requisição em andamento não é alterada. Repetir o comando atualiza a seleção
(não há confirmação adicional; a invocação explícita é a autorização).

**Identidade, proteção e estabilidade da eleição.** O endpoint vigente é
resolvido por uma única autoridade canônica (`resolveConfiguredEndpoint`), sem
busca por primeiro resultado nem dependência da ordem de enumeração do catálogo.
O resultado distingue: ausência de endpoint exclusivo, identidade inequívoca,
identidade ambígua (slug de provedor com múltiplos endpoints, regiões,
quantizações ou modalidades) e endpoint ausente do catálogo atual. Identidade
ambígua ou desconhecida nunca é fabricada: a substituição é bloqueada e a
configuração é preservada.

Quando o endpoint vigente é elegível, operacionalmente comparável e tem custo
projetado, ele entra na validação funcional da eleição dentro do teto inalterado
de 6 candidatos e 12 chamadas (3 no primeiro lote, até 3 no segundo), sem
duplicidade por identidade canônica. O plano de validação que a medição executa é
o mesmo que a eleição considera como planejado. O segundo lote só é ativado
quando o primeiro não aprova ninguém, ou quando o vigente é o único aprovado e
o segundo lote contém candidatos classificados à frente dele; quando não pode
mudar a decisão, não é executado.

Um endpoint vigente elegível e aprovado não é substituído por concorrente
dominado (sem vantagem relevante nos critérios de desempate e com desvantagem
comprovada em pelo menos um), por candidato não validado, por ficar fora de um
recorte arbitrário de candidatos ou por diferença apenas no identificador
canônico (nesse caso o vigente é mantido, preservando a identidade de roteamento
e de cache). Um concorrente com pontuação de custo-benefício estritamente
maior e validado pode ser eleito com justificativa explícita; quando as
pontuações são matematicamente equivalentes, o endpoint vigente é preservado
e os desempates documentados ordenam apenas os demais candidatos.

Inadequação comprovada não ganha exceção: disponibilidade 24h abaixo de 99%,
throughput abaixo de 70% da mediana ou ineligibilidade excluem o vigente e a
eleição busca um candidato aprovado, mesmo mais caro, explicando a restrição
violada. Latência oficial não exclui o vigente: ela entra na pontuação de
custo-benefício (peso do perfil aplicado) e nos desempates. Evidência insuficiente preserva: um
vigente operacionalmente adequado com custo projetado desconhecido, ou com
métricas oficiais ausentes/incompatíveis, não é substituído — ausência de
evidência não é vantagem comprovada de um concorrente. Nenhum candidato aprovado
também preserva a configuração.

A medição registra os fatos reais dos lotes (`planned`, `firstBatch`,
`secondBatch`, `extensionActivated`, `tested`, `approved`, `rejected`,
`inconclusive`, `untested`, `calls`, `stoppedAfterApproval`). O registro de
medição versão 3 ganhou o campo opcional `validation`; registros anteriores sem
o campo continuam legíveis e não fabricam os fatos. "Encerramento antecipado"
só aparece quando o segundo lote foi planejado e não executado porque já havia
aprovados; quando o segundo lote rodou, o relatório declara isso. Candidato
inconclusivo não é contado como reprovado, e candidato não testado é
`validation-not-run`, nunca reprovado.

O relatório de `/openrouter-adjust` e `/endpoint-choice` mostra por que o
endpoint anterior foi mantido ou substituído — identidade resolvida, métricas
observadas e os limites realmente aplicados pela eleição, situação da validação
funcional e a restrição violada — e, quando houve substituição, o impacto com
sinal correto (custo, throughput e latência). Os limites apresentados vêm da
autoridade (mediana do universo vezes a razão), nunca recalculados na
apresentação, e cada percentual tem um único responsável pelo símbolo `%`.

Limitação conhecida: o requisito rígido de 99% de disponibilidade permanece; não
há histerese em torno desse limite, então um endpoint que cruza repetidamente o
limite ainda pode oscilar. Uma política de histerese é decisão arquitetural
posterior. A independência financeira do runtime permanece intacta: a exceção
do ADR-054 continua restrita aos comandos de avaliação e configuração de
endpoint (ADR-047, ADR-054).

#### 5.1.1 `anthropicPromptCache` (direct Anthropic route)

One optional object per instance; every member is optional. Absent means the
route defaults: `strategy: "auto"` and `ttl: "5m"`.

| Member            | Values                                  | Notes                                                                                                                                                                                                                                                    |
| ----------------- | --------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `strategy`        | `auto` / `explicit` / `hybrid` / `none` | `auto` sends the single top-level automatic breakpoint. `explicit` marks up to four stable blocks and never spends the automatic slot. `hybrid` marks up to three blocks and leaves the fourth slot to the automatic breakpoint. `none` emits no marker. |
| `ttl`             | `5m` / `1h`                             | Breakpoint lifetime. Defaults to the API 5-minute TTL.                                                                                                                                                                                                   |
| `stablePrefixTtl` | `1h`                                    | Only valid with `strategy: "hybrid"` **and** `ttl: "5m"`: the stable head (tools, else system) keeps the 1-hour TTL while the growing tail stays on 5 minutes. Any other combination fails the strict load.                                              |

```json
{
  "modelInstances": {
    "opus-direct": {
      "name": "opus-direct",
      "modelId": "claude-opus-5-5",
      "provider": "anthropic",
      "apiKey": "aes256:...",
      "apiKeyEncrypted": true,
      "priority": 1,
      "anthropicPromptCache": {
        "strategy": "hybrid",
        "ttl": "5m",
        "stablePrefixTtl": "1h"
      }
    }
  }
}
```

Rules that configuration cannot change:

- a global `"cacheMode": "off"` prevails — an instance cannot re-enable markers
  the project disabled;
- `strategy: "none"` emits no marker for that instance even with caching on;
- at most four markers total; validated 1-hour markers precede the 5-minute ones;
- `stablePrefixTtl` is refused outside `hybrid` + `5m` instead of being silently
  dropped;
- the diagnostic log reports the **effective** strategy and TTL, never the
  requested one;
- prices, hit rates and latency never select a strategy, TTL, model, effort or
  compaction.

Native cache diagnostics (`diagnostics.previous_message_id`) is not part of this
contract: the member is rejected by the strict load on purpose, so a file never
configures a knob the runtime does not emit. `usage.cache_read_input_tokens > 0`
remains the only proof of a cache hit.

### 5.2 `modelPricing.<modelId>`

```json
{
  "inputPrice": 0.14,
  "outputPrice": 0.28,
  "cacheReadPrice": 0.0028,
  "contextTiers": [{ "thresholdTokens": 200000, "inputPrice": 0.28, "outputPrice": 0.56 }]
}
```

Prices are USD per million tokens. `contextTiers` is optional and must be
strictly ascending by `thresholdTokens`; an invalid order is rejected.

### 5.3 `mcpServers.<name>` (legacy, ignored — `MCP-LEGACY-IGNORED`)

Accepted by the strict settings load only so older files keep working. The value
is never validated and never inspected: the runtime never starts a server from
this map, and `<projectRoot>/.dscode/mcp.json` is the only editable MCP source
(see `docs/mcp.md`).

The table below is the historical shape, documented for reading old files only;
nothing in it is validated or used.

| Field           | Type             | Notes                                        |
| --------------- | ---------------- | -------------------------------------------- |
| `command`       | string           | Command field of the historical stdio entry. |
| `args`          | string[]         | Command arguments.                           |
| `env`           | object           | Environment for the server process.          |
| `type`          | `stdio` / `http` | Transport.                                   |
| `url`           | string           | HTTP endpoint.                               |
| `headers`       | object           | HTTP headers (tokens).                       |
| `disabled`      | boolean          | Skip startup.                                |
| `disabledTools` | string[]         | Hide specific tools.                         |

A project MCP server loaded from `.dscode/mcp.json` needs trust approval bound to
its effective configuration; the approval lives in the user-owned
`~/.dscode/mcp-trust.json` store and the legacy `trust.mcpServers` map above is
never read as authorization (see `docs/mcp.md`).

### 5.4 `engineEscalation`

```json
{
  "version": 1,
  "revision": 1,
  "schemes": {
    "coding": {
      "displayName": "Coding",
      "steps": [{ "instanceKey": "instance-a" }, { "instanceKey": "instance-b" }]
    }
  },
  "bindings": {
    "implement": { "schemeId": "coding", "defaultEffort": "deep" }
  }
}
```

- `revision` must increase on every change.
- Steps must be unique and reference existing instances.
- `defaultEffort` and `stepEfforts` use `fast`, `balanced`, `deep`, `max`.
- Invalid references or an invalid scheme reject the whole settings load.

### 5.5 `modelPreset`

```json
{ "id": "economico", "instanceKeys": ["instance-a", "instance-b"] }
```

`instanceKeys` must be non-empty and unique.

### 5.6 `sdd.validationExecution`

```json
{
  "sdd": {
    "validationExecution": {
      "allowTrustedLocalExecution": true,
      "requiredCapabilities": ["process-execution", "read-confinement"]
    }
  }
}
```

Absent means `legacy` behavior (the pre-policy path). Present and valid attaches
a durable trust policy re-read on every process start. Present but invalid fails
closed to `untrusted`; it never falls back to host execution.

### 5.7 `costOptimization`

```json
{
  "costOptimization": {
    "enabled": true,
    "mode": "shadow",
    "dryRun": true,
    "decisionLog": { "enabled": true, "maxEntries": 500 },
    "openaiBatch": { "enabled": false, "pollIntervalMs": 30000 }
  }
}
```

### 5.8 `docs`

```json
{
  "docs": {
    "enabled": "auto",
    "maxSearchesPerTask": 3,
    "maxResults": 5,
    "cacheTtlHours": 24,
    "exaApiKey": "..."
  }
}
```

---

## 6. Environment variables and precedence

The project file is the single source of configuration for model routing,
endpoints and LLM credentials. The runtime does **not** merge `~/.dscode/settings.json`
or `DEEPCODE_*` variables into that project snapshot (`docs` inherits from the
user-level layer through `resolveDocsServiceSettings()` as described in
section 1). `DEEPCODE_*` and `DEEPCODE_ENGINE_*` are only honored by the legacy
resolver used in tests. `EXA_API_KEY`, when set, keeps precedence over the Exa key
declared in settings for WebSearch and DocsSearch.

Inside the file, the field form wins over the `env` form:

| Setting     | Field                  | Fallback                    |
| ----------- | ---------------------- | --------------------------- |
| Model       | `model`                | `env.MODEL`                 |
| Base URL    | —                      | `env.BASE_URL`              |
| Thinking    | `thinkingEnabled`      | `env.THINKING_ENABLED`      |
| Reasoning   | `reasoningEffort`      | `env.REASONING_EFFORT`      |
| Temperature | `temperature`          | `env.TEMPERATURE`           |
| Max tokens  | `maxTokens`            | `env.MAX_TOKENS`            |
| Notify      | `notify`               | `env.NOTIFY`                |
| Debug log   | `debugLogEnabled`      | `env.DEBUG_LOG_ENABLED`     |
| Telemetry   | `telemetryEnabled`     | `env.TELEMETRY_ENABLED`     |
| Repository  | `repositoryVisibility` | `env.REPOSITORY_VISIBILITY` |
| Locale      | `locale`               | `env.LOCALE`                |

`env` also accepts arbitrary keys; the resolved map is handed to the provider
clients.

---

## 7. Recipes

**Pin a model and a credential**

```json
{ "model": "deepseek-flash", "modelInstance": "work" }
```

**Use a cheaper default with a higher output cap**

```json
{ "model": "deepseek-flash", "maxTokens": 262144, "reasoningEffort": "high" }
```

**Auto-approve the tools you trust**

```json
{
  "trust": {
    "tools": {
      "bash": { "approved": true, "approvedAt": "2026-01-01T00:00:00.000Z" }
    }
  }
}
```

**Read an external directory** — no configuration needed

```json
{ "trustedReadRoots": ["/srv/shared/docs"] }
```

Reads accept any path the process can read. `trustedReadRoots` above is
accepted for compatibility and only labels the audit entry; omitting it does not
block the read.

**Enable autonomous SDD correction**

```json
{ "sdd": { "autonomousCorrection": true } }
```

**Allow validation to run on the host**

```json
{
  "sdd": {
    "validationExecution": { "allowTrustedLocalExecution": true }
  }
}
```

**Diagnose a TUI cache problem**

```json
{ "cacheMode": "strict" }
```

---

## 8. Security and guard rails

- `settings.json` holds encrypted credentials; `.dscode/.gitignore` excludes it and it must never
  be committed.
- A model turn cannot modify the file: structured writes, snapshot restores
  and shell commands that name it are denied, and a widened trust decision
  never takes effect without a restart. git operations — `switch`, `checkout`,
  `branch -d`, `reset`, `restore`, `stash`, `merge`, `rebase`, `pull`,
  `read-tree`, `update-index` — are never blocked by this guard; git belongs to
  the user. The user edits the file directly.
- Read tools are not confined to the project root: any path the process can
  read is readable by the agent (the same reach `bash` already has). Mutation
  is absolutely confined — writes, edits, batches, patches and extracts to a
  path outside the project root are rejected. `trustedReadRoots` never
  authorizes writes.
- Unknown top-level keys are ignored, not merged. Keep the file sparse.

---

## 9. Legacy and compatibility keys

| Key                              | Status                                                                                                                                                    |
| -------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `engines`                        | Deprecated; use `modelInstances`.                                                                                                                         |
| `mcpServers`                     | Legacy; accepted by the strict load and ignored. Configure servers in `.dscode/mcp.json`.                                                                 |
| `migration.legacyGlobalImported` | One-shot credential-import marker kept for compatibility.                                                                                                 |
| `sdd.stageEffortCap`             | Active; default `off`. With `high`, the per-stage reasoning-effort ceiling is applied on the SDD execution path; with `off` or absent, no cap is applied. |

> **Migration note.** Three keys this table used to list as "accepted, no current
> consumer" were removed from the schema: the adversarial-auditor toggle, the
> visual-coding flash mode and the roadmap protection switch. No runtime
> component ever read the first two, so declaring them configured nothing; the
> roadmap protection switch was retired because the roadmap is directly editable
> by the agent (quality improvements and spec status changes), so the guard it
> gated no longer exists. A `settings.json` that still carries one is rejected
> by the strict-object load as an unknown key, with the existing "did you mean…?"
> suggestion naming it. The action is to delete the leftover key from the file;
> there is no behavior to preserve. The roadmap resolution switch and the two
> SDD isolation/governance switches remain accepted and are documented in §4.7.

---

## Referência de Configurações

Uma linha por caminho folha editável derivado de `deepcodingSettingsSchema`. `Tipo` e `Default efetivo` são tokens literais comparados com a resolução de produção (`resolveProjectSettingsSnapshot(null)`); `—` significa valor resolvido ausente e `""` significa string vazia.

| Chave                                                   | Finalidade                                                                                             | Tipo                                                                     | Default efetivo  | Valores permitidos                                                 | Local na UI | Comando alternativo | Requisito de provedor | Escopo  | Precedência   | Reinício | Impacto   |
| ------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------ | ---------------- | ------------------------------------------------------------------ | ----------- | ------------------- | --------------------- | ------- | ------------- | -------- | --------- |
| `agent.maxIterations`                                   | Número máximo de iterações do agente por turno                                                         | number                                                                   | 250              | inteiro 1–10000                                                    | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `allowContributorModelsWithDataUsePolicy`               | Permitir modelos contribuidores com política de uso de dados                                           | boolean                                                                  | false            | true, false                                                        | geração     | —                   | —                     | projeto | arquivo       | não      | segurança |
| `budget.dailyLimit`                                     | Custo estimado máximo por dia                                                                          | number                                                                   | —                | número                                                             | cache       | /budget             | —                     | projeto | arquivo       | não      | custo     |
| `budget.monthlyLimit`                                   | Custo estimado máximo por mês                                                                          | number                                                                   | —                | número                                                             | cache       | /budget             | —                     | projeto | arquivo       | não      | custo     |
| `cacheMode`                                             | Estratégia de cache de prompt usada pelo provedor                                                      | enum(off, aware, strict)                                                 | aware            | off, aware, strict                                                 | cache       | —                   | —                     | projeto | arquivo       | não      | custo     |
| `costOptimization.decisionLog.enabled`                  | Registrar decisões de otimização de custo                                                              | boolean                                                                  | —                | true, false                                                        | cache       | —                   | —                     | projeto | arquivo       | não      | custo     |
| `costOptimization.decisionLog.maxEntries`               | Número máximo de entradas no log de decisões                                                           | number                                                                   | —                | inteiro 1–10000                                                    | cache       | —                   | —                     | projeto | arquivo       | não      | custo     |
| `costOptimization.dryRun`                               | Avaliar otimizações de custo sem aplicá-las                                                            | boolean                                                                  | —                | true, false                                                        | cache       | —                   | —                     | projeto | arquivo       | não      | custo     |
| `costOptimization.enabled`                              | Ativar otimização automática de custo                                                                  | boolean                                                                  | —                | true, false                                                        | cache       | —                   | —                     | projeto | arquivo       | não      | custo     |
| `costOptimization.mode`                                 | Estratégia de otimização de custo                                                                      | enum(off, shadow, active)                                                | —                | off, shadow, active                                                | cache       | —                   | —                     | projeto | arquivo       | não      | custo     |
| `costOptimization.openaiBatch.completionWindow`         | Janela de conclusão solicitada para lotes da OpenAI                                                    | literal(24h)                                                             | —                | 24h                                                                | cache       | —                   | —                     | projeto | arquivo       | não      | custo     |
| `costOptimization.openaiBatch.enabled`                  | Ativar processamento em lote da OpenAI                                                                 | boolean                                                                  | —                | true, false                                                        | cache       | —                   | —                     | projeto | arquivo       | não      | custo     |
| `costOptimization.openaiBatch.maxPollAttempts`          | Número máximo de consultas a lotes                                                                     | number                                                                   | —                | inteiro ≥ 1                                                        | cache       | —                   | —                     | projeto | arquivo       | não      | custo     |
| `costOptimization.openaiBatch.maxRetryAttempts`         | Número máximo de repetições de lotes                                                                   | number                                                                   | —                | inteiro ≥ 0                                                        | cache       | —                   | —                     | projeto | arquivo       | não      | custo     |
| `costOptimization.openaiBatch.pollIntervalMs`           | Intervalo em milissegundos entre consultas ao lote                                                     | number                                                                   | —                | inteiro ≥ 1000                                                     | cache       | —                   | —                     | projeto | arquivo       | não      | custo     |
| `debugLogEnabled`                                       | Gravar logs de depuração                                                                               | boolean                                                                  | false            | true, false                                                        | interface   | —                   | —                     | projeto | arquivo > env | sim      | nenhum    |
| `docs.cacheTtlHours`                                    | Horas que um resultado de busca de docs permanece em cache                                             | number                                                                   | —                | inteiro 1–168                                                      | cache       | —                   | —                     | projeto | arquivo       | não      | custo     |
| `docs.enabled`                                          | Ativar busca de documentação                                                                           | enum(off, ask, auto)                                                     | —                | off, ask, auto                                                     | memória     | /docs-search        | —                     | projeto | arquivo       | não      | custo     |
| `docs.exaApiKey`                                        | Chave de API Exa usada por WebSearch e DocsSearch                                                      | string                                                                   | —                | texto                                                              | memória     | —                   | exa                   | projeto | arquivo       | não      | segurança |
| `docs.maxResults`                                       | Número máximo de resultados por busca de docs                                                          | number                                                                   | —                | inteiro 1–10                                                       | memória     | —                   | —                     | projeto | arquivo       | não      | custo     |
| `docs.maxSearchesPerTask`                               | Número máximo de buscas de docs por tarefa                                                             | number                                                                   | —                | inteiro 1–10                                                       | memória     | —                   | —                     | projeto | arquivo       | não      | custo     |
| `engineEscalation.bindings.prompt.schemeId`             | Esquema de escalonamento usado nas etapas de prompt                                                    | string                                                                   | —                | texto                                                              | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.audit.defaultEffort`     | Esforço padrão da etapa de auditoria SDD                                                               | enum(fast, balanced, deep, max)                                          | —                | fast, balanced, deep, max                                          | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.audit.schemeId`          | Esquema de escalonamento usado na etapa de auditoria SDD                                               | string                                                                   | —                | texto                                                              | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.audit.stepEfforts`       | Substituições de esforço por etapa da auditoria SDD                                                    | object                                                                   | —                | objeto                                                             | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.implement.defaultEffort` | Esforço padrão da etapa de implementação SDD                                                           | enum(fast, balanced, deep, max)                                          | —                | fast, balanced, deep, max                                          | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.implement.schemeId`      | Esquema de escalonamento usado na etapa de implementação SDD                                           | string                                                                   | —                | texto                                                              | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.implement.stepEfforts`   | Substituições de esforço por etapa da implementação SDD                                                | object                                                                   | —                | objeto                                                             | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.new.defaultEffort`       | Esforço padrão da etapa new do SDD                                                                     | enum(fast, balanced, deep, max)                                          | —                | fast, balanced, deep, max                                          | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.new.schemeId`            | Esquema de escalonamento usado na etapa new do SDD                                                     | string                                                                   | —                | texto                                                              | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.new.stepEfforts`         | Substituições de esforço por etapa da etapa new do SDD                                                 | object                                                                   | —                | objeto                                                             | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.plan.defaultEffort`      | Esforço padrão da etapa plan do SDD                                                                    | enum(fast, balanced, deep, max)                                          | —                | fast, balanced, deep, max                                          | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.plan.schemeId`           | Esquema de escalonamento usado na etapa plan do SDD                                                    | string                                                                   | —                | texto                                                              | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.plan.stepEfforts`        | Substituições de esforço por etapa da etapa plan do SDD                                                | object                                                                   | —                | objeto                                                             | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.review.defaultEffort`    | Esforço padrão da etapa de revisão SDD                                                                 | enum(fast, balanced, deep, max)                                          | —                | fast, balanced, deep, max                                          | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.review.schemeId`         | Esquema de escalonamento usado na etapa de revisão SDD                                                 | string                                                                   | —                | texto                                                              | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.bindings.sdd.review.stepEfforts`      | Substituições de esforço por etapa da revisão SDD                                                      | object                                                                   | —                | objeto                                                             | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.revision`                             | Revisão da configuração de escalonamento de engines                                                    | number                                                                   | —                | inteiro ≥ 1                                                        | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.schemes`                              | Esquemas de escalonamento de engines declarados                                                        | unknown                                                                  | —                | objeto por esquema                                                 | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engineEscalation.version`                              | Versão da configuração de escalonamento de engines                                                     | literal(1)                                                               | —                | 1                                                                  | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `engines`                                               | Credenciais por provedor obsoletas; modelInstances vence                                               | object                                                                   | {}               | objeto                                                             | geração     | —                   | —                     | projeto | arquivo       | não      | segurança |
| `env`                                                   | Variáveis de ambiente aplicadas ao processo                                                            | object                                                                   | {}               | mapa texto→texto                                                   | avançado    | —                   | —                     | projeto | arquivo       | sim      | segurança |
| `failoverEnabled`                                       | Ativar failover de modelos                                                                             | boolean                                                                  | true             | true, false                                                        | geração     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `githubToken`                                           | Token usado nas integrações com o GitHub                                                               | string                                                                   | —                | texto                                                              | avançado    | —                   | —                     | projeto | arquivo       | não      | segurança |
| `locale`                                                | Idioma da interface e das mensagens                                                                    | enum(en, pt, es)                                                         | —                | en, pt, es                                                         | interface   | —                   | —                     | projeto | arquivo > env | sim      | nenhum    |
| `maxTokens`                                             | Número máximo de tokens por resposta do modelo                                                         | number                                                                   | 131072           | inteiro > 0                                                        | geração     | —                   | —                     | projeto | arquivo > env | não      | custo     |
| `mcpServers`                                            | Mapa legado aceito e ignorado; servidores ficam em mcp.json                                            | unknown                                                                  | —                | não validado                                                       | avançado    | —                   | —                     | projeto | arquivo       | sim      | segurança |
| `memory.collapseWhitespace`                             | Colapsar espaços em branco repetidos nos turnos de memória                                             | boolean                                                                  | true             | true, false                                                        | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.compression`                                    | Compactar turnos de memória armazenados                                                                | enum(zstd, brotli)                                                       | zstd             | zstd, brotli                                                       | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.compressionLevel`                               | Nível de compactação dos turnos de memória                                                             | number                                                                   | 10               | inteiro 1–22                                                       | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.dedupeRepeatedLines`                            | Remover linhas repetidas dos turnos de memória                                                         | boolean                                                                  | true             | true, false                                                        | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.enabled`                                        | Ativar memória da conversa                                                                             | boolean                                                                  | true             | true, false                                                        | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.maxAssistantCharsPerTurn`                       | Máximo de caracteres do assistente armazenados por turno                                               | number                                                                   | 8000             | inteiro 100–50000                                                  | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.maxContextChars`                                | Máximo de caracteres do contexto de memória                                                            | number                                                                   | 30000            | inteiro 100–200000                                                 | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.maxDiffCharsPerTurn`                            | Máximo de caracteres de diff armazenados por turno                                                     | number                                                                   | 8000             | inteiro 100–50000                                                  | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.maxStderrCharsPerTurn`                          | Máximo de caracteres de stderr armazenados por turno                                                   | number                                                                   | 6000             | inteiro 100–50000                                                  | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.maxStdoutCharsPerTurn`                          | Máximo de caracteres de stdout armazenados por turno                                                   | number                                                                   | 4000             | inteiro 100–50000                                                  | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.maxTurnFiles`                                   | Número máximo de arquivos de turno armazenados                                                         | number                                                                   | 500              | inteiro 1–10000                                                    | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.maxUserCharsPerTurn`                            | Máximo de caracteres do usuário armazenados por turno                                                  | number                                                                   | 6000             | inteiro 100–50000                                                  | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.mode`                                           | Estratégia de retenção de memória                                                                      | enum(turn-transcript)                                                    | turn-transcript  | turn-transcript                                                    | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.recentTurns`                                    | Número de turnos recentes mantidos no contexto                                                         | number                                                                   | 10               | inteiro 1–100                                                      | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.storeTurnTranscripts`                           | Armazenar transcrições completas dos turnos                                                            | boolean                                                                  | true             | true, false                                                        | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `memory.stripAnsi`                                      | Remover sequências ANSI da saída armazenada                                                            | boolean                                                                  | true             | true, false                                                        | memória     | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `migration.legacyGlobalImported`                        | Indica se configurações globais legadas foram importadas                                               | boolean                                                                  | —                | true, false                                                        | avançado    | —                   | —                     | projeto | arquivo       | sim      | nenhum    |
| `model`                                                 | Modelo padrão usado pela sessão                                                                        | string                                                                   | deepseek-v4-pro  | texto                                                              | geração     | /model              | —                     | projeto | arquivo > env | não      | custo     |
| `modelInstance`                                         | Chave da instância de modelo selecionada                                                               | string                                                                   | ""               | texto                                                              | geração     | /model              | —                     | projeto | arquivo       | não      | custo     |
| `modelInstances`                                        | Instâncias de modelo declaradas                                                                        | object                                                                   | {}               | objeto                                                             | geração     | /model              | —                     | projeto | arquivo       | não      | segurança |
| `modelPreset.id`                                        | Identificador do preset de modelo ativo                                                                | enum(economico, qualidade, local-first, openrouter-resilient, sdd-heavy) | —                | economico, qualidade, local-first, openrouter-resilient, sdd-heavy | geração     | —                   | —                     | projeto | arquivo       | não      | custo     |
| `modelPreset.instanceKeys`                              | Chaves de instância incluídas no preset de modelo                                                      | string[]                                                                 | —                | texto[] não vazio e único                                          | geração     | —                   | —                     | projeto | arquivo       | não      | custo     |
| `modelPricing`                                          | Substituições de preço por modelo                                                                      | object                                                                   | —                | objeto                                                             | geração     | —                   | —                     | projeto | arquivo       | não      | custo     |
| `notify`                                                | Preferências de notificação                                                                            | string                                                                   | —                | texto                                                              | interface   | —                   | —                     | projeto | arquivo > env | não      | nenhum    |
| `openaiGpt56Prompt`                                     | Usar a variante de prompt GPT-5.6                                                                      | boolean                                                                  | false            | true, false                                                        | geração     | —                   | openai                | projeto | arquivo       | não      | nenhum    |
| `openaiGpt56Telemetry`                                  | Ativar telemetria do GPT-5.6                                                                           | boolean                                                                  | false            | true, false                                                        | interface   | —                   | openai                | projeto | arquivo       | não      | nenhum    |
| `openaiImageDetailTiers`                                | Níveis de detalhe de imagem usados nos modelos OpenAI                                                  | boolean                                                                  | false            | true, false                                                        | geração     | —                   | openai                | projeto | arquivo       | não      | custo     |
| `openaiMultiAgent`                                      | Ativar modo multiagente da OpenAI                                                                      | boolean                                                                  | false            | true, false                                                        | geração     | —                   | openai                | projeto | arquivo       | não      | custo     |
| `openaiNativeCodingTools`                               | Ativar ferramentas nativas de código da OpenAI                                                         | boolean                                                                  | true             | true, false                                                        | geração     | —                   | openai                | projeto | arquivo       | não      | nenhum    |
| `openaiNativeCompaction`                                | Ativar compactação nativa de contexto da OpenAI                                                        | boolean                                                                  | false            | true, false                                                        | cache       | —                   | openai                | projeto | arquivo       | não      | custo     |
| `openaiNativeCompactionProfile`                         | Perfil usado na compactação nativa de contexto                                                         | enum(cost, balanced, quality)                                            | —                | cost, balanced, quality                                            | cache       | —                   | openai                | projeto | arquivo       | não      | custo     |
| `openaiNativeWebSearch`                                 | Ativar busca web nativa da OpenAI                                                                      | boolean                                                                  | false            | true, false                                                        | memória     | —                   | openai                | projeto | arquivo       | não      | custo     |
| `openaiParallelToolCalls`                               | Permitir chamadas paralelas de ferramentas                                                             | boolean                                                                  | false            | true, false                                                        | geração     | —                   | openai                | projeto | arquivo       | não      | nenhum    |
| `openaiProgrammaticToolAllowlist`                       | Ferramentas permitidas na chamada programática                                                         | string[]                                                                 | —                | texto[]                                                            | geração     | —                   | openai                | projeto | arquivo       | não      | nenhum    |
| `openaiProgrammaticToolCalling`                         | Ativar chamada programática de ferramentas                                                             | boolean                                                                  | false            | true, false                                                        | geração     | —                   | openai                | projeto | arquivo       | não      | nenhum    |
| `openaiProgrammaticToolDenylist`                        | Ferramentas bloqueadas na chamada programática                                                         | string[]                                                                 | —                | texto[]                                                            | geração     | —                   | openai                | projeto | arquivo       | não      | nenhum    |
| `openaiPromptCache`                                     | Ativar cache de prompt da OpenAI                                                                       | boolean                                                                  | false            | true, false                                                        | cache       | —                   | openai                | projeto | arquivo       | não      | custo     |
| `openaiPromptCacheMode`                                 | Estratégia de cache de prompt da OpenAI                                                                | enum(implicit, explicit)                                                 | —                | implicit, explicit                                                 | cache       | —                   | openai                | projeto | arquivo       | não      | custo     |
| `openaiPromptCachePrewarm`                              | Pré-aquecer o cache de prompt da OpenAI                                                                | boolean                                                                  | false            | true, false                                                        | cache       | —                   | openai                | projeto | arquivo       | não      | custo     |
| `openaiPromptCacheTtl`                                  | TTL do cache; no GPT-6.2 Sol oficial, 12h vale só para o prefixo durável                               | enum(30m, 12h)                                                           | —                | 30m, 12h                                                           | cache       | —                   | openai                | projeto | arquivo       | não      | custo     |
| `openaiReasoningExtensions`                             | Ativar extensões de raciocínio da OpenAI                                                               | boolean                                                                  | true             | true, false                                                        | geração     | —                   | openai                | projeto | arquivo       | não      | nenhum    |
| `openaiResponsesNativeConversationState`                | Usar estado nativo da conversa na API Responses                                                        | boolean                                                                  | false            | true, false                                                        | geração     | —                   | openai                | projeto | arquivo       | não      | nenhum    |
| `openaiResponsesProtocolFoundation`                     | Ativar a base do protocolo da API Responses                                                            | boolean                                                                  | true             | true, false                                                        | geração     | —                   | openai                | projeto | arquivo       | não      | nenhum    |
| `openaiResponsesServiceTier`                            | Nível de serviço usado pela API Responses                                                              | boolean                                                                  | false            | true, false                                                        | geração     | —                   | openai                | projeto | arquivo       | não      | custo     |
| `openaiResponsesWebSocket`                              | Ativar transporte WebSocket para a API Responses                                                       | boolean                                                                  | false            | true, false                                                        | geração     | —                   | openai                | projeto | arquivo       | não      | nenhum    |
| `openaiSkillsNativeSurface`                             | Ativar a superfície nativa de skills                                                                   | boolean                                                                  | false            | true, false                                                        | geração     | —                   | openai                | projeto | arquivo       | não      | nenhum    |
| `openaiToolSearch`                                      | Ativar busca de ferramentas da OpenAI                                                                  | boolean                                                                  | false            | true, false                                                        | geração     | —                   | openai                | projeto | arquivo       | não      | nenhum    |
| `openrouterResponsesApi`                                | Usar a API Responses através do OpenRouter                                                             | boolean                                                                  | true             | true, false                                                        | geração     | —                   | openrouter            | projeto | arquivo       | não      | nenhum    |
| `permissions.allow`                                     | Chamadas de ferramentas permitidas sem confirmação                                                     | array                                                                    | []               | escopos[]                                                          | avançado    | —                   | —                     | projeto | arquivo       | não      | segurança |
| `permissions.ask`                                       | Chamadas de ferramentas que exigem confirmação                                                         | array                                                                    | []               | escopos[]                                                          | avançado    | —                   | —                     | projeto | arquivo       | não      | segurança |
| `permissions.defaultMode`                               | Modo de permissão padrão                                                                               | enum(allowAll, askAll)                                                   | allowAll         | allowAll, askAll                                                   | avançado    | —                   | —                     | projeto | arquivo       | não      | segurança |
| `permissions.deny`                                      | Chamadas de ferramentas bloqueadas                                                                     | array                                                                    | []               | escopos[]                                                          | avançado    | —                   | —                     | projeto | arquivo       | não      | segurança |
| `reasoningContext`                                      | Contexto passado aos modelos de raciocínio                                                             | enum(auto, current_turn, all_turns)                                      | —                | auto, current_turn, all_turns                                      | geração     | —                   | —                     | projeto | arquivo       | não      | custo     |
| `reasoningEffort`                                       | Esforço de raciocínio para modelos compatíveis                                                         | enum(none, minimal, low, medium, high, max, xhigh)                       | max              | none, minimal, low, medium, high, max, xhigh                       | geração     | —                   | —                     | projeto | arquivo > env | não      | custo     |
| `reasoningMemory`                                       | Escolhas de raciocínio lembradas por modelo                                                            | object                                                                   | {}               | objeto                                                             | geração     | —                   | —                     | projeto | arquivo       | não      | custo     |
| `reasoningMemoryByTarget`                               | Memória de raciocínio versionada por alvo (tupla serializada)                                          | object                                                                   | {}               | objeto                                                             | geração     | —                   | —                     | projeto | arquivo       | não      | custo     |
| `reasoningMode`                                         | Modo de raciocínio para modelos compatíveis                                                            | enum(standard, pro)                                                      | —                | standard, pro                                                      | geração     | —                   | —                     | projeto | arquivo       | não      | custo     |
| `reasoningSummary`                                      | Incluir resumos de raciocínio nas respostas                                                            | enum(auto, concise, detailed)                                            | —                | auto, concise, detailed                                            | geração     | —                   | —                     | projeto | arquivo       | não      | custo     |
| `repositoryVisibility`                                  | Visibilidade usada nas proteções do repositório                                                        | enum(public, private)                                                    | private          | public, private                                                    | interface   | —                   | —                     | projeto | arquivo > env | não      | segurança |
| `roadmapResolutionMode`                                 | Como o roadmap é resolvido                                                                             | enum(tolerant, exact)                                                    | tolerant         | tolerant, exact                                                    | interface   | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `sdd.autonomousCorrection`                              | Permitir correção autônoma nas etapas SDD                                                              | boolean                                                                  | —                | true, false                                                        | avançado    | /spec-pipe          | —                     | projeto | arquivo       | não      | nenhum    |
| `sdd.cascade`                                           | Registra intenção de cascata; roteamento vem de sdd.profile                                            | boolean                                                                  | —                | true, false                                                        | avançado    | /sdd cascade        | —                     | projeto | arquivo       | não      | nenhum    |
| `sdd.cloudModel`                                        | Modelo em nuvem usado nas etapas SDD                                                                   | string                                                                   | —                | texto                                                              | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `sdd.customProfile`                                     | Nome do perfil SDD personalizado                                                                       | unknown                                                                  | —                | objeto validado contra o catálogo                                  | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `sdd.depth`                                             | Profundidade de execução do SDD                                                                        | enum(light, standard, deep)                                              | —                | light, standard, deep                                              | avançado    | /sdd                | —                     | projeto | arquivo       | não      | nenhum    |
| `sdd.pendingStateHardening`                             | Reforçar o tratamento de estado pendente                                                               | boolean                                                                  | —                | true, false                                                        | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `sdd.profile`                                           | Perfil SDD ativo                                                                                       | enum(economic, balanced, quality, single, custom)                        | —                | economic, balanced, quality, single, custom                        | avançado    | /sdd                | —                     | projeto | arquivo       | não      | nenhum    |
| `sdd.profileSuggestionShown`                            | Indica se a sugestão de perfil já foi exibida                                                          | boolean                                                                  | —                | true, false                                                        | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `sdd.stageEffortCap`                                    | Esforço máximo permitido por etapa SDD                                                                 | enum(off, high)                                                          | —                | off, high                                                          | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `sdd.validationExecution.allowTrustedLocalExecution`    | Permitir que a validação SDD execute comandos locais confiáveis                                        | boolean                                                                  | —                | true, false                                                        | avançado    | —                   | —                     | projeto | arquivo       | não      | segurança |
| `sdd.validationExecution.requiredCapabilities`          | Capacidades exigidas para a execução da validação SDD                                                  | string[]                                                                 | —                | texto[] (máx. 16)                                                  | avançado    | —                   | —                     | projeto | arquivo       | não      | segurança |
| `sddActionableDiagnostics`                              | Emitir diagnósticos SDD acionáveis                                                                     | boolean                                                                  | —                | true, false                                                        | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `sddCompactProtocol`                                    | Usar o protocolo SDD compacto                                                                          | boolean                                                                  | true             | true, false                                                        | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `sddIsolatedRuntime`                                    | Executar o SDD em um runtime isolado                                                                   | boolean                                                                  | true             | true, false                                                        | avançado    | —                   | —                     | projeto | arquivo       | sim      | nenhum    |
| `sddLifecycleGovernance`                                | Ativar a governança do ciclo de vida SDD                                                               | boolean                                                                  | true             | true, false                                                        | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `sddPlanDeterministicValidation`                        | Usar validação determinística no spec-plan                                                             | boolean                                                                  | —                | true, false                                                        | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `sddPlanQualityGate`                                    | Ativar o gate de qualidade do spec-plan                                                                | boolean                                                                  | true             | true, false                                                        | avançado    | /spec-plan          | —                     | projeto | arquivo       | não      | nenhum    |
| `claudeCodeIntegration`                                    | Criar em .claude/ as skills do SDD quando o Claude Code for detectado                                                                | boolean                                                                  | true             | true, false                                                        | avançado    | abertura          | —                     | projeto | arquivo       | não      | nenhum    |
| `sddPromptSingleSource`                                 | Usar fonte única para os prompts SDD                                                                   | boolean                                                                  | true             | true, false                                                        | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `specPipelineTimeouts.eslint`                           | Tempo limite em milissegundos para o ESLint no pipeline                                                | number                                                                   | 120000           | inteiro (ms)                                                       | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `specPipelineTimeouts.test`                             | Tempo limite em milissegundos para testes no pipeline                                                  | number                                                                   | 120000           | inteiro (ms)                                                       | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `specPipelineTimeouts.tracer`                           | Tempo limite em milissegundos para o tracer no pipeline                                                | number                                                                   | 60000            | inteiro (ms)                                                       | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `specPipelineTimeouts.tsc`                              | Tempo limite em milissegundos para a checagem de tipos no pipeline                                     | number                                                                   | 120000           | inteiro (ms)                                                       | avançado    | —                   | —                     | projeto | arquivo       | não      | nenhum    |
| `telemetryEnabled`                                      | Ativar telemetria anônima                                                                              | boolean                                                                  | false            | true, false                                                        | interface   | —                   | —                     | projeto | arquivo > env | sim      | segurança |
| `temperature`                                           | Temperatura de amostragem                                                                              | number                                                                   | 0.3              | número 0–2                                                         | geração     | —                   | —                     | projeto | arquivo > env | não      | custo     |
| `terminalTitleTemplate`                                 | Modelo do título do terminal                                                                           | string                                                                   | DsCode - {{cwd}} | texto                                                              | interface   | —                   | —                     | projeto | arquivo       | sim      | nenhum    |
| `textVerbosity`                                         | Verbosidade das respostas do modelo                                                                    | enum(low, medium, high)                                                  | —                | low, medium, high                                                  | geração     | —                   | —                     | projeto | arquivo       | não      | custo     |
| `thinkingEnabled`                                       | Ativar pensamento estendido                                                                            | boolean                                                                  | true             | true, false                                                        | geração     | —                   | —                     | projeto | arquivo > env | não      | custo     |
| `trpp.enabled`                                          | Compressão TRPP da saída de ferramentas (consumida por `src/tools/executor.ts`; padrão efetivo `true`) | boolean                                                                  | —                | true, false                                                        | memória     | —                   | —                     | projeto | arquivo       | não      | custo     |
| `trust.mcpServers`                                      | Servidores MCP confiáveis sem confirmação                                                              | object                                                                   | —                | objeto                                                             | avançado    | —                   | —                     | projeto | arquivo       | sim      | segurança |
| `trust.tools`                                           | Ferramentas confiáveis sem confirmação                                                                 | object                                                                   | —                | objeto                                                             | avançado    | —                   | —                     | projeto | arquivo       | sim      | segurança |
| `trustedReadRoots`                                      | Raízes externas declaradas (compatibilidade; leitura não é confinada)                                  | string[]                                                                 | —                | texto[] (máx. 32)                                                  | interface   | —                   | —                     | projeto | arquivo       | sim      | nenhum    |
| `tui.contextSplit`                                      | Ativar o layout de contexto dividido                                                                   | boolean                                                                  | —                | true, false                                                        | interface   | —                   | —                     | projeto | arquivo       | sim      | nenhum    |
| `tui.visualVersion`                                     | Versão visual da TUI                                                                                   | enum(v2, v3)                                                             | —                | v2, v3                                                             | interface   | —                   | —                     | projeto | arquivo       | sim      | nenhum    |

**`max_price` (legado):** permanece legível em configurações existentes, mas
**não é enviado** ao OpenRouter em nenhuma rota ou perfil, e a UI apenas informa
seu valor. `sort: "price"` também é removido pela autoridade de política. Nenhum
limite financeiro restringe, seleciona ou interrompe uma execução (ADR-047).
