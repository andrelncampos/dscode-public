# User manual — Usage guide

This guide answers “what do I do now?”. It shows the shortest path for each goal,
tips for daily use and the decision between moving on, stabilizing or auditing.
It does not replace the command reference or the other manual chapters.

## Choose your path

| If you want to... | Start with... |
| --- | --- |
| Get to know DsCode in a few minutes | `/quickstart` — guided tour through the SDD pipeline |
| Set up the first model and start talking | [Journeys](jornadas_en.md) (Journey 1) and [Recipes](receitas_en.md) (Recipe 1) |
| Use DsCode as a daily assistant | [Journeys](jornadas_en.md) (Journey 2) and the tips below |
| Deliver a feature with SDD | [Recipes](receitas_en.md) (Recipe 3) and [Delivery-First flow](delivery-first_en.md) |
| Review and fix already delivered code | `/spec-stabilize <spec-number>` — optional, never certifies |
| Formally certify a spec | `/spec-test <spec-number>` — only on explicit request |
| Investigate an error or understand the current state | [Recipes](receitas_en.md) (Recipe 8) and `/spec-debug <spec-number>` |
| Look up the meaning of a term | [Glossary](glossario_en.md) |
| Read the manual inside the TUI | `/manual` or `?` → **Manual**; `Enter` opens the chapter and `Tab` switches PT/EN |

## First contact

1. **Register a model** — type `/model`. In the **Models** tab, choose
   **Adicionar modelo** and follow the numbered options (cloud, OpenRouter or
   local endpoint). Registration tests the connection and stores the credential
   encrypted in `.dscode/settings.json`. To manage schemes and assignments later,
   use `/scheme`; `/settings` opens the settings center.
   On the review step, **Tool calls** and **Multimodal** are already on when the
   model is known to support them. `T` and `M` switch them; to change them later,
   use `E` (edit) on the registration. For a model DsCode does not know, check
   **Multimodal**: it starts off.
2. **Open a focused conversation** — `/new`. Describe the goal, what you already
   tried and how you will recognize success.
3. **Find your way through the manual and the tour** — `/quickstart` shows the SDD
   pipeline in action; `/manual` (or `?` → **Manual**) lists the chapters;
   `/context` and `/budget` show the current context and the accumulated cost.

## Daily use

- **One conversation per subject.** Use `/new` to start clean, `/resume` to
  resume an earlier conversation and `/continue` to return to the active one.
- **Do not lose work in progress.** `/stash-save` stores the prompt draft;
  `/stash-list` shows the stored drafts; `/undo` restores an earlier eligible
  point.
- **Give verifiable context.** Name files and the expected behavior; ask the
  agent to read the relevant code before changing it and to verify it afterwards.
- **Persistent rules.** `/steering-add` records a rule that applies to every
  session; `/steering-list`, `/steering-alter` and `/steering-remove` manage those
  rules. `/skills` and bare `/skill` open the Skills Central (list, search,
  create, edit, import, duplicate, select, activate/deactivate, delete and
  refresh without writing YAML); textual `/skill` subcommands remain available
  for automation. `/mcp` shows the connected external servers and tools.
- **Track consumption.** `/context` shows tokens, window, cache, messages and cost
  of the current context; `/budget` shows the accumulated project cost.
- **Record what must not disappear.** `/notes-add <text> --deadline` creates a
  note; `/notes` lists and `/notes-status <id> <status>` updates its status.
- **External documentation.** `/docs-status` shows the DocsSearch state and
  `/docs-search <query>` queries technical documentation.
- **When something goes off track.** `/status` shows the compact environment
  state, `/turns` the latest turns and `/report` generates a report without
  sensitive data.

## SDD flow without mystery

```text
/spec-plan  →  /spec-pipe  →  implemented
                                   ├─ /spec-stabilize (optional, selective)
                                   └─ /spec-test (explicit) → audited
```

- **Plan and specify:** `/spec-init` prepares the SDD structure on first use;
  `/spec-plan` records the work in the roadmap; `/spec-new <spec-number>` writes
  requirements, design and tasks.
- **Deliver:** `/spec-pipe <spec-number>` runs `spec-new → spec-implement` and
  delivers the implementation. The command ends with `COMPLETED`,
  `COMPLETED_WITH_WARNINGS` or `BLOCKED`, and none of these outcomes grants
  `audited`. `/spec-implement <spec-number>` runs the implementation directly
  under the same policy.
- **Validate:** while implementing, the agent runs proportional checks and the
  tests tied to the change. The project quality bundle, the directed suite and the
  commands a task declares are **not** run as a delivery condition; they remain
  available as your explicit action (CI, pre-push hook) and inside `/spec-test`.
- **Track:** `/spec-status [spec-number]` and `/spec-list` show the state;
  `/spec-debug <spec-number>` shows evidence and the next action without changing
  state.

