# Audit with `/spec-test` — v21 guide

> **v21 active and ADR-033:** `/spec-test` is an **independent diagnostic auditor**, run **only on explicit request**. It evaluates the existing implementation, executes the applicable verifications and produces a structured report. It does not fix code, does not reopen tasks and does not run automatic repairs. `audited` is granted only when conformity is fully proven.

`/spec-test` has two forms with distinct purposes:

```text
/spec-test              → stack-discovered project validation
/spec-test <specNumber> → diagnostic audit of the spec
```

Without an argument, the command discovers project stacks and runs the canonical validation contract declared by the project. With a spec number, it audits the existing implementation and is the sole owner of `implemented → audited`. When the audit finds problems, the status stays `implemented`, the diagnosis is persisted and no task is reopened; `/spec-pipe` remains free to deliver independent work.

The audited scope separates three things that used to arrive as one list: what the contract **declares**, what the impact analysis **enumerated completely**, and what it merely **reached**. Only the first two form the runnable set; a test reached after an enumeration cap goes to `undeterminedFiles`, which is reported and never executed as if the enumeration had completed. A truncated enumeration therefore never certifies what it did not enumerate — and no longer runs it either.

## Diagnostic audit

The audit reuses the existing authorities — gate runner, acceptance criteria, Assurance and deterministic evidence — without creating a second verifier. Each finding records:

- a stable identifier;
- the originating spec and affected requirement;
- category: proven functional defect (`implementation-defect`, observed by a compiler/linter/build), test failure (`test-failure`, an executed test command), divergence between criterion and implementation (`criterion-divergence`), insufficient evidence (`insufficient-evidence`), security problem or documentary divergence, plus verifier failure (`verifier-failure`);
- severity and status (`proven`, `suspected` or `unverifiable`);
- files and symbols involved;
- observed and expected behavior;
- reproducible evidence: for command failures, provider, command, real exit code and signal, the output's final (most relevant) excerpt, explicitly declared truncation and persisted log paths when the output itself names them;
- an objective technical recommendation.

The operational P0–P3 classification of `AGENTS.md` ("Operational sufficiency, evidence and closure"), when applied to a finding, guides engineering effort and does **not** change certification criteria: a required requirement that is unmet or unproven keeps the spec at `implemented`, whatever its operational severity. The audit remains strictly diagnostic and never repairs code.

The same gate arrives through both projections (`GATE-x` and `x`); the canonical identity is normalized by the certification's own policy, so one failure yields a single finding with every piece of evidence. A textual failure never becomes a code defect automatically, and a global validation failure is not attributed to a specific requirement without a causal link — the finding names the shared cause instead. Required constraints that were not proven are individualized from the contract and the Assurance state, preserving the distinction between a historical `satisfied` and the current run's verification.

Absence of evidence is never approval. The report is written to `.dscode/reports/spec-test-<spec>-<timestamp>.json` and `.md` through the same artifact mechanism used by `/report`, with a manifest as the sole commit marker. Only reports confirmed by the manifest — matching identity, kind and paths — are consumed. Persisted findings are bounded to 200 per report; beyond that, the report records the observed total and the truncation structurally, and an omitted finding is never conformity. It is self-sufficient and can be consumed by `/spec-plan` in another session: planning revalidates every finding against the current code, discards stale evidence and only then plans corrective specs. No spec is created automatically and the audit never writes the roadmap.

## Result states

| State             | Meaning                                                            | Roadmap                            |
| ----------------- | ------------------------------------------------------------------ | ---------------------------------- |
| Certified         | audit executed and full conformity proven                          | `implemented → audited`            |
| With findings     | audit executed and found problems                                  | `implemented` preserved            |
| Inconclusive      | audit executed without enough evidence to conclude                 | `implemented` preserved            |
| Not executed      | the audit never started                                            | unchanged                          |
| Already certified | a previous certification was verified and reused; no new audit ran | `audited` preserved, no new report |

An audit with findings is a successful execution of the tool; it is not an execution failure and it never authorizes an automatic repair. An execution over an already `audited` spec reuses the previous certification: no gate runs again, no new report is created and the result is `already-certified`. No state grants `audited` without real approval.

## Stack-discovered project validation

