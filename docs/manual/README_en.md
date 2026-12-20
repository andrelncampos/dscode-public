# User manual — Index

This is the DsCode manual for the people who use the tool every day. It explains
how to use the TUI and how the SDD flow behaves in practice. The manual is a usage
guide: syntax, arguments, prerequisites and results of every command stay in the
command reference, which is available inside the TUI.

**To open the manual inside DsCode:** type `/manual`, or press `?` and choose
**Manual**. Select a chapter and press `Enter`. Inside the chapter, `Tab` switches
between Portuguese and English, `↑`/`↓` and `PgUp`/`PgDn` scroll the text, typing
searches the chapter and `Esc` goes back. The paths shown are relative to the
DsCode installation, not to the open project.

## Chapters

| Order | Chapter | File | Answers |
|---|---|---|---|
| 1 | Usage guide | `docs/manual/guia_en.md` | Which path to follow by goal, daily usage tips, when to move on, stabilize or audit, and frequently asked questions. |
| 2 | Journeys | `docs/manual/jornadas_en.md` | Which stages of use exist, in the order you meet them, and which command categories each one covers. |
| 3 | Objective recipes | `docs/manual/receitas_en.md` | How to execute a goal end to end, with prerequisites, steps and an observable completion criterion. |
| 4 | Delivery-First flow | `docs/manual/delivery-first_en.md` | What "delivery first" means, who does what, what an impediment is versus a pending item, and why certification is separate. |
| 5 | Glossary | `docs/manual/glossario_en.md` | What each term used by the other chapters means and where the behavior is defined. |

## Where to start

1. **First contact** — read the [Usage guide](guia_en.md) and run
   [Recipe 1](receitas_en.md) (bring the first model into use).
2. **Daily use** — see Journey 2 in [Journeys](jornadas_en.md) and
   [Recipe 2](receitas_en.md) (resume a conversation).
3. **SDD work** — Journey 3 in [Journeys](jornadas_en.md) shows the complete path;
   [Recipe 3](receitas_en.md) delivers a spec from scratch.
4. **Understanding delivery** — the [Delivery-First flow](delivery-first_en.md)
   explains what "delivered" guarantees and what it does not.
5. **Lookup** — the [Glossary](glossario_en.md) is used on demand.

Each chapter is independent and can be read on its own. The order above is a
convenience, not a dependency.

## Portuguese edition

Each chapter has a Portuguese edition without the `_en` suffix, for example
`docs/manual/guia.md`. Both editions have the same chapters, in the same order,
with the same sections and the same labels. When the two editions differ in
content, the Portuguese edition is canonical.

## What you do not find here

- **Cost values** — when a cost value is unknown, it is not estimated. `/budget`
  shows the accumulated project cost and `/context` shows the current context
  cost.
- **Certification** — no chapter, recipe, delivery result or stabilization
  verdict grants `audited`. Only an explicit `/spec-test` with current proof
  grants it.

## Autoridade

- Manual structure and parity between editions: this index.
- Command flow, responsibilities and results: `AGENTS.md`.
- Implementation, delivery and certification policy: `sdd-contrato/sdd-base.txt` and `sdd-contrato/sdd-fluxo.md`.
- Syntax, arguments, preconditions and results: `src/ui/core/command-reference/command-reference-corpus.ts`.
- Audit and certification: `docs/spec-test_en.md`.
- Stabilization and cycles: `docs/spec-stabilize_en.md`.
- Execution, cost and cache policy: `docs/execution-policy_en.md`.
