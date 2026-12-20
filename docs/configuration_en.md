# DsCode Configuration

This document has been consolidated into [configuration.md](configuration.md),
which is now the single source of truth for every `.dscode/settings.json` key:
type, default, runtime effect, sub-schemas and recipes.

The previous duplicate had drifted from the runtime — it still documented
`~/.deepcode/settings.json`, a user/global layer, `env.API_KEY` and
`webSearchTool`, none of which the current code reads. Keeping one canonical
document removes that failure mode.

## Trust configuration guard

The full description lives in
[§2 How the file is read](configuration.md#2-how-the-file-is-read). In short, a
model turn cannot rewrite `.dscode/settings.json`:

- **Structured writers.** `write`, `edit`, `batch`, `format`, `apply_patch`,
  `refactor`, `extract` and any other tool whose arguments name a path are
  denied when the target — or a symlink to it — resolves to the file.
- **Shell commands that name the file.** A command is denied unless it is
  provably read-only. `cat`, `grep` and read-only git queries are reads, not
  grants, and stay available.
- **Snapshots.** Creating or restoring a snapshot whose manifest carries the
  file is denied.
- **git is not inspected.** No subcommand, branch, index entry or tree is
  analyzed: `switch`, `checkout`, `branch -d`, `restore`, `reset`, `stash`,
  `merge`, `rebase`, `pull`, `clean`, `read-tree` and `update-index` run
  normally. The decision that matters is enforced where it is _made_: the
  runtime refuses to widen a trust decision it already observed in the same
  process (a restart is required), and the certification transaction refuses a
  trust-config change between the gate and the commit.

A refusal never writes the file, so `.dscode/settings.json` stays
byte-identical; only the user, or a command the user invokes, can change it.