### Move on, stabilize or audit?

| Question | Practical answer |
| --- | --- |
| `/spec-pipe` finished in `implemented`. Do I need to do more? | No. `implemented` is already the delivery. You can move on to the next spec. |
| Do I need to run `/spec-stabilize` on every delivered spec? | No. It is optional and selective: use it when the spec is critical or complex, a defect is suspected, or before an important audit or release. |
| When should I run `/spec-test`? | When you need formal certification (`audited`) or a structured audit report. It is the only authority that grants `audited` and runs only on explicit request. |
| I will use both. In which order? | First `/spec-stabilize`, then `/spec-test`. Stabilization may change code; the audit must evaluate the final version. |
| What if `/spec-test` finds problems? | The spec stays `implemented`, no task is reopened and the report is written to `.dscode/reports/`. The next step is `/spec-stabilize` or a new `/spec-plan` in another session. |
| Does `/spec-stabilize` certify? | Never. It may change code, but it does not grant `audited`, does not run `/spec-test` and does not change the roadmap. `CONVERGED` is not `audited`. |
| Does every improvement suggested by an audit have to be done? | No. Critical or major defects must be fixed; moderate ones may stay recorded as pendings; optional improvements are not defects and never force another round. |
| When can I close stabilization? | When no critical or major defect remains open in scope and the proportional checks were recorded. Moderate pendings stay visible and do not block closure; operational success is not certification — `/spec-test` decides `audited`. |
| When is it advisable to start real homologation? | After delivery and, for a critical or complex spec, after stabilization with no open critical or major finding. Real homologation uses the real environment and integrations; it does not replace `/spec-test` and is not granted by it. |

## Frequently asked questions

- **Where do I find the manual inside DsCode?** Type `/manual` or press `?` and
  choose **Manual**. Select a chapter and press `Enter` to read it inside the TUI.
  Inside the chapter, type to search, use `↑`/`↓` or `PgUp`/`PgDn` to scroll, `Tab`
  to switch Portuguese and English and `Esc` to return to the list. The paths shown
  are relative to the DsCode installation, not to the open project.
- **I resumed the session and lost what I was typing.** Use `/stash-save` before
  leaving the prompt; the draft stays available in `/stash-list`.
- **The context grew and the answers got worse.** Check `/context` and `/turns`;
  start a new subject with `/new` and resume the old one with `/resume` when you
  need it.
- **How do I see how much I have spent?** `/budget` shows the accumulated project
  cost and `/context` shows the current context cost.
- **An execution failed or a spec stopped halfway.** Use `/spec-debug
  <spec-number>` to see roadmap, lock, execution, assurance and proof, and
  `/report` to generate a report without sensitive data.
- **An error appeared in the chat — what do I do?** DsCode shows what happened,
  what was preserved and the recommended action; when a command applies it is
  shown in the message itself (for example, `/openrouter-adjust` for an endpoint
  incompatibility on OpenRouter). The full technical diagnostic stays in the
  logs (`.dscode/logs/`) and in `/report session active`; the friendly
  presentation never changes execution state.
- **How do I read warnings and impediments?** `✓` completed, `!` warning with
  pending items and `✗` failure; an operation interrupted at your request is
  not treated as a failure, and a completed delivery does not mean
  certification — `/spec-test` is a separate action.
- **Where are the reports and ledgers?** Audit reports in `.dscode/reports/`;
  stabilization ledger in `.dscode/stabilize/`.
- **Can I switch with Claude Code?** Yes. With Claude Code on the computer,
  DsCode creates in `.claude/` the skills `/spec-plan`, `/spec-new`,
  `/spec-implement`, `/spec-pipe` and `/spec-list` for it. To continue here, open
  DsCode in the project and ask it to continue, or run
  `/spec-implement <spec-number>`: finished tasks are not redone.
- **Do the project tests run during `/spec-pipe`?** Not as a delivery condition.
  Run them explicitly through CI, the pre-push hook or inside `/spec-test`.

## Autoridade

- Manual structure and parity between editions: `docs/manual/README.md`.
- Command flow, responsibilities and results: `AGENTS.md`.
- Syntax, arguments, preconditions and results of each command: `src/ui/core/command-reference/command-reference-corpus.ts`.
- Category vocabulary: `TUI_COMMAND_CATEGORIES`, in `src/ui/core/tui-command-catalog.ts`.
- Implementation, delivery and certification policy: `sdd-contrato/sdd-base.txt` and `sdd-contrato/sdd-fluxo.md`.
- Audit and certification: `docs/spec-test.md`.
- Stabilization and cycles: `docs/spec-stabilize.md`.
- Execution, cost and cache policy: `docs/execution-policy.md`.
- Audit reports: `.dscode/reports/`.
- Stabilization ledger: `.dscode/stabilize/`.
