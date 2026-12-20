# `/spec-stabilize` — review and repair a delivered implementation

> **Canonical command document.** The SDD operating contract lives in
> `sdd-contrato/` (in the project checkout). This document describes the command and
> does not replace the contract.

## 1. What it is for

```
/spec-pipe  →  implemented  →  /spec-test  →  audited
```

The engineering step between delivery and certification was missing: review what
was delivered, find real defects, fix them and re-evaluate.

| Command | Responsibility |
|---|---|
| `/spec-pipe` | **builds** what the specification asks for |
| `/spec-stabilize` | **improves and stabilizes** what was already delivered |
| `/spec-test` | **audits and certifies** conformity |

One responsibility each. None replaces another.

## 2. When to use it

When the implementation already exists and you want it reviewed and repaired —
after a `/spec-pipe`, after work done directly in the code, or before requesting
an audit. The implementation does not have to be produced by the SDD: the source
of truth is the combination of applicable contracts, canonical documentation and
the effective behaviour of the software.

The command is **optional**. It never runs automatically from `/spec-pipe` and is
not a mandatory pipeline step.

Specs that are not fully delivered (`verified`, `in-progress`) can still be
stabilized: the prompt says explicitly that the implementation is partial and that
work never implemented is a gap to report — not a regression.

## 3. Selection

```text
/spec-stabilize 4040                 # one spec
/spec-stabilize 4010,4020,4030       # several
/spec-stabilize 4010, 4020, 4030     # spaces after commas are accepted
/spec-stabilize 1..16C               # range
/spec-stabilize --cycles 5 4040      # explicit budget (1..6)
```

A range follows the **canonical roadmap order**: from the first identifier's row
to the second's, inclusive, as they appear in `management/roadmap.md` — never a
lexicographic comparison. An unknown identifier, an inverted range, an
out-of-range budget or a spec with no implementation (`planned`, `proposed`,
`discarded`) produces a diagnostic and **nothing is executed**.

Leading zeros are normalized to the roadmap's canonical identity
(`04040` → `4040`).

## 4. Cycles

Each cycle has three activities:

1. **Find** — identify the scope, read the findings already persisted, read only
   the documents you need, locate the code that actually implements them, and
   follow the execution paths and the directly affected consumers. No exhaustive
   project review; the scope grows only on concrete evidence.
2. **Resolve** — for each relevant problem: confirm it, find the root cause, fix
   the root cause and verify with the smallest sufficient check. If the
   investigation shows the problem does not exist, close it as `refuted`; if it is
   a verification gap you can now verify, close it as `verified`. Neither requires
   changing code.
3. **Record and conclude** — record the cycle (full list, same `key`s,
   `verifications` naming what was actually run or inspected) and read the runtime's
   answer: the next cycle or the terminal result.

**The cycle is controlled by the runtime, not by the model.** The `stabilize-cycle`
tool opens the run (`action="begin"`), numbers and records each round
(`action="record"`), and answers with either the next cycle or the terminal
result. The model does not count cycles, does not decide progress and does not
declare convergence: it reports the **full** finding list with the same `key`
every round, and the runtime compares identities to learn what opened, what closed
and what remained open. The ledger lives in `.dscode/stabilize/`.

**Context isolation.** The invocation runs in a dedicated technical session,
without conversational memory and without the main session's history. It is the
same isolation mechanism the technical SDD stages already use: the command does
not need the conversation, and no cycle should re-send it. Continuity between
invocations comes from the persisted ledger and the evidence it holds — never from
replaying the chat.

## 5. Convergence

Convergence is a **runtime** verdict (`CONVERGED`), not a claim the model makes.
The runtime grants it when the cycle:

1. leaves no blocking finding open (open `minor` findings stay recorded as
   pendings) and reopens nothing already resolved;
2. produces no closure without proof (a `fixed` row with no observed change);
3. records an **investigation the runtime can observe** — a finding (whose closure is
always governed by evidence) or activity the session really executed.

