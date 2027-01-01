<div align="center">

**🌐 语言:** [Português](../../README.md) | [English](README.en.md) | [Español](README.es.md) | 简体中文 | [हिन्दी](README.hi.md)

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

**终端编程助手，支持多种模型和规范驱动开发。**

<br/>
</div>

**DsCode** 是一个运行在终端中的 AI 编程助手。你可以与来自 **DeepSeek、OpenAI、Anthropic、Google Gemini、Z.AI GLM、Muse Spark 和本地端点** 的模型对话 — 它会分析、建议、审查和编写你项目中的代码。

除聊天外，DsCode 还提供**规范驱动开发（SDD）**流程：你描述目标，DsCode 负责规划、实现和验证 — 何时进行正式审计由你决定。

---

> **用户手册：** 请从 [Usage guide（英文）](../manual/guia_en.md) 或 [完整手册（英文）](../manual/README_en.md) 开始；在 TUI 中输入 `/manual` 或按 `?` 并选择 **Manual**。

## DsCode 的独特之处

```mermaid
flowchart LR
    P["/spec-plan<br/>规划"] --> N["/spec-new<br/>创建规范"]
    N --> I["/spec-implement<br/>实现"]
    I --> D["交付<br/>implemented"]
    D -. "可选，选择性" .-> S["/spec-stabilize<br/>审查并修正"]
    D -. "可选，按请求" .-> T["/spec-test<br/>审计与认证"]
    T -- "符合性已证明" --> A["audited"]
    T -. "发现作为下一次 /spec-plan 的输入" .-> P
```

| 能力             | 功能                                                         | 为什么没有其他工具拥有                          |
| ---------------- | ------------------------------------------------------------ | ----------------------------------------------- |
| **SDD 流水线**   | 交付周期：规划 → 创建 → 实现，可选显式诊断审计               | NONSTOP 自主与确定性质量门 — LLM 起草，代码决定 |
| **多供应商**     | DeepSeek、OpenAI、Anthropic、Google Gemini、Z.AI GLM、Muse Spark、本地端点 | 无需更改任何配置即可切换供应商                  |
| **技能作为代理** | 拥有独立模型、工具和 thinking 的隔离子代理                   | 每个技能在沙箱中运行 — 不污染主上下文           |
| **原生 MCP**     | 连接数据库、浏览器和外部 API                                 | 跨 3 层集成：技能、规范和 TUI                   |
| **Steering**     | AI 在每个会话中遵循的持久规则                                | 细粒度控制：按位置添加、列出、编辑和移除规则    |

---

## DsCode 的 SDD 如何工作

DsCode 的 SDD 旨在**交付软件**，而不是堆积形式。它只规划必要的部分，实施、按比例验证，并以明确的结果结束——即使仍有未完成项。

**NONSTOP 是默认行为。** 一个失败的测试、一个未找到的文本判据，或与实现不一致的文档，本身不会中断工作：它们会产生诊断，在可操作时进行一次有界修正，然后继续。停止只保留给真正的阻碍：安全、权限、完整性、用户显式取消，或无法安全执行。

**按比例验证。** 实施过程中，代理执行局部检查和与改动相关的测试。任何实现调用——`/spec-pipe` 或直接的 `/spec-implement`——都不在收尾时运行质量包、定向测试套件或任务声明的命令：记录的事实是 `not-applicable`，没有延后，收尾时也不恢复任何内容（ADR-032/ADR-039）。这些命令仍可作为开发者的显式操作（CI、pre-push hook）在 `/spec-test` 中运行。要审查和修正已交付的工作，可使用 `/spec-stabilize`：它是**可选且选择性**的——用于关键或复杂的规范、怀疑存在缺陷时，或审计之前——会修正并重新评估，且从不认证。决策表见 [Usage guide](../manual/guia_en.md)。

**启动前批准 shell。** SDD 阶段运行时无法提问。如果项目尚未批准 shell，DsCode 会在启动**之前**询问：可以仅允许本次运行、本会话，或在该项目中始终允许。如果拒绝，SDD 不会启动。

`/spec-pipe` 的**三种终态结果**：

