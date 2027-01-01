<div align="center">

**🌐 Language:** [Português](../../README.md) | English | [Español](README.es.md) | [简体中文](README.zh-Hans.md) | [हिन्दी](README.hi.md)

</div>

<br/>

<div align="center">
<br/>
<br/>
<p align="center">
  <img src='https://avatars.githubusercontent.com/u/118287711?s=200&v=4' width='100' alt="DsCode"/>
</p>
<h1>DsCode</h1>

[![][github-license-shield]][github-license-link]
[![][github-stars-shield]][github-stars-link]

**A coding assistant for your terminal, with multiple models and spec-driven development.**

<br/>
</div>

**DsCode** is a terminal-based AI coding assistant. You talk to models from **DeepSeek, OpenAI, Anthropic, Google Gemini, Z.AI GLM, Muse Spark, and local endpoints** — and it analyzes, suggests, reviews, and writes code in your project.

Beyond chat, DsCode brings a **Spec-Driven Development (SDD)** flow: you describe the goal, DsCode plans, implements and validates — and you decide when to ask for a formal audit.

---

> **User manual:** start with the [Usage guide](../manual/guia_en.md) or the [full manual](../manual/README_en.md) — journeys, recipes, Delivery-First flow and glossary. Inside the TUI, type `/manual` or press `?` and choose **Manual**; paths are shown relative to the DsCode installation.

## What makes DsCode unique

```mermaid
flowchart LR
    P["/spec-plan<br/>Plans"] --> N["/spec-new<br/>Creates specs"]
    N --> I["/spec-implement<br/>Implements"]
    I --> D["Delivered<br/>implemented"]
    D -. "optional, selective" .-> S["/spec-stabilize<br/>Reviews and fixes"]
    D -. "optional, on request" .-> T["/spec-test<br/>Audits and certifies"]
    T -- "Conformity proven" --> A["audited"]
    T -. "Findings feed the next /spec-plan" .-> P
```

| Capability           | What it does                                                                       | Why no other tool has it                                                     |
| -------------------- | ---------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| **SDD Pipeline**     | Delivery cycle: plan → create → implement, with optional explicit diagnostic audit | NONSTOP autonomy with deterministic gates — the LLM drafts, the code decides |
| **Multi-provider**   | DeepSeek, OpenAI, Anthropic, Google Gemini, Z.AI GLM, Muse Spark, local endpoints   | Switch providers without changing a single line of configuration             |
| **Skills as agents** | Isolated subagents with their own model, tools, and thinking                       | Each skill runs sandboxed — never pollutes the main context                  |
| **Native MCP**       | Connect databases, browsers, and external APIs                                     | Integrated across all 3 layers: skills, specs, and TUI                       |
| **Steering**         | Persistent rules the AI follows in every session                                   | Granular control: add, list, edit, and remove rules by position              |

---

## How DsCode's SDD works

DsCode's SDD exists to **deliver software**, not to collect formalities. It plans what is needed, implements, validates proportionally and ends with a clear result — even when pendings remain.

**NONSTOP is the normal behaviour.** A failing test, an unfound textual criterion or a document that diverged from the implementation does not, by itself, stop the work: it produces a diagnosis, one bounded correction when actionable, and the flow continues. Stopping is reserved for real impediments — security, permission, integrity, explicit user cancellation or an inability to run safely.

**Proportional validation.** While implementing, the agent runs focused checks and the tests tied to the change. No implementation invocation — `/spec-pipe` or a direct `/spec-implement` — runs the quality bundle, the directed suite or the task's declared commands as a closing step: the recorded fact is `not-applicable`, nothing is postponed and nothing is recovered at the end (ADR-032/ADR-039). Those commands remain available as explicit developer action (CI, pre-push hook) and inside `/spec-test`. To review and repair what was already delivered, use `/spec-stabilize`: it is **optional and selective** — use it on critical or complex specs, when a defect is suspected, or before auditing —, fixes and re-evaluates, and never certifies. The [Usage guide](../manual/guia_en.md) has the decision table.