The observed activity comes from the session's own durable records: an inspection
tool (`read`, `grep`, `inspect`, …) or a command/validation that actually ran, or
persisted evidence revalidated against the current bytes (a valid proof from a
previous cycle, or an audit intake revalidated at `begin`). A phrase in
`verifications` is not an observation: an empty report plus an arbitrary sentence
does not converge.

There is no unconditional second pass. The budget is a **ceiling**, never a
minimum: an honest pass that found nothing converges on the first cycle, and a fix
proven in the very cycle that discovered it does too. The one thing the runtime
refuses is an empty list with no corresponding work — that is not evidence of
stability.

Two rules make that verifiable instead of rhetorical:

- **An omitted finding stays open.** The comparison runs over the consolidated
  state (what the ledger already knew plus what the cycle reported), never over
  the report alone. Not mentioning a finding is not fixing it.
- **Forgetting closes nothing.** A finding leaves `open` only through an explicit
  transition (`fixed`, `refuted` or `verified`), and all of them require evidence.

The verdict is governed by the **current proof**: a `fixed` finding without a valid
proof — or whose proof was invalidated — does not count as closed, and an
inconclusive reading of a cited path prevents confirming stability. The terminal
reason names each condition separately (fix without valid proof, inconclusive
reading, invalidated proof) instead of grouping them as "not converged".

Before recording a cycle the model must ensure, within the selection, that no
critical or major defect remains open, every applied fix is verified and no related
regression remains known. Minor open findings stay recorded as pendings, and
material hypotheses or verification gaps are investigated or reported as
limitations.

The honest statement is: **"no relevant remaining defect was found in the
verified scope, according to the checks that were executed."**

### Operational sufficiency, severity and closure

Finding severity follows the universal scale of `AGENTS.md` ("Operational
sufficiency, evidence and closure"): **P0/critical** (security, integrity or
operational continuity), **P1/major** (relevant functional defect), **P2/minor**
(concrete limited-impact defect that may stay recorded as a pending) and
**P3/optional improvement** (not a defect and **not** recorded as a finding). In
the ledger, `severity` uses `critical|major|minor` for P0|P1|P2. Severity follows
real impact, not code location, and requires concrete evidence; hypotheses are
not defects and never justify a code change by themselves.

An open `critical` or `major` finding blocks convergence. An open `minor` finding
stays visible in the ledger and in the terminal report as a recorded pending and
**does not** block convergence. `preexisting-unrelated` stays informative. An
honest cycle that found no relevant new defect in scope is a valid result: there
is no obligation to find or fix something, and optional improvements never start
another round.

Stabilization may be closed when no blocking finding remains open in scope, the
proportional checks were recorded and no concrete relevant problem justifies
further code changes. Operational sufficiency is an engineering recommendation —
not an SDD state, not a substitute for certification, it grants no `audited` and
creates no gate. `/spec-test` keeps its strict criteria: an unmet or unproven
explicit requirement still prevents `audited`, whatever its operational severity.

### 5.1 What the runtime requires per finding

| Field | Rule |
|---|---|
| `key` | stable identity; **a duplicate is rejected** |
| `classification` | `confirmed-defect`, `probable-defect`, `verification-gap`, `preexisting-unrelated` or `hypothesis` |
| `severity` | `critical`/`major`/`minor` = P0/P1/P2; open `minor` is a recorded pending and does not block convergence |
| `status` | `open`, `fixed`, `refuted` or `verified` |
| `evidence` | **required** on any resolved status (at least 12 characters) |

A cycle that closes any finding must also report `verifications` — what was
actually executed and its result. Without it the record is refused, and the honest
alternative is to leave the finding open.

Classification and severity are **not decoration**: `preexisting-unrelated` stays
visible in every report without blocking convergence, and open `minor` findings
stay visible as recorded pendings without blocking. An open `critical` or `major`
finding blocks convergence of the selected work.