| 结果                      | 含义                                                     |
| ------------------------- | -------------------------------------------------------- |
| `COMPLETED`               | 所有任务已实现并持久化，无待办                           |
| `COMPLETED_WITH_WARNINGS` | 已交付工作，并清楚列明未完成项、已跳过的检查或未完成任务 |
| `BLOCKED`                 | 强制阻碍——安全、完整性、权限、取消或运行环境不可用       |

三者都不依赖 `audited`：结果描述的是**实现**。`/spec-pipe` 执行 `spec-new → spec-implement` 并**交付**；它不会自动运行 `/spec-test`。需要独立审计时请运行 `/spec-test <n>`：它是唯一能授予 `audited` 的权威，且仅在符合性得到证明时授予；发现问题时，它保留 `implemented` 并写出 `/spec-plan` 可消费的报告。

**流水线不会浪费时间自我认证。** `/spec-pipe` 既不运行质量包，也不运行定向测试套件，也不运行任务声明的 `validationCommands`：没有延后，因此收尾时不恢复任何内容，记录的事实是 `not-applicable`。文本判据、未证明的义务和文档漂移会作为具名待办进入报告：它们不会否决交付，也不会重开已完成的任务。`/spec-test` 保留严格审计；它不修复代码，也不重开任务；未运行它绝不被表述为批准。

**统一实现策略。** `/spec-pipe` 与直接的 `/spec-implement` 在相同的策略下交付：没有功能性否决，没有自动认证，也不以质量包作为推进条件。调用选择的是编排（pipe 也执行 `spec-new`），而不是严格程度——同一执行器、同一封存权威、同一持久状态。严格性属于 `/spec-test`，它是 `audited` 的唯一权威，仅在显式请求时运行。

**技术栈无关。** Prettier、ESLint、TypeScript 和 npm 不是通用要求：验证器依据实际检测到的技术栈选择。.NET、Java、Python、Go、Rust、Delphi 等走同一路径。

规范细节：[AGENTS.md](../../AGENTS.md)。

---

## 快速对比

|                | DsCode             | GitHub Copilot | Cursor    | Claude Code     | Amazon Kiro     |
| -------------- | ------------------ | -------------- | --------- | --------------- | --------------- |
| **终端原生**   | ✅ 原生 TUI        | ❌ 仅 IDE      | ❌ 仅 IDE | ✅ CLI          | ⚠️ IDE + CLI    |
| **多供应商**   | ✅ 多供应商        | ❌ 仅 GitHub   | ⚠️ 有限   | ❌ 仅 Anthropic | ❌ 仅 Bedrock   |
| **SDD 流水线** | ✅ 完整 + 自动修正 | ❌             | ❌        | ❌              | ✅ 基于 IDE     |
| **技能/代理**  | ✅ 隔离子代理      | ❌             | ⚠️ 规则   | ⚠️ Hooks        | ✅ Powers       |
| **免费**       | ✅ 无费用          | ⚠️ 有限        | ⚠️ 有限   | ⚠️ 积分         | ❌ Bedrock 费用 |

> **Amazon Kiro** 是最接近的竞争对手 — 两者都有 SDD、Steering 和 Skills。区别在于：DsCode 是**终端原生、多供应商且免费**；Kiro **锁定在 Amazon Bedrock 并按模型使用量收费**。

---

## 安装

运行一条命令。不需要管理员权限，也不需要 Node.js。然后打开新终端，进入你的项目文件夹并输入 `dscode`。

**Windows (PowerShell):**

```powershell
irm https://raw.githubusercontent.com/andrelncampos/dscode-public/master/install.ps1 | iex
```

**Linux:**

```bash
curl -fsSL https://raw.githubusercontent.com/andrelncampos/dscode-public/master/install.sh | sh
```

它会下载最新版本、校验 SHA-256，并让 `dscode` 命令在任何终端中可用，Claude Code 也能使用。再次运行即可更新。撤销：`dscode --uninstall`。

