# dscode Permission Mechanism

dscode includes a fine-grained permission control mechanism. Before the AI assistant executes a tool call (such as running a shell command, reading/writing files, accessing the network, etc.), the system determines whether to auto-allow, auto-deny, or prompt for interactive confirmation based on your configured policy.

## Overview

Each time the AI assistant invokes a tool, the system automatically analyzes the **permission scopes** involved and makes a decision based on the permission configuration in `.dscode/settings.json`. For operations requiring user confirmation, an interactive prompt appears in the terminal with options such as:

- **Allow once** — allow this operation one time only
- **Allow for this session** — allow this tool for the rest of the session (offered for registered tools with unknown scope)
- **Always allow** — allow the scope and persist it in the project configuration so future calls skip the prompt
- **Always allow `<tool>` in this project** — trust this tool in the project
- **Deny** — deny this operation

## Permission Scopes

dscode defines the following 7 permission scopes, covering various risk scenarios for tool calls:

| Permission Scope | Description |
| ---------------- | ----------- |
| `read-in-cwd` | Read files. Reads are location-independent: the scope applies to any path the process can read, inside or outside the workspace |
| `write-in-cwd` | Create or overwrite files inside the current workspace |
| `delete-in-cwd` | Delete files inside the current workspace |
| `query-git-log` | Query Git history (e.g., `git log`, `git show`, `git blame`) |
| `mutate-git-log` | Mutate Git history (e.g., `git commit`, `git rebase`, `git tag`) |
| `network` | Access the network (e.g., `curl`, `npm install`) |
| `mcp` | Invoke MCP external tools |

There is also a special `unknown` scope used when the LLM cannot classify a command's side effects — **`unknown` always triggers a prompt**.

**Reads are not a trust boundary.** The runtime does not confine reads to the
workspace: the agent already reaches any readable file through `bash`, so a
location-based read denial added friction without protection. Mutation keeps an
absolute gate — a write, edit, batch, patch, extract or refactor targeting a
path outside the workspace is rejected. `trustedReadRoots` is accepted for
compatibility but is no longer required to read outside the workspace.

## Permission Configuration

Configure permissions in `.dscode/settings.json` at the project root via the `permissions` field. There is no user-level settings layer: the project file is the only source.

```json
{
  "permissions": {
    "allow": [],
    "deny": [],
    "ask": [],
    "defaultMode": "allowAll"
  }
}
```

### Configuration Fields

| Field | Type | Description |
| ----- | ---- | ----------- |
| `allow` | `string[]` | Permission scopes that are always auto-allowed |
| `deny` | `string[]` | Permission scopes that are always auto-denied |
| `ask` | `string[]` | Permission scopes that always trigger a confirmation prompt |
| `defaultMode` | `"allowAll"` \| `"askAll"` | Default behavior for scopes not explicitly listed in `allow`/`deny`/`ask`. Defaults to `"allowAll"` |

### Priority Rules

When a tool call involves multiple permission scopes, the decision follows this priority:

1. If any scope matches `deny` → **Deny**
2. If any scope matches `ask` → **Prompt**
3. If all scopes are in `allow` → **Auto-allow**
4. Otherwise → use `defaultMode`

**Shell commands carry every shell scope.** A command can read, write, delete,
use Git and reach the network, so its declared side effects are never trusted.
Denying any one of `read-in-cwd`, `write-in-cwd`, `delete-in-cwd`,
`query-git-log`, `mutate-git-log` or `network` therefore blocks **every** shell
command, not only the ones that use that scope. Use `ask` to confirm instead of
blocking.

**SDD stages cannot ask.** When the shell still needs an answer, DsCode asks once
**before** `/spec-pipe` or a stage command starts. "Allow once" covers only that
run; denying it means the run does not start. An explicit `deny` is never asked.

### Example: Relaxed Mode (default)

```json
{
  "permissions": {
    "defaultMode": "allowAll"
  }
}
```

Default behavior: all operations are auto-allowed with no confirmation required.

### Example: Strict Mode

```json
{
  "permissions": {
    "allow": ["read-in-cwd", "write-in-cwd", "query-git-log"],
    "defaultMode": "askAll"
  }
}
```

With this configuration:
- Reading/writing inside the workspace and querying Git history → auto-allowed
- All other operations → require user confirmation

## Persistence

When you choose **Always allow** in a permission prompt, the corresponding scope is written to the project's `.dscode/settings.json`:

- The scope is appended to the `permissions.allow` list
- If the scope was previously in `deny` or `ask`, it is automatically removed
- Duplicate scopes are not written again

Choosing **Always allow `<tool>` in this project** records `trust.tools.<tool>.approved = true` in the same file. Subsequent calls involving the same scope or tool will no longer prompt for confirmation.

## Trust Configuration Guard

Permission scopes decide *whether* a shell command may run. The trust
configuration guard answers a narrower question independently of how
`permissions` is configured: a model turn can never rewrite the project's
`.dscode/settings.json`, because that file holds the trust policy and the
encrypted credentials. Only the user, or a command the user invokes, may
change it.

The guard inspects the CALL, never the repository:

- **Structured writers.** `write`, `edit`, `batch`, `format`, `apply_patch`,
  `refactor`, `extract` and every other tool whose arguments name a path are
  denied when the target — or a symlink to it — resolves to the file or to a
  sibling variant such as `settings.json.lock`.
- **Shell commands that name the file.** A command is denied unless it is
  provably read-only. `cat`, `grep` and read-only git queries are reads, not
  grants, and stay available.
- **Snapshots.** Creating or restoring a snapshot whose manifest carries the
  file is denied.
- **git is not inspected.** No subcommand, branch, index entry or tree is
  classified or probed: `switch`, `checkout`, `branch -d`, `restore`, `reset`,
  `stash`, `merge`, `rebase`, `pull`, `clean`, `read-tree` and `update-index`
  run normally. git belongs to the user, and a guard that blocks legitimate
  work is a defect, not protection.
- **The trust decision has its own owner.** Widening is refused where the
  decision is *made*, not guessed from command text: the runtime refuses to
  widen a trust decision it already observed in the same process (a restart is
  required), and the certification transaction refuses a trust-config change
  between the gate and the commit. That authority covers every writer — git, an
  editor, another process.

A refusal never writes the file, so `.dscode/settings.json` stays
byte-identical. `.dscode/.gitignore` excludes the folder by default, so a checkout can
only materialize the file when a user force-added it — that user's own
committed configuration, not a model grant.