| Detected stacks        | Provider          | Precedence                                                                                                    |
| ---------------------- | ----------------- | ------------------------------------------------------------------------------------------------------------- |
| TypeScript and Node.js | `typescript-node` | `test:full`, then `test`; manager declared by `packageManager`, then an unambiguous lockfile                  |
| Go                     | `go`              | safe, ordered `go.work` modules; otherwise a single module with `go test -mod=readonly ./...` when compatible |
| Java                   | `java`            | unambiguous Maven or Gradle; platform wrapper before a global installation; `test` task/goal                  |
| Rust                   | `rust`            | default `cargo test` behavior, with `--locked` when a lockfile exists                                         |

TypeScript and Node.js are deduplicated into one execution. Informational stacks remain visible but do not produce false unavailability. Deno is not supported yet.

## Terminal receipts

An initiated `/spec-test <specNumber>` execution that writes no new certification — because it was refused or because it reused a previous certification — ends with exactly one of the receipts below, each naming the observable fact that produced it:

| Receipt | Condition |
| --- | --- |
| `already-completed` | The spec already converged (`roadmap=audited` and Assurance `completed`) and the persisted proof was revalidated against the current contract and policy; the previous certification is reused with zero gates and zero mutations. If the proof cannot be revalidated, the same receipt is returned with `certification-reuse-refused` and no gate runs. |
| `cancelled` | The user cancelled the audit. A signal already aborted at entry acquires no lease, runs no preflight, executes no gate and writes no intent; an abort observed after the gates but before the commit also writes no certification. User cancellation always appears as `cancelled`, never as `lease-lost`. |
| `completion-not-available` | No Assurance contract exists for the spec; the transaction fails closed before any mutation and creates no default state. |
| `corrupt-execution-state` | Under the lease, the execution-state inspection failed or a blocking corrupt artifact exists for the spec; the transaction does not proceed and no certification is written. |
| `lease-lost` | The spec lease was lost during the run or in the guard immediately before the commit; after the loss there is no mutation and no certification. This receipt names lease loss exclusively. |
| `not-eligible` | An eligibility precondition refuses the audit: validation trust continuity, Assurance precondition, post-gate state other than `testing`, missing or incomplete current proof, documents, ledger, journal or workspace changed during the run, or refused gates and certification criteria. Nothing is certified. |
| `pending-commit-blocked` | Pre-commit recovery under the lease failed, threw or left a pending execution for the spec; the transaction is blocked before creating a new intent. |
| `roadmap-outcome-unknown` | The roadmap status could not be read strictly; the transaction fails closed because the transition outcome cannot be determined safely. |
| `spec-locked` | Another execution holds the spec lease; `/spec-test` does not run concurrently, acquires no lease and executes no gate. |
| `testing-transition-failed` | The strict Assurance transition to `testing` was refused; the diagnostic names the observed state, the required state and the owner of the resumption, and no gate runs. |

The set is closed: this delivery creates no new receipt, and the ten values above are the complete vocabulary of refusal and reuse terminal receipts for `/spec-test`.

## Per-spec audit

`/spec-test <specNumber>` operates within the spec completion flow. The adapter runs the required gates, records evidence, and permits completion only when Assurance and the current contract-bound proof establish the result. A roadmap status of `audited` alone does not authorize completion. When the audit refuses or finds problems, the roadmap stays `implemented` and the report is persisted.

### Certification test scope

Certification uses its own selection authority: the tests the spec **declares** plus the tests **reached** by the files actually changed. Expansion walks the reverse-import graph with cycle control and an explicit budget (4,000 nodes per file, 400 tests per file, 400 per spec).

Impact analysis observes and does not decide: the result carries `coverage` (`complete`, `partial` or `unknown`) and `provenance`, which names by KIND each entry that explains the observation (for example `enumeration-limit` and `read-failure`).

An interrupted enumeration never certifies what was not enumerated **and is not executed as if it had been**: tests reached after a cap go to `undeterminedFiles`, which is reported and never enters the executable set. The scope therefore separates three things that used to share one list — what the contract **declares**, what the analysis **fully enumerated**, and what was merely **reached**; only the first two form the executable set, and the third is reported.

Proportional **diagnostic** validation may execute the **known** files even under `partial`/`unknown` coverage, as long as the result names the coverage it ran under; that does not certify the unenumerated surface and never escalates automatically to `test:full`. **Certification** keeps consuming bound obligations (`decideCertification`): a coverage gap does not create an obligation, does not invalidate a valid proof and does not supply a missing proof. Tests declared by the contract survive the enumeration limit — the limit cuts what was merely reached, never what was declared.