**手动安装。** 从 **[发布页面](https://github.com/andrelncampos/dscode-public/releases)** 下载软件包：

| 系统          | 文件                             |
| ------------- | -------------------------------- |
| Windows (x64) | `dscode-vX.Y.Z-windows-x64.zip`  |
| Linux (x64)   | `dscode-vX.Y.Z-linux-x64.tar.gz` |

解压到一个固定文件夹，在其中打开终端并运行 `.\dscode --install`（Windows）或 `./dscode --install`（Linux）。DsCode 在启动时自动检查更新。

### 命令行

| 用法 | 作用 |
| --- | --- |
| `dscode` | 在当前目录打开交互式 TUI。 |
| `dscode -p "<text>"` 或 `dscode --prompt "<text>"` | 打开 TUI，并预填提示内容。 |
| `dscode --continue` | 打开此项目的上一次对话。 |
| `dscode --run "<请求>"` 或 `--run -` | 不打开界面执行一个请求（CI、脚本）；`-` 从标准输入读取请求。 |
| `dscode --sdd <command>` | 为其他代理（如 Claude Code）提供 SDD 检查和状态。不使用模型，也不需要密钥。 |
| `dscode --quickstart` | 直接打开 SDD 流水线互动教程。 |
| `dscode --audit` | 安全审计模式：不执行 shell 命令，也不在 `.dscode` 之外写入文件。 |
| `dscode --install` | 让 `dscode` 命令在任何终端中可用，无需管理员权限。`--uninstall` 可撤销。 |
| `dscode --version` 或 `-v` | 显示版本、Node 和平台。 |
| `dscode --self-check` | 校验已安装的资源和验证提供方。 |
| `dscode --settings-lock-status` | 诊断配置锁（只读）。 |
| `dscode --settings-lock-recover` | 恢复已证实被遗弃的配置锁。 |
| `dscode --update` | 检查更新并安装最新版本。 |
| `dscode --help` 或 `-h` | 显示包含参数和 TUI 快捷键的帮助。 |

**无界面运行（`--run`）。** 接受文本请求、`/spec-pipe` 或一个 SDD 阶段。最终回答写入标准输出，提示写入标准错误。运行期间无人可以批准操作，因此请事先配置模型并授予权限，例如在 `.dscode/settings.json` 中设置 `trust.tools.bash.approved = true`。

```bash
dscode --run "修复 src/sum.test.ts 中失败的测试"
(echo "请审查这个 diff："; git diff) | dscode --audit --run -
```

使用 `--json` 时，标准输出只包含一个 JSON 对象：`status`（`done`、`failed`、`not-configured` 或 `needs-answer`）、`exitCode`、`answer`、`error`、`pending`、`sessionId`、`model`、`usage` 和 `durationMs`。SDD 阶段的 `usage` 为 null。

**测试已登记的模型。** `dscode --run "/model-test-all"` 会在临时文件夹中向每个启用的账户发出一次真实请求：读取一个文件、写入另一个文件并回答。提供商会对这些调用收费。只测试一个时，请提供名称：`"/model-test-all <账户>"`。

**日常使用。** 在 `/model` 中，`T` 开启或关闭所选模型的 tool calls，`M` 开启或关闭图片支持；`X` 删除登记（如果是全局登记，使用它的其他项目在选择新模型之前将没有模型）。保存密钥时，DsCode 会向提供商确认密钥是否被接受，不生成文本，也不产生费用；无论结果如何，登记都会保存。模型回答时，可以输入下一个请求并按 `Enter`：它会排队，并在回答正常结束后发送。编辑文本会将其移出队列。

退出码：`0` 完成；`1` 失败或请求无效；`2` 未配置模型；`3` 需要回答或权限，包括 SDD 阶段所需的 shell 批准。

---

## 首次使用

### 1. 配置你的模型

在项目中运行 `dscode`。首次使用时输入 `/model-add`；表单会引导你（云端、OpenRouter 或本地），让第一个模型直接投入使用，并将凭据**加密**保存到 `.dscode/settings.json`。加密可避免意外的明文泄露，但使用的是产品内置密钥：请将 `settings.json` 视为机密文件，不要分享。随时按 `?`（快捷键、命令和 Manual）获取帮助，并使用 `/quickstart` 参加引导教程。

模型、端点和 LLM 凭据始终保存在项目文件中；它们没有全局层。唯一的例外是外部搜索服务配置（`docs`），当项目未声明该块时，可从 `~/.dscode/settings.json` 继承。参见 [configuration.md](../configuration.md)。

### 2. 打开项目并启动

```bash
cd /你的/项目/路径
dscode
```

### 3. 参加互动教程

输入 `/quickstart` 参加教程。AI 通过构建示例项目演示 SDD 交付流程 — 你通过观察运行来学习，而不是阅读文档。

或运行 `dscode --quickstart` 直接进入教程。

要进一步了解，请打开 [Usage guide](../manual/guia_en.md)：其中包含按目标的路径、日常使用技巧、何时推进、稳定或审计，以及常见问题。完整手册可在 TUI 中通过 `/manual` 或 `?` → **Manual** 查看。

---

## 与 Claude Code 配合使用

你可以在同一个项目中交替使用 Claude Code 和 DsCode：例如，当那边的额度用完时，在这里用更便宜的模型继续。路线图、规格以及 `management/` 中的文档都是同一份。

打开包含 `management/roadmap.md` 的项目时，DsCode 会在电脑（`~/.claude`）或项目（`.claude/`）中查找 Claude Code。如果找到，就会创建：

- 与这里的命令同名的技能：`/spec-plan`、`/spec-new`、`/spec-implement`、`/spec-pipe` 和 `/spec-list`；
- `.claude/rules/dscode.md`，包含 `management/` 中每个文档的规则；
- 在 `.claude/settings.json` 中，禁止读取保存在 `.dscode/` 里的密钥和对话。

这些技能调用 `dscode --sdd`，由它给出该阶段的说明、检查结果，然后才更改状态。这不使用 AI，也不需要密钥，但终端中必须能运行 `dscode` 命令；如果不能，请运行一次 `dscode --install` 并重新打开 Claude Code。每个工具都会在 `management/cross-session/handoff.md` 中记录停在哪里。

`/spec-test` 和 `/spec-stabilize` 仅存在于 DsCode 中。同一个规格一次只用一个工具处理。你在 `.claude/` 中编辑过的文件，DsCode 不再更新。若不想创建任何文件，请在 `.dscode/settings.json` 中使用 `"claudeCodeIntegration": false`。

## 你可以做什么

| 任务         | 在提示框中输入                                                |
| ------------ | ------------------------------------------------------------- |
| **理解项目** | "用 3 句话解释这个项目的架构。"                               |
| **审查代码** | "在我推送之前审查最后一次提交的更改。"                        |
| **实现功能** | "在 `src/form.ts` 的表单中添加邮箱验证。"                     |
| **重构**     | "简化 `processData()` 函数，不改变其行为。"                   |
| **调查错误** | "分析这个堆栈跟踪并找到根本原因。"                            |
| **创建测试** | "为 `src/validators.ts` 中的 `validateUser()` 编写单元测试。" |
| **规划功能** | `/spec-plan` — 描述你想要的，AI 创建完整的规范。              |
| **创建规则** | `/steering-add 始终使用 TypeScript 严格模式`                  |

---

## 常用命令

在提示框中输入 `/` 查看主要命令。以下是你最常用的命令：

| 命令                               | 描述                                                       |
| ---------------------------------- | ---------------------------------------------------------- |
| `/new`                             | 新对话 — 重置上下文                                        |
| `/model`                           | 在已配置的各供应商模型之间切换                             |
| `/quickstart`                      | SDD 流水线互动教程；完整指南在 `/manual` 或 `?` → Manual 中     |
| `/spec-plan`                       | 使用规范规划新功能                                         |
| `/spec-pipe <n>[,<n>...]`          | SDD 交付：new → implement，按 roadmap 顺序逐个执行（不自动认证） |
| [`/spec-stabilize`](../spec-stabilize_en.md) | 可选且选择性：审查并修正已交付的实现；**从不认证** |
| [`/spec-test`](../spec-test_en.md) | 对规格进行独立诊断审计；仅在符合性得到证明时授予 `audited` |
| `/init`                            | 创建 `AGENTS.md` 为 AI 提供指令                            |
| `/steering-add`                    | 添加 AI 在每个会话中遵循的规则                             |
| `/budget`                          | 按模型和时区查看项目成本                                   |
| `/context`                         | 查看每会话/路由的有效上下文、限制、压缩、tokens、成本和缓存 |

> `/` 菜单只显示主要命令。输入名称的一部分即可找到其他任何命令（例如 `/notes`），在输入框为空时按 `?` 可按分组查看全部命令，或使用 `/manual` 查看使用手册。

---

## 技能和自主代理

`/skills` 与无参数的 `/skill` 在 TUI 中打开同一个 **技能中心**：可按名称、描述或关键词浏览和搜索，滚动查看完整指令，无需 YAML 即可创建/编辑，从路径（支持空格和引号）或粘贴内容导入，复制，选择用于下一条消息，在对话中激活/停用，安全确认后删除并刷新目录。原始文档视图可修复无效技能，外部编辑冲突会被报告且不会被覆盖；导入先分析再确认，并警告不会复制或执行的补充资源（`scripts`、`mcp.json`）。永久模板与技术栈保持受保护；复制不会转移工具、凭据、信任、MCP 或 steering。打开和返回技能中心时会保留提示中的文本、图像和已选技能；文本 `/skill` 子命令仍然可用。

技能是 Markdown 指南，教 AI 以特定方式工作。DsCode 从 3 个来源加载技能：

| 位置                               | 用途                                                                                                    |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------- |
| `templates/skills/`（内置）        | 6 个内置技能 — 3 个始终加载（`karpathy-guidelines`、`project-structure`、`sdd-workflow`），其余按需加载 |
| `./.dscode/skills/<名称>/SKILL.md` | 项目技能（优先级最高）                                                                                  |
| `./.agents/skills/<名称>/SKILL.md` | 项目技能（兼容）                                                                                        |

技能可以作为**自主代理**（`mode: agent`）运行 — 每个代理拥有自己的模型、工具和 thinking，在沙箱中执行而不污染主上下文。

```yaml
# 示例：.agents/skills/reviewer/SKILL.md
name: reviewer
description: 审查代码中的错误和改进点
mode: agent
model: deepseek-flash
tools: [read, grep, glob, bash]
```

`SKILL.md` frontmatter 中可识别的字段：

| 字段 | 必填 | 取值 | 作用 |
| --- | --- | --- | --- |
| `name` | 否 | 文本 | 显示名称；缺省时使用文件夹名。 |
| `description` | 否 | 文本 | 选择器中显示的用途说明；不会单独触发自动加载。 |
| `keywords` | 否 | 词语/短语列表 | 自动激活的显式触发词（完整词/短语，忽略大小写和重音符号）。 |
| `inclusion` | 否 | `auto`（默认）或 `manual` | `manual` 使技能不参与自动加载，只能通过 `/skills` 手动选择。 |
| `mode` | 否 | `prompt`（默认）或 `agent` | `agent` 将技能作为隔离子代理运行。 |
| `tools` | `mode: agent` 时必填 | 非空列表 | 子代理可用的工具。配置无效会被诊断且技能不可用（绝不静默退回 `prompt`）；声明不存在的工具会产生技能错误。 |
| `model` | 否 | id 或实例键 | 子代理声明的模型；当前矩阵会解析实际执行实例，不一致会记为诊断。 |
| `thinking` | 否 | `enabled` 或 `disabled` | 子代理的 thinking 偏好；不一致只记录诊断，不会拒绝执行。 |
| `maxTurns` | 否 | 正整数 | 子代理回合上限（默认 50）。 |
| `timeout` | 否 | 正整数（毫秒） | 子代理最长运行时间（默认 300000）。 |
| `steering` | 否 | MCP 策略规则列表 | 每条规则格式为 `- MCP: <action> mcp__<pattern>`，`action` 为 `allow`、`ask` 或 `deny`，仅在技能加载期间生效。 |

技能文件夹中还可以放一个本地 `mcp.json`，格式同样是 `{ "servers": { ... } }`；这些服务器只在技能激活期间存在，绝不覆盖项目显式配置，最后一个技能停用后会被移除（参见 [mcp.md](../mcp.md)）。

**生命周期与管理。** `auto` 技能按规范名称或声明的 `keywords`（完整词/短语，Unicode/重音/大小写归一化）激活；手动技能通过 `/skills`、`#名称` 或 `/skill enable <名称>` 激活。`isLoaded` 表示该会话上下文中确实存在生效的指令，而非仅被发现。`/skill disable <名称>` 会在后续请求中停止发送指令而不删除历史，并按会话隔离（SDD 技术会话不继承对话的技能或 MCP）。管理命令：`/skill list`、`/skill show <名称>`、`/skill create <名称> [描述]`、`/skill edit <名称>`、`/skill import <路径>`、`/skill enable|disable <名称>`、`/skill delete <名称> --confirm`、`/skill refresh`；创建/导入只写入 `./.dscode/skills/`，删除需要显式确认。`agent` 技能接收完整的 `SKILL.md` 正文（与元数据分离）、仅声明过的工具以及仅属于自身的 MCP 服务器；矩阵仍是模型/thinking 的实际权威。技术栈命令：`/stack-list`、`/stack-db <sqlserver|postgres|mysql>`、`/stack-init <名称>`（在项目中创建本地技能，绝不写入安装目录）。

---

## 安全

| 实践                             | 原因                                             |
| -------------------------------- | ------------------------------------------------ |
| **允许前审查命令**               | AI 可能建议 `rm`、`sudo` 或网络访问              |
| **大型任务前提交**               | `git reset --hard` 可在出错时撤销所有更改        |
| **审查差异**                     | DsCode 显示每个更改 — AI 可能会出错              |
| **永远不要提交或分享 `settings.json`** | 它包含你的 API 密钥（DsCode 创建的 `.dscode/.gitignore` 已将其排除）       |
| **为实验使用单独分支**           | 在风险更改前执行 `git checkout -b ai-experiment` |

> **读取不受保护。** AI 可以读取进程能够打开的任何本地文件，读取的内容会发送给所配置的模型 — 包括 `.env` 等文件。如需确认或阻止读取，请在 `permissions` 中设置 `read-in-cwd` 范围（拒绝该范围也会阻止所有 shell 命令）；参见 [permission_en.md](../permission_en.md)。写入仍限制在项目内。

权限范围与确认提示选项见 [permission.md](../permission.md)；回合结束时的脚本通知见 [notify.md](../notify.md)。

---

## 许可证和起源

**DsCode 在 MIT 许可证下分发。** 二进制文件和其他公共制品可以免版税地使用、复制、重新分发、修改、再许可和出售——适用于个人、学术、专业或商业用途。

DsCode 是闭源软件，其可执行发行版在 MIT 许可证下提供。DsCode 特定修改的源代码不包含在公共发行版中。因此，DsCode 不作为开源软件呈现。

本项目源自 [DeepCode (lessweb/deepcode-cli)](https://github.com/lessweb/deepcode-cli)，最初基于 MIT 许可。原始版权声明保留在 [LICENSE](../../LICENSE) 和 [NOTICE](../../NOTICE) 中。完整组件和许可证列表请参阅 [THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md)。

---

## 官方渠道

| 渠道       | 链接                                                                                                       |
| ---------- | ---------------------------------------------------------------------------------------------------------- |
| **GitHub** | [github.com/andrelncampos/dscode-public](https://github.com/andrelncampos/dscode-public)                                 |
| **发布**   | [github.com/andrelncampos/dscode-public/releases](https://github.com/andrelncampos/dscode-public/releases) |
| **问题**   | [github.com/andrelncampos/dscode-public/issues](https://github.com/andrelncampos/dscode-public/issues)                   |

⚠️ **仅**从上述官方渠道安装 DsCode。不要信任第三方网站的版本。

---

<!-- LINK GROUP -->

[github-license-link]: https://github.com/andrelncampos/dscode-public/blob/master/LICENSE
[github-license-shield]: https://img.shields.io/github/license/andrelncampos/dscode-public?color=4d6BFE&labelColor=black&style=flat-square
[github-stars-link]: https://github.com/andrelncampos/dscode-public/stargazers
[github-stars-shield]: https://img.shields.io/github/stars/andrelncampos/dscode-public?color=yellow&labelColor=black&style=flat-square