**Shell approval before starting.** SDD stages run without being able to ask anything. If the shell is not yet approved in the project, DsCode asks **before** starting: allow it for this run, for the session or always in the project. If you deny it, SDD does not start.

**Three terminal results** for `/spec-pipe`:

| Result                    | Meaning                                                                                     |
| ------------------------- | ------------------------------------------------------------------------------------------- |
| `COMPLETED`               | Every task implemented and persisted, nothing pending                                       |
| `COMPLETED_WITH_WARNINGS` | Work delivered, with pendings, omitted checks or unfinished tasks clearly listed            |
| `BLOCKED`                 | Mandatory impediment — security, integrity, permission, cancellation or an unusable runtime |

None of the three depends on `audited`: the result describes the **implementation**. `/spec-pipe` runs `spec-new → spec-implement` and **delivers**; it never runs `/spec-test` automatically. Run `/spec-test <n>` for the independent audit: it is the only authority that grants `audited`, only with proven conformity; when it finds problems, it preserves `implemented` and writes a report `/spec-plan` can consume.

**You do not have to run `/spec-stabilize` on every delivered spec.** It is optional and selective: use it on critical or complex specs, when a defect is suspected, or before an important audit or release. When using both, stabilize before auditing — stabilization may change code and `/spec-test` must evaluate the final version.

**The pipe does not spend time certifying itself.** `/spec-pipe` runs neither the quality bundle, the directed suite nor the `validationCommands` a task declares: nothing is postponed, so nothing is recovered at the close, and the recorded fact is `not-applicable`. Textual criteria, unproven obligations and documentary contract drift are named pending items in the report: they never veto the delivery nor reopen a completed task. `/spec-test` keeps the rigorous audit; it never repairs code or reopens tasks, and not running it is never reported as an approval.

**One implementation policy.** `/spec-pipe` and a direct `/spec-implement` deliver under the same policy: no functional veto, no automatic certification, no quality bundle as a condition to advance. The invocation chooses orchestration (the pipe also runs `spec-new`), never rigor — same executor, same sealing authority, same durable state. Rigor belongs to `/spec-test`, the exclusive authority for `audited`, which runs only on explicit request.

**Stack agnostic.** Prettier, ESLint, TypeScript and npm are not universal requirements: validators follow the stack actually detected. .NET, Java, Python, Go, Rust, Delphi and others take the same path.

Normative detail: [AGENTS.md](../../AGENTS.md).

---

## Quick comparison

|                     | DsCode                     | GitHub Copilot | Cursor      | Claude Code       | Amazon Kiro     |
| ------------------- | -------------------------- | -------------- | ----------- | ----------------- | --------------- |
| **Terminal-native** | ✅ Native TUI              | ❌ IDE only    | ❌ IDE only | ✅ CLI            | ⚠️ IDE + CLI    |
| **Multi-provider**  | ✅ Multi-provider         | ❌ GitHub only | ⚠️ Limited  | ❌ Anthropic only | ❌ Bedrock only |
| **SDD Pipeline**    | ✅ Complete + auto-correct | ❌             | ❌          | ❌                | ✅ IDE-based    |
| **Skills/Agents**   | ✅ Isolated subagents      | ❌             | ⚠️ Rules    | ⚠️ Hooks          | ✅ Powers       |
| **Free**            | ✅ No cost                 | ⚠️ Limited     | ⚠️ Limited  | ⚠️ Credits        | ❌ Bedrock cost |

> **Amazon Kiro** is the closest competitor — both have SDD, Steering, and Skills. The difference: DsCode is **terminal-native, multi-provider, and free**; Kiro is **locked to Amazon Bedrock and charges for model usage**.

---

## Installation

Run one command. It needs neither administrator rights nor Node.js. Then open a new terminal, go to your project folder and type `dscode`.

**Windows (PowerShell):**

```powershell
irm https://raw.githubusercontent.com/andrelncampos/dscode-public/master/install.ps1 | iex
```

**Linux:**

```bash
curl -fsSL https://raw.githubusercontent.com/andrelncampos/dscode-public/master/install.sh | sh
```