A **selected** plan is the only scope authority. Each adapter declares, together with the command, the **structured binding** it executes: which selected files that command covers and at what real granularity (`file`, `package` or `project`). Preparatory commands (for example `dotnet restore`) execute no test and do not count as coverage. Before any spawn, the executor checks that every test command is bound, that no command widens the selection (`.`/`./...`/`--all`), and that the union of the bindings covers every file in the plan. In a mixed project, the registry routes each file to the adapter that claims it and proves set coverage before execution. When the binding is missing — a `pytest` with no target, an opaque Makefile target, a .NET file with no mappable project, a file no adapter claims — the result is `scope-unsupported` **before any spawn**, and the broader command never runs presented as a selected scope. The legacy `scopedTestFiles` field is derived from the plan and never overrides it. A `full` plan stays broad by decision.

### Whole-unit refusal (Go and .NET)

The Go and .NET runners execute only the whole unit — a Go package and a .NET project — and cannot address an individual selected file. Under a `selected` plan both providers resolve to `available: false` with `reason: "scope-unsupported"` and `details.cause: "unit-wide-runner-cannot-address-selected-files"`, decided by the plan itself before resolving root, executable or manifest and before any spawn. No command is emitted: there is no package-granularity binding in Go and no project-scoped command family in .NET, including `restore`. An explicit `full` plan keeps producing the broad recipe and a `none` plan still executes zero subprocesses.

`/spec-pipe` neither runs this selection nor the scoped set: it delivers the implementation. Certification is an explicit `/spec-test` act, which reuses the selection authority when it runs.

Under a `selected` plan, the Node adapter credits only an invocation whose implementation it recognizes: the build-generated identity covers the runner, the modules that control selection and dispatch, and the observation worker (`run-tests.mjs`, `test-runner-core.mjs`, `test-suites.mjs`, `test-affected.mjs`, `test-observation-worker.mjs`). Validated path, argv and `cwd` build the recipe; a file at the canonical path with copied markers is a different implementation and is refused. Extra arguments (`--list`, a fixed `--file=`, `--mode=`, `--filter=`), `pre`/`post` hooks and `script-shell` in the project `.npmrc` resolve to `scope-unsupported` before the first subprocess. When recognized, the invocation is executed **directly** — resolved Node executable, verified runner and arguments derived from `plan.files` — with no manager script shell, so user-level or global npm configuration is never in the execution path. The validation environment inherits no `NODE_OPTIONS`: an inherited preload neither prints a result nor exits before the runner. The selected files are grouped into one invocation (6,000-character line budget, split into batches). The native `node --test <file>` path remains eligible per file when the project declares no `test:single`. Certification only accepts `passed` when the executor collects, at the origin (the coordinator that creates and terminates the workers), the structured per-file events before sanitization and the first capture cut — including the load event the worker emits when the test file is actually imported, so exiting 0 before loading the test never produces `PASS` — and they cover exactly `plan.files`; stdout stays diagnostic. An absent, incomplete or extra observation — including a path with spaces — keeps the exit code and planned count as facts, but prevents `passed` and records the insufficiency. The evidence travels through the backend and the gate: `ValidationExecutionResult` and the execution adapter carry `fileEvents`, so the same batch passes under the direct executor and under `trusted-local`; a backend that does not produce the required observation never results in `passed`. evidence travels over signed IPC, and no temporary file exists in the certifiable path. The loader proof resolves the `import` entry the worker actually loads and links it to the version the lockfile pins; a mismatch between the install and the lock refuses the plan with its own cause. Completion is observed inside the worker: it runs `node:test.run({ files: [target], isolation: "none" })` and only when the run ends does it send, over IPC, a terminal signed with HMAC-SHA-256 using the per-worker key the coordinator generated and delivered once; exiting 0 before the end — including after `process.emit("beforeExit")` — produces no terminal, and a forged message is discarded. The coordinator credits `PASS` only after verifying the signature and observing the child's successful exit, and the same observation travels through the executor and `trusted-local`. An explicit `full` plan stays broad and `none` executes zero subprocesses.

