# User manual — Delivery-First flow

This chapter explains how DsCode delivers spec-driven work: the implementation is
the result of the flow and certification is a separate act requested by you when
you want it. The policy is the same for `/spec-pipe` and for a direct
`/spec-implement`; what changes is the orchestration, never the rigor.

```text
/spec-plan
    ↓
/spec-pipe  =  /spec-new  →  /spec-implement  →  implemented
                                              ├─ /spec-stabilize (optional)
                                              └─ /spec-test (explicit) → audited
```

## What "delivery first" means

- An implementation invocation implements, validates proportionally to the risk,
  records what it executed and returns the work. It does not certify.
- `audited` is never inferred from a delivery, from checked tasks or from a report
  that did not run the audit.
- The absence of certification does not block the delivery and does not reopen a
  completed task.
- No implementation invocation runs the project quality bundle, the directed test
  suite or the commands a task declares as a condition to advance; the recorded
  fact is `not-applicable`.

## Who does what

| Command | What it does | Certifies? |
| --- | --- | --- |
| `/spec-plan` | Plans the work in the roadmap, outside the pipe; it may start from an audit report | No |
| `/spec-new` | Writes the spec requirements, design and tasks | No |
| `/spec-pipe` | Runs `spec-new → spec-implement` and delivers the implementation | No |
| `/spec-implement` | Implements, repairs and records the task state under the same policy | No |
| `/spec-test` | Audits the existing implementation; it is the sole authority for `implemented → audited` | Only on explicit request |
| `/spec-stabilize` | Reviews and corrects the delivered implementation | Never |

`/spec-pipe` accepts one spec, a comma-separated list or a `<first>..<last>` range
in roadmap order. With several specs, it runs one at a time and ends with a single
result over the selection.

## Terminal delivery results

| Result | Meaning | `audited`? |
| --- | --- | --- |
| `COMPLETED` | Every task implemented and recorded, with nothing pending | No |
| `COMPLETED_WITH_WARNINGS` | Work delivered, with pendings, omitted verifications or unfinished tasks identified | Never |
| `BLOCKED` | Mandatory impediment: security, integrity, permission, cancellation or unusable runtime | No |

In a multi-spec selection, the result is `BLOCKED` when the invocation is
cancelled, when a spec hits a mandatory impediment or when nothing is delivered.
The report names every spec that failed, was blocked or was never executed. None
of the three results grants `audited`.

## What stops the flow and what is recorded

**Stops the flow (mandatory impediment):** security, permission or isolation
violation; directory escape; persistent-state corruption; unusable runtime; your
explicit cancellation; an integrity failure that makes continuing unsafe.

**Recorded, and the flow continues (pending item):** failing functional test,
`tsc`, lint or formatting error, unproven textual criterion, documentary
divergence, incomplete acceptance evidence, non-essential documentary
inconsistency, stale test expectation and scope divergence without a safety
violation.

A pending item never becomes approval. The task record describes the work that
exists and names the unproven obligation. A file the task declared it would create
and did not create is a structural failure: it is not downgraded to a pending item
and it stops the flow.

## Completed task with a reservation

A task is `done` when the work it declares was executed and recorded — not when it
was never attempted. A reservation records that a verifier could not prove a
criterion. It does not reopen the task, does not block the next eligible task and
appears in the task evidence and in the final report. Certification decides later
whether the reservation is acceptable; implementation only records it honestly.

## Order and dependencies

Numerical task order is the preferred order, never an implicit dependency. A task
is blocked only by a dependency declared in its own section
(`**Depends on:** <ids>`) or by the legacy `## Task Order` contract. A task with no
declared dependency stays eligible even if another task failed.

## Validation cadence

- While working: focused checks and the tests directly tied to the change.
- In any implementation invocation (direct `/spec-implement` or `/spec-pipe`), the
  project quality bundle, the directed suite and the `validationCommands` declared
  by the task are not part of the invocation (`not-applicable`). Nothing is
  postponed and nothing is recovered at the end. No project configuration or
  environment variable re-enables that path.
- The quality commands remain available as your explicit action: CI, the pre-push
  hook and the `/spec-test` audit.

A failing test does not lose its signal: the result is recorded and the work
continues.

## Separate certification

`/spec-test <spec>` runs only when you explicitly request it. It is the sole owner
of the `implemented → audited` transition: it evaluates the existing
implementation, runs the applicable checks, writes a structured report to
`.dscode/reports/spec-test-<spec>-<timestamp>.json` and `.md` and grants `audited`
only when conformity is fully proven.

The audit does not modify code, specs or contracts, does not reopen tasks and does
not run automatic repairs. Finding problems is a normal result of the tool: the
spec stays `implemented` and the report is written. A spec already `audited`
reuses the previous certification, running no gates and writing no new report.

The report is input for `/spec-plan` in another session: planning revalidates
every finding against the current code, discards stale evidence and only then plans
corrections. The audit never creates a spec and never writes the roadmap.

## Stabilization

`/spec-stabilize [--cycles N] <selection>` is optional and runs only on explicit
request. It investigates the delivered implementation, finds relevant problems and
resolves them at the root cause, by refutation or by verification, until it
converges or the cycle budget ends.

There is no need to stabilize every delivered spec: use it when the spec is
critical or complex, a defect is suspected, or before an important audit or
release. When using both, stabilize before auditing — the
[Usage guide](guia_en.md) has the decision table.

The invocation runs in a dedicated technical session, isolated from the
conversation, and resumes from the ledger stored in `.dscode/stabilize/`. The
runtime controls the cycle: it numbers each round, compares finding identities,
applies the budget (3 by default, 6 at most) and returns the terminal verdict. The
model does not count cycles and does not declare convergence.

The command may modify code, but it never certifies: it does not run `/spec-test`,
does not grant `audited`, does not mark a task done that was never executed and
does not change the roadmap. `CONVERGED`, `PARTIAL`, `STALLED`, `INTERRUPTED` and
`BLOCKED` are command results, not roadmap states; `CONVERGED` is not `audited`.

Open `minor` findings stay recorded as visible pendings without blocking
convergence; open `critical` or `major` findings block. Optional improvements are
not defects and never require another round. Stabilization closes when no blocking
finding remains open in scope and no concrete relevant problem justifies
continuing — operational success never replaces `/spec-test` certification.

## Status progression

The canonical progression is `planned → verified → in-progress → implemented →
audited`.

`implemented` means the tasks actually executed were recorded — not that a quality
suite passed. `paused-resumable` is an operational state, not a roadmap status and
not certification. `audited` requires current certification from an explicit
`/spec-test` and is never inferred from checkmarks or from a delivery.

## Autoridade

- Implementation, delivery and certification policy: `sdd-contrato/sdd-base.txt` and `sdd-contrato/sdd-fluxo.md`.
- Executable stage authority: `src/sdd/stage-contracts.ts`.
- Command flow, responsibilities and results: `AGENTS.md`.
- Audit and certification: `docs/spec-test.md`.
- Stabilization and its cycles: `docs/spec-stabilize.md`.
- Execution, cost and cache policy: `docs/execution-policy.md`.
- Audit reports: `.dscode/reports/`.
- Stabilization ledger: `.dscode/stabilize/`.
