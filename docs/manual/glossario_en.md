# User manual — Glossary

This chapter explains the terms used in the other chapters. Each row says what the
term means and where the behavior is defined. Terms are in alphabetical order;
command names, statuses, results and classifications keep the same spelling in
both editions of the manual.

| Term | Definition | Authority |
| --- | --- | --- |
| **Audit report** | The structured report of an audit, published as JSON and as Markdown. An audit with findings is a successful execution of the tool. | `.dscode/reports/spec-test-<spec>-<timestamp>.json` and `.md` |
| **`audited`** | Roadmap status indicating current certification granted by an explicit `/spec-test`. Never inferred from checkmarks or from a delivery. | `management/roadmap.md` |
| **`BLOCKED`** | Terminal result of a delivery or stabilization caused by a mandatory impediment. | `docs/manual/delivery-first_en.md` |
| **Cache** | Reuse of content already processed by the provider. The observed reuse is a metric, never an execution condition. | `/context`, `docs/execution-policy.md` |
| **Canonical roadmap order** | The order in which the spec rows appear in the roadmap. Multiple selections and `..` ranges are resolved in that order, never by lexicographic comparison. | `management/roadmap.md` |
| **Certification** | The separate, explicit act that grants `audited` when conformity is fully proven. Only `/spec-test` certifies. | `docs/spec-test.md` |
| **`COMPLETED`** | Delivery result in which every task was implemented and recorded, with nothing pending. | `docs/manual/delivery-first_en.md` |
| **`COMPLETED_WITH_WARNINGS`** | Delivery result in which the work was delivered, with pendings, omitted verifications or unfinished tasks identified. | `docs/manual/delivery-first_en.md` |
| **Completion criterion** | The objective evidence that a recipe has finished. | `docs/manual/receitas_en.md` |
| **Context** | The set of messages and material sent to the model in a call. | `/context` |
| **Convergence** | The condition in which no relevant open finding remains at the end of the cycle budget. `CONVERGED` is not `audited`. | `/spec-stabilize` |
| **Cycle** | An investigation-and-correction round of stabilization, numbered by the runtime. | `/spec-stabilize` |
| **Cycle budget** | The ceiling of cycles of a stabilization invocation: 3 by default, up to 6 with `--cycles N`. It is a ceiling, never a minimum. | `/spec-stabilize` |
| **Default model** | The model used in calls when no other is chosen. | `/model` (**Trocar modelo padrão** action) |
| **Delivery** | The result of an implementation invocation: the work executed and recorded, with the pending items identified. Delivering is not certifying. | `docs/manual/delivery-first_en.md` |
| **Delivery first** | The single policy of implementation invocations: implement, validate proportionally, record what was executed and return the work, without requiring certification and without treating a functional failure as a veto. | `docs/manual/delivery-first_en.md` |
| **Dependency** | An operational restriction declared in the task section (`**Depends on:** <ids>`) or by the legacy `## Task Order` contract. Numerical order is the preferred order, never an implicit dependency. | Task sections in `task.md` |
| **DocsSearch** | External documentation search. It requires an Exa key and a mode other than `off`. | `/docs-status`, `/docs-search` |
| **Evidence** | The real output of an execution that supports a verdict: command, exit code, test, created file. | Reports and execution state |
| **Finding** | A problem observed by the audit or by stabilization, with identification, affected requirement, severity, evidence and recommendation. | `docs/spec-test.md`, `docs/spec-stabilize.md` |
| **`implemented`** | Roadmap status in which the tasks actually executed were recorded. It does not mean a quality suite passed. | `management/roadmap.md` |
| **`in-progress`** | Roadmap status indicating execution in progress. | `management/roadmap.md` |
| **Instance** | One model registration in the project configuration. | `/model` (**Models** tab) |
| **Invocation** | One execution of a command. The origin of the invocation chooses the orchestration, never the rigor. | `docs/manual/delivery-first_en.md` |
| **Mandatory impediment** | Condition that stops the flow: security, permission or isolation violation; directory escape; persistent-state corruption; unusable runtime; your explicit cancellation; an integrity failure that makes continuing unsafe. | `docs/manual/delivery-first_en.md` |
| **`missing-expected-files`** | Class of a file declared by the task and not created. It is a structural integrity failure and is never downgraded to a pending item. | Task execution state |
| **`not-applicable`** | Recorded fact when the quality bundle, the directed suite or the `validationCommands` are not part of the implementation invocation. | Task evidence |
| **Note** | Short record with optional id, deadline, tags and spec, created by `/notes-add`. | `/notes`, `/notes-add`, `/notes-status` |
| **`paused-resumable`** | Operational state of an invocation that can resume from the persisted point. Neither roadmap status nor certification. | Interrupted invocations |
| **Pending item** | A problem diagnosed and recorded inside the invocation that does not stop the flow. A pending item never becomes approval. | `docs/manual/delivery-first_en.md` |
| **`planned`** | Roadmap status of a spec that was planned and whose documents have not been written yet. | `management/roadmap.md` |
| **Price** | The value published for a model. It is human information and never an execution condition. | `/model`, `docs/execution-policy.md` |
| **Provider** | The source of models configured in the project. | `/model` (**Models** tab) |
| **Recipe** | A manual chapter that executes an objective end to end, with prerequisites, steps, a completion criterion and what to do if it does not work. | `docs/manual/receitas_en.md` |
| **Refutation** | Closing a suspicion without changing code, with evidence that the defect does not exist. | `/spec-stabilize` |
| **Reservation** | A record that a verifier could not prove a criterion. It does not reopen the task, does not block the next eligible task and appears in the evidence. | `docs/manual/delivery-first_en.md` |
| **Roadmap** | The project's spec index and the source of truth for the status of each spec. | `management/roadmap.md` |
| **Session** | The current DsCode execution in the TUI. | `/status` |
| **Snapshot** | The state copy used to undo and counted in the compact status. | `/status`, `/undo` |
| **Spec** | A document-driven unit of work, identified by number and name, with requirements, design and tasks. Its state is read from the roadmap. | `management/specs/<number>-<name>/`, `management/roadmap.md` |
| **Stabilization** | The explicit engineering review that investigates the delivered implementation and resolves problems at the root cause, by refutation or by verification. It may change code; it never certifies. | `docs/spec-stabilize.md` |
| **Stabilization ledger** | The persisted record of a stabilization execution, used to resume and to compare findings across cycles. | `.dscode/stabilize/` |
| **Stash** | The prompt draft stored by ending the text with `/stash-save`, which clears the field. | `/stash-save`, `/stash-list` |
| **Task** | The smallest executable unit declared in `task.md`, with the files and validations it declares itself. | `management/specs/<number>-<name>/task.md` |
| **Terminal result** | Result at the end of a delivery (`COMPLETED`, `COMPLETED_WITH_WARNINGS` or `BLOCKED`) or of a stabilization (`CONVERGED`, `PARTIAL`, `STALLED`, `INTERRUPTED` or `BLOCKED`). None of them grants `audited`. | `/spec-pipe`, `/spec-implement`, `/spec-stabilize` |
| **Transcript** | The visible record of the conversation in the TUI, where commands publish their results. | DsCode window |
| **Turn** | A user message and the corresponding response, with the associated tool calls. | `/turns`, `/context` |
| **Verdict** | The terminal result of a stabilization. It is a command result, not a roadmap state. | `/spec-stabilize` |
| **Verification gap** | A point that needs verification before it can be considered resolved; closing it requires evidence. | `/spec-stabilize` |
| **`verified`** | Roadmap status of a spec whose documents were written and validated. | `management/roadmap.md` |

## Autoridade

- Implementation, delivery and certification policy: `sdd-contrato/sdd-base.txt` and `sdd-contrato/sdd-fluxo.md`.
- Executable stage authority: `src/sdd/stage-contracts.ts`.
- Command flow, responsibilities and results: `AGENTS.md`.
- Status of each spec: `management/roadmap.md`.
- Syntax, arguments, prerequisites and results: `src/ui/core/command-reference/command-reference-corpus.ts`.
- Category vocabulary: `TUI_COMMAND_CATEGORIES`, in `src/ui/core/tui-command-catalog.ts`.
- Audit and certification: `docs/spec-test.md`.
- Stabilization and cycles: `docs/spec-stabilize.md`.
- Execution, cost and cache policy: `docs/execution-policy.md`.
- Audit reports: `.dscode/reports/`.
- Stabilization ledger: `.dscode/stabilize/`.
- Conversation memory: `.dscode/memory/`.