### Observation proof (revision 2)

A file is credited only when the observation worker emits, at the natural end of its own stream, **one single** signed global `test:summary`. Counts come from that authenticated summary — never from an exit code or a printed line. `cases` exists only on `PASS`/`FAIL`; a file that prints `# tests 999` and exits 0 yields `NO_EXECUTION` and no count at all.

Every case origin is observed on `test:enqueue`, `test:pass` and `test:fail` and compared with the plan. An origin `*.test.{js,cjs,mjs,ts,tsx,cts,mts}` outside the plan is `extra` and fails the file; a helper without that suffix may register shared cases without becoming `extra`.

The HMAC key is generated by the executor/coordinator and delivered **once**, over IPC, after `ready`; it never appears in the environment, argv or a file. The worker environment removes `NODE_OPTIONS`, `NODE_TEST_CONTEXT` and the `DSCODE_OBSERVATION_*` variables, so an injected preload cannot speak before the observer.

The terminal is bound to the revision, `executionId`, command, batch, route and target(s). The first authenticated violation of binding, phase or uniqueness — including a repeated `ready` — invalidates that child's proof. A missing terminal, an invalid terminal or a forced collection produce `NO_EXECUTION` with the raw exit code and signal preserved; timeouts and cancellation keep their real classification. Each envelope is capped at 16 KiB; identities and paths travel intact, the failure name is capped at 240 characters and the assertion at 400, with secrets masked **before** signing. The failure log writes the first effective failure (ignoring `todo`/`skip`) as a structured block before the tail, fully masked.

Current limitation, outside this proof: native routes (`node --test`) and opaque `full` can still be credited wrongly; a tampered loader is not refused by hash before it takes effect. Both are the next block's work and are never presented as conformity.

### Selected-target preflight

Before emitting any command, the Node adapter resolves **every** target the plan declared: it normalizes separators and the `./` prefix, preserves the declared spelling and resolves the real identity confined to the project. An absolute path, a `..` segment, a missing target, a non-regular target, a link that escapes the root and two distinct names for the same real identity (`duplicate-real-target`) invalidate the whole selection with `scope-unsupported` and zero commands. A single internal link keeps its declared name in argv and reports the real destination without leaking it into the command line.

The observation descriptor travels **per command** in the recipe: `transport: "ipc"`, `revision: 2`, route `canonical | native`, scope `selected | full`, `commandId`, `batchId` and the `{ declared, real }` pairs. The executor opens IPC only for a command carrying it and accepts records for those targets only; the terminal must close exactly the expected set. A command without a descriptor — including a project script — opens no channel and produces no proof.

## Results and security

`unavailable` means DsCode could not find enough safe evidence to select a command, found conflicting tools, or could not resolve a required tool. It is not a project test failure and includes an actionable reason.

Before starting each project-validation process, the UI previews the command and its risks. Commands may execute project code, and project tools may download dependencies, plugins, or wrapper distributions. DsCode never runs a separate installation command, creates wrappers, installs toolchains, or changes manifests on its own.

Project roots, manifests, wrappers, and working directories are canonicalized and must remain inside the project. Subprocesses receive a sanitized environment without DsCode credentials. Output is sanitized, streamed incrementally, and retained in bounded buffers; truncation is reported.

## Cancellation

For the no-argument form, `Esc` propagates a cancellation signal through the project-validation runner, providers, and executor; no later target starts after global cancellation. DsCode attempts bounded process-tree cleanup and reports its outcome.

The v21 architecture forwards explicit cancellation for `/spec-test <specNumber>` through **two combined authorities**: the caller's signal (`Esc`, the same TUI validation controller) and the lease channel. The combined signal reaches the gate runner; after the lease is lost or the run is cancelled, the audit performs no further persistent mutations and writes no certification. If the tool is still active, do not start a duplicate external operation; observe it through `/spec-debug <specNumber>`.

## Limitations

- Maven, Gradle, Cargo, Go, and JavaScript package managers may still access the network as part of normal behavior.
- Validation does not interpret CI files to invent commands.
- Missing required tools produce `unavailable`; DsCode does not select a preferred fallback.
- This command does not replace sandboxing, code review, or project CI gates.

Run `dscode --self-check` to diagnose an installation. The non-interactive check verifies required assets and providers in npm, SEA, and portable distributions.