It downloads the latest version, checks its SHA-256 and makes the `dscode` command available in any terminal, including for Claude Code. Running it again updates. To undo: `dscode --uninstall`.

**Install by hand.** Download the package from the **[releases page](https://github.com/andrelncampos/dscode-public/releases)** (Node.js 24+ is needed only for local builds, `npm run install:local`):

| System        | File                             |
| ------------- | -------------------------------- |
| Windows (x64) | `dscode-vX.Y.Z-windows-x64.zip`  |
| Linux (x64)   | `dscode-vX.Y.Z-linux-x64.tar.gz` |

Extract it to a permanent folder, open a terminal there and run `.\dscode --install` (Windows) or `./dscode --install` (Linux). In a new terminal, confirm the installation with `dscode --version` and `dscode --self-check`. DsCode checks for updates automatically on startup and only installs a package whose SHA-256 matches the release `checksums.txt`. **macOS:** no published binary or validation on that platform yet; use the local build.

For installation details, diagnostics and recovery, see the [Installation guide](../installation_en.md) ([Português](../installation.md)).

### Command line

| Use | What it does |
| --- | --- |
| `dscode` | Opens the interactive TUI in the current directory. |
| `dscode -p "<text>"` or `dscode --prompt "<text>"` | Opens the TUI with the prompt already filled in. |
| `dscode --continue` | Opens the last conversation of this project. |
| `dscode --run "<request>"` or `--run -` | Runs one request without opening the interface (CI, scripts); `-` reads the request from standard input. |
| `dscode --sdd <command>` | SDD checks and status for another agent, such as Claude Code. Uses no model and no key. |
| `dscode --quickstart` | Opens the interactive SDD pipeline tour directly. |
| `dscode --audit` | Safe audit mode: runs no shell commands and writes no files outside `.dscode`. |
| `dscode --install` | Makes the `dscode` command available in any terminal, without administrator rights. `--uninstall` undoes it. |
| `dscode --version` or `-v` | Prints version, Node and platform. |
| `dscode --self-check` | Verifies installed assets and validation providers. |
| `dscode --settings-lock-status` | Diagnoses the configuration locks (read-only). |
| `dscode --settings-lock-recover` | Recovers provably abandoned configuration locks. |
| `dscode --update` | Checks for updates and installs the latest one. |
| `dscode --help` or `-h` | Shows help with flags and TUI shortcuts. |

**Without the interface (`--run`).** Accepts a plain-text request, `/spec-pipe` or one SDD stage. The final answer goes to standard output and notices go to standard error. Nobody can approve anything during the run, so register the model and grant permissions beforehand, for example with `trust.tools.bash.approved = true` in `.dscode/settings.json`.

```bash
dscode --run "fix the failing test in src/sum.test.ts"
(echo "Review this diff:"; git diff) | dscode --audit --run -
```

With `--json`, standard output carries a single JSON object: `status` (`done`, `failed`, `not-configured` or `needs-answer`), `exitCode`, `answer`, `error`, `pending`, `sessionId`, `model`, `usage` and `durationMs`. `usage` is null for SDD stages.

**Test the registered models.** `dscode --run "/model-test-all"` makes one real request to each active account, in a temporary folder: read a file, write another one and answer. The provider bills these calls. To test only one, give its name: `"/model-test-all <account>"`.

**Day to day.** In `/model`, `T` turns tool calls on or off and `M` turns images on or off for the focused model; `X` deletes the registration (if it is global, other projects that use it have no model until they choose another one). When you save a key, DsCode checks with the provider whether it is accepted, without generating text or being billed; the registration is saved either way. While the model answers, type the next request and press `Enter`: it is queued and sent when the answer ends well. Editing the text takes it out of the queue.

Exit codes: `0` completed; `1` failed or invalid request; `2` no model configured; `3` it needed an answer or a permission, including shell approval for an SDD stage.

---

## First use

### 1. Configure your model

Run `dscode` inside your project. On first use, type `/model-add`; the form guides you (cloud, OpenRouter or local), puts your first model in use and stores the credential **encrypted** in `.dscode/settings.json`. Encryption prevents accidental plain-text exposure, but uses a key built into the product: treat `settings.json` as a secret file and do not share it. For help at any time, press `?` (shortcuts, commands and Manual) and use `/quickstart` for the guided tour.

Models, endpoints and LLM credentials always live in the project file; there is no global layer for them. The only exception is the external search service configuration (`docs`), which may be inherited from `~/.dscode/settings.json` when the project does not declare the block. See [configuration.md](../configuration.md).

### 2. Open your project and start

```bash
cd /path/to/your/project
dscode
```

### 3. Take the interactive tour

Type `/quickstart` for a guided tour. The AI demonstrates the SDD delivery flow by building a sample project — you learn by watching it run, not by reading documentation.

Or run `dscode --quickstart` to jump straight into the tour.

To go beyond the tour, open the [Usage guide](../manual/guia_en.md): it brings paths by goal, daily usage tips, when to move on, stabilize or audit, and frequently asked questions. The [full manual](../manual/README_en.md) is available inside the TUI via `/manual` or `?` → **Manual**.

---

## Use with Claude Code

You can switch between Claude Code and DsCode on the same project: for example, continue here with a cheaper model when the credit there runs out. The roadmap, the specs and the documents in `management/` are the same.

When it opens a project that has `management/roadmap.md`, DsCode looks for Claude Code on the computer (`~/.claude`) or in the project (`.claude/`). If it finds it, it creates:

- skills with the same names as the commands here: `/spec-plan`, `/spec-new`, `/spec-implement`, `/spec-pipe` and `/spec-list`;
- `.claude/rules/dscode.md`, with the rules for each document in `management/`;
- in `.claude/settings.json`, a block on reading the keys and conversations stored in `.dscode/`.

The skills call `dscode --sdd`, which gives the instructions of the stage, checks the result and only then changes the status. This uses no AI and no key, but the `dscode` command must work in the terminal; if it does not, run `dscode --install` once and reopen Claude Code. Each tool notes in `management/cross-session/handoff.md` where it stopped.

`/spec-test` and `/spec-stabilize` exist only in DsCode. Work on a spec with one tool at a time. A file you edit in `.claude/` is no longer updated by DsCode. To create nothing, use `"claudeCodeIntegration": false` in `.dscode/settings.json`.

## What you can do

| Task                     | Type in the prompt                                                   |
| ------------------------ | -------------------------------------------------------------------- |
| **Understand a project** | "Explain this project's architecture in 3 sentences."                |
| **Review code**          | "Review the last commit's changes before I push."                    |
| **Implement a feature**  | "Add email validation to the form in `src/form.ts`."                 |
| **Refactor**             | "Simplify the `processData()` function without changing behavior."   |
| **Investigate a bug**    | "Analyze this stack trace and find the root cause."                  |
| **Create tests**         | "Write unit tests for `validateUser()` in `src/validators.ts`."      |
| **Plan features**        | `/spec-plan` — describe what you want and the AI creates full specs. |
| **Create rules**         | `/steering-add always use TypeScript strict mode`                    |

---

## Essential commands

Type `/` in the prompt to see the main commands. Here are the ones you'll use most:

| Command                                      | Description                                                                                                                          |
| -------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| `/new`                                       | New conversation — resets context                                                                                                    |
| `/model`                                     | Switch between the configured models across providers                                                                                |
| `/quickstart`                                | Interactive SDD pipeline tour; the full guide is under `/manual` or `?` → Manual                                                  |
| `/spec-plan`                                 | Plan new features with specs                                                                                                         |
| `/spec-pipe <n>[,<n>...]`                    | SDD delivery: new → implement, one spec at a time in roadmap order (no automatic certification)                                      |
| [`/spec-test`](../spec-test_en.md)           | Optional, on request: independent diagnostic audit; grants `audited` only on proven conformity                                       |
| [`/spec-stabilize`](../spec-stabilize_en.md) | Optional and selective: reviews and fixes the delivered implementation until stable (with revalidated `proofs`); **never certifies** |
| `/init`                                      | Create `AGENTS.md` with instructions for the AI                                                                                      |
| `/steering-add`                              | Add a rule the AI follows in every session                                                                                           |
| `/budget`                                    | View project cost by model and timezone                                                                                              |
| `/context`                                   | View effective per-session/route context, limits, compaction, tokens, cost, and cache                                               |

> The `/` menu shows only the main commands. Type part of a name to find any other (e.g. `/notes`), press `?` on an empty prompt to see them all by group, or use `/manual` for the user manual.

---

## Skills and autonomous agents

`/skills` and `/skill` without arguments open the same **Skills Central** in the TUI: browse and search by name, description or keywords, inspect full instructions with scrolling, create/edit without YAML, import from a path (including spaces and quotes) or pasted content, duplicate, select for the next message, activate/deactivate in the conversation, delete with safe confirmation and refresh the catalog. The original document view repairs invalid skills, external edit conflicts are reported and never overwritten, and import analyzes before confirmation while warning about complementary resources (`scripts`, `mcp.json`) that are not copied or executed. Permanent templates and stacks stay protected; duplicating never transfers tools, credentials, trust, MCP or steering. Prompt text, images and selected skills are preserved across the Central, and textual `/skill` subcommands remain available.

Skills are Markdown guides that teach the AI to work in a specific way. DsCode loads skills from 3 sources:

| Location                           | Usage                                                                                                                |
| ---------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| `templates/skills/` (built-in)     | 6 built-in skills — 3 permanent ones always loaded in the canonical prefix (`karpathy-guidelines`, `project-structure`, `sdd-workflow`); the rest on demand; permanent names are reserved and cannot be replaced by a local skill |
| `./.dscode/skills/<name>/SKILL.md` | Project skills (highest precedence)                                                                                  |
| `./.agents/skills/<name>/SKILL.md` | Project skills (compatibility)                                                                                       |

Skills can run as **autonomous agents** (`mode: agent`) — each with its own model, tools, and thinking, executing in a sandbox without polluting the main context.

```yaml
# Example: .agents/skills/reviewer/SKILL.md
name: reviewer
description: Reviews code for bugs and improvements
mode: agent
model: deepseek-flash
tools: [read, grep, glob, bash]
```

Fields recognized in the `SKILL.md` frontmatter:

| Field | Required | Values | Effect |
| --- | --- | --- | --- |
| `name` | no | text | Displayed name; defaults to the folder name. |
| `description` | no | text | Purpose shown in the selector; it never activates the skill by itself. |
| `keywords` | no | list of words/phrases | Explicit auto-activation triggers (whole word/phrase, case- and accent-insensitive). |
| `inclusion` | no | `auto` (default) or `manual` | `manual` keeps the skill out of automatic loading; it enters only when you select it with `/skills`. |
| `mode` | no | `prompt` (default) or `agent` | `agent` runs the skill as an isolated subagent. |
| `tools` | yes in `mode: agent` | non-empty list | Tools available to the subagent. Invalid configuration is diagnosed and the skill becomes unavailable (never silently converted to `prompt`); an unknown tool produces a skill error. |
| `model` | no | id or instance key | Declared subagent model; the active matrix resolves the executing instance and a mismatch becomes a diagnostic. |
| `thinking` | no | `enabled` or `disabled` | Subagent thinking preference; a mismatch is diagnosed without rejecting execution. |
| `maxTurns` | no | positive integer | Subagent turn limit (default 50). |
| `timeout` | no | positive integer (ms) | Subagent maximum time (default 300000). |
| `steering` | no | list of MCP policy rules | Each rule has the form `- MCP: <action> mcp__<pattern>`, with action `allow`, `ask` or `deny`, applied while the skill is loaded. |

The skill folder may also contain a local `mcp.json` in the same `{ "servers": { ... } }` shape; those servers exist only while the skill is active, never override the explicit project configuration and are removed when the last skill is deactivated (see [mcp.md](../mcp.md)).

**Lifecycle and management.** Auto skills activate on the canonical name or a declared keyword (whole phrase, Unicode/accent/case normalized); manual skills activate via `/skills`, `#name` or `/skill enable <name>`. `isLoaded` means instructions are effectively active in that session's context, never mere discovery. `/skill disable <name>` stops the instructions on later requests without deleting history, isolated per session (SDD technical sessions do not inherit conversation skills or MCP). Manage skills with `/skill list`, `/skill show <name>`, `/skill create <name> [description]`, `/skill edit <name>`, `/skill import <path>`, `/skill enable|disable <name>`, `/skill delete <name> --confirm` and `/skill refresh`; creation/import write only under `./.dscode/skills/` and deletion requires explicit confirmation. Agent skills receive the full `SKILL.md` body separated from metadata, only declared tools, and only their own MCP servers; the matrix remains the effective model/thinking authority. Stack commands: `/stack-list`, `/stack-db <sqlserver|postgres|mysql>` and `/stack-init <name>` (creates a project-local skill, never writes to install directories).

---

## Security

| Practice                                  | Why                                                          |
| ----------------------------------------- | ------------------------------------------------------------ |
| **Review commands before allowing**       | The AI may suggest `rm`, `sudo`, or network access           |
| **Commit before large tasks**             | `git reset --hard` undoes everything if something goes wrong |
| **Review diffs**                          | DsCode shows every change — the AI can make mistakes         |
| **Never commit or share `settings.json`**          | It contains your API key (the `.dscode/.gitignore` created by DsCode already excludes it)  |
| **Use a separate branch for experiments** | `git checkout -b ai-experiment` before risky changes         |

> **Reads are not protected.** The AI can read any local file the process can open, and what it reads is sent to the configured model — including files such as `.env`. To require confirmation or block reads, set the `read-in-cwd` scope in `permissions` (denying it also blocks every shell command); see [permission_en.md](../permission_en.md). Writes stay confined to the project.

Permission scopes and confirmation prompt options are described in [permission.md](../permission.md); turn-end script notification is in [notify.md](../notify.md).

---

## License and origin

**DsCode is distributed under the MIT License.** The binaries and other public artifacts may be used, copied, redistributed, modified, sublicensed, and sold without royalties — for personal, academic, professional, or commercial use.

DsCode is closed-source software with executable distributions made available under the MIT License. The source code of DsCode's specific modifications is not part of the public distribution. For this reason, DsCode is not presented as open source software.

**MIT permissions (distributed binaries):**

- ✅ Personal, academic, professional, and commercial use
- ✅ Redistribution and mirroring
- ✅ Sublicensing and resale
- ✅ Inclusion in products and scientific artifacts
- ✅ Benchmarking and publication of results
- ✅ Modification of distributed artifact, where technically possible

This project derives from [DeepCode (lessweb/deepcode-cli)](https://github.com/lessweb/deepcode-cli), originally licensed under MIT. The original copyright notice is preserved in [LICENSE](../../LICENSE) and [NOTICE](../../NOTICE). See [THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md) for the full list of components and licenses.

---

## Official channels

| Channel      | Link                                                                                                       |
| ------------ | ---------------------------------------------------------------------------------------------------------- |
| **GitHub**   | [github.com/andrelncampos/dscode-public](https://github.com/andrelncampos/dscode-public)                                 |
| **Releases** | [github.com/andrelncampos/dscode-public/releases](https://github.com/andrelncampos/dscode-public/releases) |
| **Issues**   | [github.com/andrelncampos/dscode-public/issues](https://github.com/andrelncampos/dscode-public/issues)                   |

⚠️ Install DsCode **only** from the official channels above. Do not trust versions from third-party sites.

---

<!-- LINK GROUP -->

[github-license-link]: https://github.com/andrelncampos/dscode-public/blob/master/LICENSE
[github-license-shield]: https://img.shields.io/github/license/andrelncampos/dscode-public?color=4d6BFE&labelColor=black&style=flat-square
[github-stars-link]: https://github.com/andrelncampos/dscode-public/stargazers
[github-stars-shield]: https://img.shields.io/github/stars/andrelncampos/dscode-public?color=yellow&labelColor=black&style=flat-square
