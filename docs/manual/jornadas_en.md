# User manual — Journeys

This chapter walks through the four stages of using DsCode in the order they
appear for a new user: preparing access to models, talking and keeping the
session, working with specs and diagnosing what happened.

> To choose the path by your goal, start with the [Usage guide](guia_en.md). The
> detailed step-by-step of each objective is in
> [Objective recipes](receitas_en.md).

Each journey states its starting point, the steps in order and the result you
should see on screen. Every command named here exists in the catalog and is
published in the command reference; the full argument list stays there.

## Journey 1 — First use

**Starting point:** DsCode is installed, the terminal is open at the repository
root, and no model has been registered yet.

1. **Open the model panel** — `/model`
   - **Prerequisite:** the terminal is open at the repository root.
   - **Result:** the `/model` panel opens on the **Models** tab, with the instances and the numbered actions.
2. **Register a model** — choose **Adicionar modelo** in the panel
   - **Prerequisite:** the `/model` panel is open.
   - **Result:** the registration flow (cloud, OpenRouter or local endpoint) guides through the options, tests the connection and stores the credential encrypted in `.dscode/settings.json`.
3. **Choose (or change) the default model** — **Trocar modelo padrão** action in the `/model` panel
   - **Prerequisite:** at least one instance is registered.
   - **Result:** the given model becomes the default and the choice is published in the transcript.
4. **Adjust the project preferences** — `/settings`
   - **Prerequisite:** the terminal is open at the repository root.
   - **Result:** the settings center opens and the chosen change is applied.
5. **Check the accumulated cost** — `/budget`
   - **Prerequisite:** the terminal is open at the repository root.
   - **Result:** the accumulated cost summary of the project is displayed from `.dscode/budget.md`.

Cost per call is not estimated here; when the value is unknown, it stays unknown.

**Categories covered by this journey:** `models`, `system`.

## Journey 2 — Conversation and session

**Starting point:** the default model is already defined (Journey 1) and you have
a DsCode window open. The project conversation memory exists but may be empty.

1. **Open a new conversation** — `/new`
   - **Prerequisite:** the DsCode window is open.
   - **Result:** a new conversation starts and the following messages are published in it.
2. **Resume an earlier conversation** — `/resume`
   - **Prerequisite:** at least one conversation is saved in the project memory.
   - **Result:** the earlier-conversation selector is displayed and the chosen conversation becomes the active one.
3. **Return to the active conversation** — `/continue`
   - **Prerequisite:** an active conversation exists or an earlier conversation is available.
   - **Result:** the active conversation is resumed; when there is none, the earlier-conversation selector is displayed.
4. **Stash the draft that is in the prompt** — `/stash-save`
   - **Prerequisite:** there is text typed in the prompt field.
   - **Result:** the current draft is stored and the field is cleared.
5. **Undo back to an earlier point** — `/undo`
   - **Prerequisite:** a restore point or an earlier eligible turn exists.
   - **Result:** the chosen point is applied and the transcript reports what was reverted.
6. **Record a note with a deadline** — `/notes-add <text> --deadline`
   - **Prerequisite:** the DsCode window is open.
   - **Result:** the note is created with a short id and displayed with deadline, tags and spec when informed.
7. **List the overdue notes** — `/notes --overdue`
   - **Prerequisite:** at least one note is registered in the project.
   - **Result:** the notes are listed according to the status, overdue or spec filters.
8. **Update the status of a note** — `/notes-status <id> <status>`
   - **Prerequisite:** a note exists with the given id.
   - **Result:** the note status changes and the change is displayed.

**Categories covered by this journey:** `session`, `notes`.

## Journey 3 — Spec-driven work

**Starting point:** the default model is defined (Journey 1). The project SDD
structure may not exist yet: the first step of this journey creates it.

1. **Create the project SDD structure** — `/spec-init`
   - **Prerequisite:** the terminal is open at the repository root.
   - **Result:** the SDD structure is created with vision, arch, roadmap, ADR and lessons, and `AGENTS.md` is prepared.