Once the ledger knows a finding, its classification is part of what the
investigation established: **changing it requires its own evidence** (the previous
row's text does not support the revision), and `verified` only closes a
`verification-gap`. A `confirmed-defect` does not become `preexisting-unrelated` or
`hypothesis` by relabelling, and an invalid row never erases the previous finding —
the previous classification stands and keeps blocking. The refusal is reported in
the `record` response.

The runtime does **not** re-run the work to check the evidence. It guarantees that
a fix cannot be declared with nothing checkable; the verification itself belongs to
whoever executes it — and certification still belongs to `/spec-test`.

### 5.2 Persisted proof per finding (`proofs`)

Every observed correction writes one row to the ledger's `proofs` field
(`.dscode/stabilize/<selection>.json`):

| Field | Meaning |
|---|---|
| `findingKey` | finding the proof belongs to |
| `path` | canonical path, relative to the real root, `/` separators, no `./` |
| `hash` | sha256 of the final bytes observed |
| `cycle` | cycle that observed those bytes |
| `mutationObserved` | the mutation was observed **and** attributed to this invocation |
| `staticVerification` | `satisfied`, `unsatisfied` or `unknown` |
| `history` | `valid` or `invalidated` |
| `invalidatedReason` | why the proof stopped being valid, when it did |

A proof carries **four independent facts** and never infers one from another:
byte identity (`hash`), observed mutation (`mutationObserved`), static verification
of the declared obligation (`staticVerification`) and historical validity
(`history`). Equal bytes prove identity — never authorship.

A fix counts as proven only when a proof with `history: valid` exists whose `path`
belongs to the files the **finding itself declares**. A finding that declares no
file has no link to check: the fix stays unproven, however much the project
changed.

**Revalidation without writing.** On resume the runtime re-reads the disk and
compares the hash: no file is written and no validation subprocess runs. An equal
hash keeps the proof intact; an unreadable path stays inconclusive — it never
becomes a refutation by omission; a divergence is credited only when this
invocation observed the mutation, and then the proof is extended to the final
bytes. An unobserved divergence invalidates the proof (`external-change`), as do an
absent path (`artifact-absent`) and a path outside the root (`path-outside-root`).
Historical invalidation is durable: reading the same old bytes again never
reactivates the proof.

**Absence is an observation of its own.** `missingFiles` records the paths cited
while absent. A path that reappears later is a **creation** — real progress, even
when the bytes match the previous fingerprint. Staying absent is not a new removal:
it was already counted once. A legacy fingerprint without `hash` follows the same
two rules; the persisted absence decides, never the size/mtime fallback.

## 6. Limits, configuration, cancellation and resume

- Default budget: **3 cycles**; the maximum is **6**. The runtime refuses a cycle
  beyond the budget.
- Configure with `--cycles N` (1..6). The value is validated before any mutation,
  reaches the persisted ledger, and no configuration exceeds 6.
- **The budget belongs to the invocation, not to the run.** A resume after
  `PARTIAL` opens a fresh budget over the same history — the accumulated record is
  preserved and the cycle is never refused as "4/3".
- Convergence ends the run early.
- **Progress is observed, never declared:** a new finding, a closed fix, a reopened
  regression — or a **real content change** in a cited file (a hash different from
  the stored one). The mutation registry records the transition it observed against
  the file's PREVIOUS content: rewriting identical bytes is an attempt, not a
  change, and is not recorded. Re-typing the file list or sending a longer
  `verifications` array changes nothing: the runtime does not treat text as work.
- **Stagnation**: a round that opens nothing, closes nothing, reopens nothing and
  reports no new work while findings remain open ends as `STALLED` — a round that
  cannot progress is never repeated.
- **Ownership and resume.** The ledger records the run's owner (session,
  **invocation** and a liveness record with PID and heartbeat). An `active` run
  belongs to whoever opened it: another invocation is refused. `takeover: true` is
  **not** sufficient proof, and neither is a DIFFERENT invocation identity:
  distinct identities only show the invocations differ, and two of them can coexist
  in one process. Recovery is authorised only when the execution-lock liveness
  authority classifies the owner as `DEAD` (PID gone or boot proof); a live or
  ambiguous owner keeps the ledger, and a ledger with no owner is never assumed
  dead — absence of evidence is not proof of death. The ambiguous case (live
  process, ended invocation) is resolved by the runtime's **durable interruption**,
  which writes the terminal state under the same lock, never by appropriation. The
  ownership change is written into the ledger.