2. **Plan the specs in the roadmap** — `/spec-plan`
   - **Prerequisite:** the SDD structure is initialized by `/spec-init`.
   - **Result:** the roadmap is updated with the planned specs and the vision is aligned with the result.
3. **Write the spec documents** — `/spec-new <spec-number>`
   - **Prerequisite:** the SDD structure is initialized and the spec is registered in the roadmap.
   - **Result:** the requirements, design and task documents of the spec are created and validated.
4. **Deliver the spec** — `/spec-pipe <spec-number>[,<spec-number>...]`
   - **Prerequisite:** the spec is registered in the roadmap and reachable in canonical order.
   - **Result:** the spec runs through `spec-new` and `spec-implement` and the final result describes the delivery.
5. **Follow the spec state** — `/spec-status [spec-number]`
   - **Prerequisite:** the DsCode window is open.
   - **Result:** the detailed status of the indicated spec, or of all specs, is displayed.
6. **See every spec in the roadmap** — `/spec-list`
   - **Prerequisite:** the DsCode window is open.
   - **Result:** all specs are listed with their roadmap status.
7. **Check the connected external tools** — `/mcp`
   - **Prerequisite:** the DsCode window is open.
   - **Result:** the status of the MCP servers and of the available tools is displayed.
8. **Check the active project stacks** — `/stack-list`
   - **Prerequisite:** the DsCode window is open.
   - **Result:** the active technology stacks are listed with the origin of the activation.

`/init` does not initialize SDD: it asks the model to create or update the
repository `AGENTS.md` as a contributor guide. To initialize SDD, use
`/spec-init`.

**Categories covered by this journey:** `spec`, `project`.

## Journey 4 — Diagnostics

**Starting point:** you have already used DsCode and something needs to be
explained — the context grew, an execution failed, external documentation did not
answer, or a spec stopped halfway.

1. **See the compact state of the environment** — `/status`
   - **Prerequisite:** the DsCode window is open.
   - **Result:** the compact status of sessions, snapshots, index, LLM, MCP and settings is displayed.
2. **Measure the current context** — `/context`
   - **Prerequisite:** the DsCode window is open.
   - **Result:** tokens, window, cache, messages and cost of the current context are displayed.
3. **Review the latest turns** — `/turns`
   - **Prerequisite:** at least one turn is recorded in the active conversation.
   - **Result:** the table of the latest turns is displayed, followed by a summary generated by the auxiliary model.
4. **Generate a report without sensitive data** — `/report`
   - **Prerequisite:** the DsCode window is open.
   - **Result:** the session or spec report is generated and displayed with sensitive data hidden.
5. **Open the assurance panel of a spec** — `/assurance <specId>`
   - **Prerequisite:** the spec assurance was generated by `/spec-new`.
   - **Result:** the spec assurance panel is displayed with the completion state and the evidence.
6. **Check the state of documentation search** — `/docs-status`
   - **Prerequisite:** the DsCode window is open.
   - **Result:** the configuration and the current state of DocsSearch are displayed.
7. **Query the external documentation** — `/docs-search <query>`
   - **Prerequisite:** DocsSearch is configured with an Exa key and a mode other than `off`.
   - **Result:** the evidence bundle of the documentation search is displayed with the query and the results.
8. **Take the guided pipeline tour** — `/quickstart`
   - **Prerequisite:** the DsCode window is open.
   - **Result:** the interactive tour through the SDD pipeline is presented in the chat.

**Categories covered by this journey:** `diagnostics`, `docs`.

## Autoridade

- Command syntax, arguments, prerequisites, results and availability: `src/ui/core/command-reference/command-reference-corpus.ts`.
- Category vocabulary used in the coverage lines: `TUI_COMMAND_CATEGORIES`, in `src/ui/core/tui-command-catalog.ts`.
- Model, provider and instance configuration: `docs/configuration.md`.
- Execution, cost and cache policy: `docs/execution-policy.md`.
- Session report without sensitive data: `/report`; masking in `src/common/sensitive-data.ts`.