- **Closing does not require changing code.** Recording the cycle is always
  admitted: there is no local tool-call ceiling (ADR-048), and a run cannot be
  left without a verdict because the only act able to close it was blocked. The
  absence of a write during an investigation is a valid state.
- **Finalization belongs to the runtime.** When the turn ends in a terminal veto
  (stagnation) with an `active` ledger owned by this invocation, the
  runtime persists `interrupted` with the reason, without requiring one more model
  tool call. The ledger's own ownership check refuses to close another
  invocation's run.
- **Cancellation (Esc) reaches the technical session.** `/spec-stabilize` runs in an
  isolated session, so the interface cancellation is directed at it — never at the
  conversation, which keeps its pointer, transcript and status intact. The same rule
  applies while the run waits for permission: cancelling ends the technical session
  and returns the pointer to the conversation. Approving or denying the permission
  also ends with the pointer back on the conversation.
- **Cancelling preserves and makes the run resumable.** The cancelled invocation's
  ledger is closed as `interrupted` with the reason, through the same finalization
  authority (same lock, same ownership check) — the corrections already recorded
  remain and a later invocation resumes the run. A verdict the model already
  recorded is never overwritten.
- An **exhausted budget** with findings still open ends as `PARTIAL`; every valid
  fix is preserved.
- **Resume**: a new invocation with the same selection continues the persisted
  ledger. Tracked-file identity is the **content hash** (not size or timestamp),
  the file set is **accumulated** across cycles, and a path that resolves outside
  the project (symlink) is never tracked. If external work changed a watched file,
  the runtime **discards** the stale findings and says why — the investigation
  restarts, and that is reported as invalidation, never as an integral resumption.
- **Two sessions** cannot write the same ledger at once: mutating actions run under
  the project's durable lock, and the second gets an explicit refusal instead of
  overwriting the first one's work.
- A **corrupted ledger** fails closed: the command refuses instead of inventing a
  fresh run.
- **Continuity:** an `active` ledger is unfinished work, not a verdict. If the
  model tries to conclude its response with the ledger still open, the session
  vetoes the conclusion through the **same mechanism** that already vetoes a
  pending plan: it injects the instruction to go back to `stabilize-cycle`
  (`record` or `interrupt`) and continues the turn. The veto shares the stall
  retry limit, so it cannot loop forever — it fails honestly. `converged`,
  `stalled`, `partial`, `interrupted` and `blocked` veto nothing: in those states
  the invocation really ended.
- **Isolation:** the ledger belongs to the session that opened it (`sessionId`).
  The veto only considers a run of **that** session — an active stabilization never
  blocks a plain conversation, another command, another session in the same
  project or an isolated SDD run. A ledger with no recorded owner vetoes nothing
  (it stays resumable through `begin`).
- **Remaining limit:** the veto keeps the invocation alive; it does not reopen an
  already-closed session nor start work after a cancellation. Resuming from a new
  session remains a user action.
- Validation is proportional: static inspection and directed tests during the
  cycles; broader validation only when the impact justifies it.

## 7. Results

`CONVERGED`, `PARTIAL`, `STALLED`, `INTERRUPTED`, `BLOCKED` are results of the
**command**, produced by the runtime, not roadmap states. None of them changes the
spec status, and `CONVERGED` is not `audited`.

The final report is generated from what the runtime observed: specs analyzed,
cycles actually executed, findings by status, per-spec traceability, declared
files, reported verifications and the reason the run ended.

## 8. Why it is not certification

Stabilizing is **not** certifying:

- `/spec-stabilize` never grants `audited` and never infers conformity.
- It does not run `/spec-test` and does not fabricate certifying evidence.
- It does not modify frozen contracts to fit the code, nor historical audit
  reports.
- It does not mark a task done that was never executed.

Certification remains exclusively with `/spec-test`, which runs only when the
user asks:

```text
/spec-test 4040
```

The audit verifies conformity without trusting the stabilizer's own assessment.
