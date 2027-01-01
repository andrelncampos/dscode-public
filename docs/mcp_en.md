# MCP servers in DsCode

DsCode connects to MCP (Model Context Protocol) servers and exposes their tools
to the assistant under the name `mcp__<server>__<tool>`, for example
`mcp__github__search_code`. Parts outside `[A-Za-z0-9_-]` receive a
deterministic suffix derived from the original identity; under collisions each
identity keeps its own name, so removing a server or tool never transfers the
name (or its authorization) to another identity.

## Where to configure

MCP servers are configured per project in `.dscode/mcp.json` at the project
root. There is no global MCP layer. The legacy `mcpServers` field in
`.dscode/settings.json` is ignored and never starts a server.

Precedence when two origins use the same name: session server (programmatic,
in memory only), `.dscode/mcp.json`, project specification, local skill and
built-in skill. A lower-precedence origin never overrides a higher one. Every
origin passes through the same validation; an invalid entry is rejected with a
diagnostic and never blocks the remaining ones.

```json
{
  "servers": {
    "local-node": {
      "type": "stdio",
      "command": "node",
      "args": ["tools/mcp-server.mjs"],
      "cwd": ".",
      "env": { "API_TOKEN": "<token>" }
    },
    "local-http": {
      "type": "http",
      "url": "http://127.0.0.1:3000/mcp",
      "headers": { "X-My-Header": "value" }
    },
    "remote": {
      "type": "http",
      "url": "https://example.invalid/mcp",
      "headers": { "Authorization": "Bearer <token>" }
    }
  }
}
```

## Guided configuration (`/mcp` central)

Choosing **New server** (or **Add a server** on an empty list) opens four options, with
guided configuration selected first:

1. **Guided configuration** — recommended; choose a profile and fill only what you know
   (address, key, database, user and password).
2. **Import JSON configuration** — reuses the existing analysis/atomic write and lets you
   fill pending values without editing JSON.
3. **Manual configuration** — the full form for advanced users.
4. **Back**.

Every journey converges on the same validation, review, storage in `.dscode/mcp.json` and
central management. Review shows name, service, credential-free destination, credential
state, pending items and activation, with sanitized technical details and the actions
**Save and test connection**, **Save without testing**, **Back to editing** and **Cancel**.
No connection, process or package installation happens while filling or reviewing.

### Initial profiles

- **SmarterASP.NET**: Streamable HTTP at `https://mcp.site4now.net/mcp` with
  `Authorization: Bearer <key>`. Only connection name (default `smarterasp`) and API key
  are requested; header, scheme and URL are generated automatically. An accidental pasted
  `Bearer` prefix is not duplicated. Get the key in SmarterASP.NET panel → Account Settings
  → Hosting API Keys; prefer read-only credentials when sufficient.
- **DBHub (databases)**: PostgreSQL, Microsoft SQL Server, MySQL and MariaDB. Offers
  individual fields (mapped to `DB_TYPE`, `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`,
  `DB_PASSWORD` with editable conventional ports) or a connection string (`DSN`). `DSN`
  and `DB_PASSWORD` are confidential; DSN and the `DB_*` set are not sent together. The
  default uses `npx -y @bytebase/dbhub@2.3.0 --transport stdio` (explicit verified version)
  and also accepts an existing local installation. Review warns that testing with `npx`
  may download/install the package and that an MCP handshake does not prove database
  access; recommend a least-privilege database account.
- **HTTP without authentication**.
- **HTTP with Bearer Token**: asks only for the token; `Authorization: Bearer <token>` is
  generated and a duplicated prefix is stripped.
- **HTTP with API Key**: suggests `X-API-Key`, accepts the service-documented header and
  marks the key confidential regardless of header name.
- **HTTP custom**: address and additional headers with per-value confidential marking.
- **STDIO custom**: command, arguments, working directory and environment/credentials.

### Manual form and HTTP authentication

The manual form also shows **Authentication** (No authentication, Bearer Token, API Key,
Custom). Bearer asks only for the token and generates the header; API Key asks for header
name and value; Custom exposes additional headers in the editor. Header names differing
only by case are prevented and unrelated headers are preserved. For existing
configurations, the scheme is recognized only when unambiguous; otherwise it is treated
as custom without changing values.

In the STDIO form, **Credentials and access parameters** is shown directly (not only under
advanced settings) with guidance to use the names documented by the server. The editor
still adds/edits/removes any permitted variable and allows marking a custom value as
confidential.

## Fill-oriented import

Import interprets JSON through the existing authority (`.dscode/mcp.json` is the only
destination). Clearly identifiable placeholder markers (for example `YOUR_TOKEN`,
`REPLACE_ME`, `<...>`, `env.DB_PASSWORD`, `env.DSN`, `url`) are presented as pending fields
with friendly labels and can be filled in the TUI before review. References such as
`${VAR}` are **not** substituted automatically: they may be legitimate interpolation
interpreted by the server; the original value is preserved unless the user explicitly
replaces it. Imported content is never executed or rendered, and multi-server import stays
atomic with conflict handling and encrypted credentials.

## Editing, credentials and compatibility

- Profile-authored servers persist an optional `profile` identifier in the canonical
  configuration; it is never sent to the remote server or child process.
- Editing a profile server reopens the guided form (for example changing the
  SmarterASP.NET key or DBHub database/address/port/user/password without editing JSON or
  environment variables). If the profile became incompatible with the technical
  configuration, the manual form is used as fallback without discarding data.
- Previous configurations without `profile` remain fully usable and are not converted
  automatically; activation, `disabledTools`, encrypted credentials and extra
  headers/environment are preserved.
- The credential manager also lists explicitly confidential fields (`env.NAME` /
  `headers.NAME` persisted in `secretFields`) and always shows “Credential configured”
  instead of the value.
- For known Bearer credentials (SmarterASP.NET, HTTP Bearer or an existing
  `Authorization: Bearer`), replacement accepts only the token/key or a value with repeated
  `Bearer` prefixes and persists exactly one `Bearer` prefix; empty values or only the scheme
  name are rejected before writing. Basic and custom headers remain literal full values.
- Guided DBHub editing is non-destructive: existing command, arguments (including extra
  arguments and their order), working directory, extra variables (even `DB_` names not
  managed by the profile), activation, disabled tools and untouched envelopes are preserved;
  only profile-managed fields change when explicitly switching between DSN and fields.
- The HTTP API-key profile records its managed header in `apiKeyHeader`; changing the header
  removes the previous one, updates `secretFields` and preserves unrelated headers. Ambiguous
  legacy configurations (multiple confidential headers without metadata) or incompatible
  profiles open the manual form with a notice and no data loss.

## Adding profiles during DsCode development

Profiles live in `src/common/mcp-config-profiles.ts` as simple typed declarative records
(`id`, internationalized names, description, documentation, fields with label, hint, type,
required, default, validation and sensitivity) plus pure transformation functions
(`build`/`parse`/`onFieldChange`). The guided form is generic and reusable; adding a profile
requires no MCP engine change, no CRUD duplication and no component duplication. All
validation, encryption, credential resolution and storage stay centralized in
`mcp-config-authority`/`mcp-secret-field`. Do not add a marketplace, remote catalog,
plugins or a template language.

## Current limitations

- OAuth is not implemented in this version.
- Encryption covers classified or explicitly marked `env`/`headers` values; credentials
  placed in command arguments or the transport URL have no compatible secure storage and
  the TUI only reports this limitation without silently moving them.
- The connection test verifies the MCP transport and tool discovery; it does not test
  external service functionality (for example real database access) and does not run
  tools that could modify external services.
- Unknown servers remain manually configurable, but variable/header names must follow the
  server's own documentation.

## Server fields

| Field           | Transport  | Required                        | Description                                                                                                                                                                                                                                                |
| --------------- | ---------- | ------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `type`          | both       | yes (inferred for legacy stdio) | `stdio` or `http`                                                                                                                                                                                                                                          |
| `command`       | stdio only | yes                             | Executable to start (`node`, `python`, `dotnet`, `npx`, absolute path or Windows `.cmd`). Relative paths with a separator are resolved against the effective `cwd`; bare commands still resolve through `PATH`. For `npx`, `-y` is prepended when missing. |
| `args`          | stdio only | no                              | Arguments for the command                                                                                                                                                                                                                                  |
| `env`           | stdio only | no                              | Environment variables delivered to the process; configured credentials are passed through                                                                                                                                                                  |
| `cwd`           | stdio only | no                              | Working directory; absolute or relative to the project root. Defaults to the project root.                                                                                                                                                                 |
| `url`           | http only  | yes                             | Exact HTTP(S) endpoint (Streamable HTTP)                                                                                                                                                                                                                   |
| `headers`       | http only  | no                              | HTTP headers sent on every request                                                                                                                                                                                                                         |
| `disabled`      | both       | no                              | `true` disables the server without deleting the entry, cancelling pending operations and terminating processes                                                                                                                                             |
| `disabledTools` | both       | no                              | Tool names hidden from the assistant; changes update the catalog without restarting the server or requiring new trust                                                                                                                                      |
| `profile`       | both       | no                              | Optional guided profile identifier used when editing; local metadata never sent to the remote server or child process                                                                                                                                      |
| `secretFields`  | both       | no                              | Explicit custom confidential field identifiers (`env.NAME` or `headers.NAME`); validated and used by classification/encryption                                                                                                                             |

Fields of the other transport are rejected (for example `url` in `stdio` or
`cwd` in `http`). Server names `__proto__`, `constructor` and `prototype` are
rejected.

### Examples per stack

```json
{
  "servers": {
    "node": { "type": "stdio", "command": "node", "args": ["servers/mcp.mjs"] },
    "python": { "type": "stdio", "command": "python", "args": ["-m", "my_mcp_server"] },
    "dotnet": { "type": "stdio", "command": "dotnet", "args": ["run", "--project", "McpServer"] }
  }
}
```

On Windows, `.cmd` commands are started directly with correctly escaped
arguments, without an intermediate shell for ordinary executables.

## Transports and protocol versions

The client uses the official TypeScript SDK `@modelcontextprotocol/client` v2
behind an internal adapter. Supported transports:

- **STDIO** (`command`, `args`, `env`, `cwd`) for local servers.
- **Streamable HTTP** (`url`, `headers`) for local or remote servers. The
  configured endpoint is used exactly as written; no path is appended and there
  is no automatic fallback to other transports.

Negotiation covers the 2025 era (`2025-11-25`, `2025-06-18`, `2025-03-26`,
`2024-11-05`, `2024-10-07`) and the 2026 era (`2026-07-28`), decided by the
client at connection time. This product does not implement OAuth or the legacy
HTTP+SSE transport.

## Secrets and trust

Keep secret values out of plain text. The normal flow is the `/mcp` central:
enter the sensitive header/variable in the server form (or in **Manage
credentials**) and the value is encrypted before being written. For
compatibility, the same secret can be stored with:

```text
/mcp-set-secret <serverId> env.GITHUB_PERSONAL_ACCESS_TOKEN
/mcp-set-secret <serverId> headers.Authorization
```

The command asks for the value and stores it encrypted in `.dscode/mcp.json`. Classification
preserves the legacy rules (`_TOKEN`, `_API_KEY`, `_SECRET`, `_PASSWORD` and the headers
`Authorization`, `Proxy-Authorization`, `X-API-Key`) and also recognizes known credential /
connection-string names (`DSN`, `DATABASE_URL`, `CONNECTION_STRING`, `PASSWORD`, `TOKEN`,
`API_KEY`, `SECRET`, and others), confidential fields explicitly declared by a profile, and
custom fields persisted in `secretFields` (`env.NAME`/`headers.NAME`). Those identifiers are
validated and restricted to the `env`/`headers` containers. Decryption happens in memory only;
a decryption failure blocks only the affected server.

Project, spec and local-skill servers require trust before starting; only
product-controlled built-in skills are exempt. Approval is bound to the
effective identity of the approved configuration (project, origin, transport,
command, arguments, working directory, endpoint and relevant configuration,
including `env`/`headers`). Material changes invalidate the previous approval
and require a new decision.

Permanent decisions live in `~/.dscode/mcp-trust.json` (outside the project)
and contain only the configuration digest and date — never credential values.
Project files, including the old `trust.mcpServers` entry in
`.dscode/settings.json`, cannot fabricate approval. **Allow once** applies to a
single connection; **Deny** blocks the connection and a current explicit denial
overrides a previous permanent approval for the same configuration. Approving a
server never restarts independent healthy servers. Trusting a server never
grants unrestricted authorization for its tools.

## Policies, permissions and usage

Steering rules in `AGENTS.md` follow this format:

```text
- MCP: allow mcp__github__*
- MCP: ask mcp__postgres__query
- MCP: deny mcp__shell__exec
```

Skill rules apply only to servers effectively owned by that skill (bound to the
owner and server name): a skill never authorizes a project server or another
skill's server that merely shares the same textual name, and ambiguous legacy
rules do not widen authorization when they do not match the current identity's
exported name. The MCP policy does not replace DsCode's general permission
authority: `deny` always blocks, `ask` depends on authorization effectively
granted under the general policy, and `allow` cannot bypass higher security
restrictions. In autonomous SDD sessions, an `ask` that cannot be answered is
denied (fail closed). Scope, connection state, disabled state and
`disabledTools` are validated again at call time, and the executor's
`AbortSignal` reaches the transport. The `/mcp` policy screen renders the same
effective policy used at dispatch.

Type `/mcp` to open the MCP **management central**. It is the primary way to
add, import, edit, test, disable and delete servers without editing JSON by
hand. The same central opens from the command menu and from the MCP area of
`/settings` (**Manage MCP servers**); Esc returns to the navigation origin. To
invoke a tool, describe the task in the conversation.

On the main screen:

- **+ New server** opens the form. Choose the connection type (**Local process —
  STDIO** or **HTTP endpoint**) and fill only that transport's fields. Arguments
  are an ordered list of strings (spaces, quotes and paths are preserved).
  **Advanced settings** reveals working directory and environment variables (the
  default directory is the project root). **Initial state** lets you create the
  server already disabled.
- **+ Import JSON configuration** accepts `{ "servers": { ... } }`,
  `{ "mcpServers": { ... } }` (import-only format) or a single server
  configuration. Analysis is local and deterministic: nothing is executed,
  installed or connected. The pasted JSON is never rendered in the terminal (it
  may carry credentials): the surface shows only the received size and review
  happens in the form with sensitive fields protected. Invalid entries and name
  conflicts are reported; with several servers you choose which ones to import; a
  conflict offers cancelling that entry, choosing another name or editing the
  existing server. A conflict never overwrites an existing server, and the
  confirmed set is written in a single batch: if any chosen entry fails before
  the write, nothing is persisted and the central names the entry to review.
- **Enter** on a server opens the action menu: **Edit configuration**, **Test
  connection**, **Tools and permissions**, **Manage credentials**, **History and
  diagnostics**, **Disable/Enable server** and **Delete server**. Skill, spec and
  session servers are shown with their origin and are read-only here. Servers
  awaiting authorization also open the menu, with **Review authorization** as the
  priority action, without preventing edit, credentials, disable, diagnostics or
  delete.
- **Edit** reuses the same form with the current values; the server identifier
  cannot change after creation (it preserves trust, permissions, tool identity
  and the credential AAD). Text fields use the canonical editor (arrows,
  Home/End, Delete, paste and Ctrl+U to clear) and credentials stay masked.
  Changing the transport asks for confirmation when it discards the previous
  transport's fields. Cancelling with unsaved changes asks to confirm the
  discard.
- **Test connection** performs a real check: it reuses the active connection for
  a protocol call (`tools/list`, never executing business tools) or uses the
  canonical reconnect flow when needed, reporting the result and the reason. A
  disabled server asks for activation first.
- **Tools and permissions** lists discovered tools with availability and
  effective permission (**Allow/Ask/Deny**) and shows the effective outcome of
  the decision. The choice stores an individual rule for the exact tool, taking
  precedence over broad patterns; **Ask** stores an explicit `ask` rule and
  **Restore default policy** removes only that tool's individual rule. It also
  disables/re-enables tools (`disabledTools`, project servers only) and shows the
  real description and execution history. Disabling a tool never restarts the
  connection.
- **Manage credentials** shows only "Credential configured" for persisted
  credentials, with replace (masked input) and remove actions. Sensitive headers
  are recognised case-insensitively; the new value is encrypted by the single
  authority with the `mcp:<serverId>:<fieldPath>` AAD.
- **History and diagnostics** gathers executions, errors and recovery actions
  (edit configuration, manage credentials, try again, review authorization).
- **Disable** writes `disabled: true` to `.dscode/mcp.json`, cancels pending
  operations and keeps the server visible; **Enable** removes the flag and syncs
  the preserved configuration. **Delete** asks for confirmation with the
  non-destructive option selected by default and warns when a lower-precedence
  server with the same name becomes effective.
- **Reconnect** re-reads `.dscode/mcp.json` through the configuration authority,
  closes the previous connection and requires new authorization when the
  executable configuration changed; concurrent reconnects result in one active
  connection.
- Missing command, exited process, timeout, incompatible version, invalid
  endpoint, pending trust and authentication failures surface with
  distinguishable diagnostics.

Every write goes through the same configuration authority
(`src/common/mcp-config-authority.ts`): the current document is re-read, only
the affected entry changes, siblings are preserved and the file is written
atomically. An invalid `.dscode/mcp.json` is reported and never overwritten.
Persisted entries rejected by the schema stay visible in the central as
**Invalid configuration**, with a diagnostic, recovery of their editable fields
and deletion; they are never connected nor publish tools. If the edited entry
changed after the form was opened, the central warns instead of overwriting.
`/mcp-set-secret` remains available for compatibility, but the normal flow is the
central itself.

Tool results preserve text and `structuredContent`; `isError` is interpreted
and never recorded as success. Binary content (image, audio, blob) is not sent
to the model as base64: it is reported as a modality not rendered as text. Known
credentials configured for the server (secret-classified `env`/`headers`) are
redacted before publication in textual results, `structuredContent`, execution
history, logs and diagnostics while legitimate content is preserved.

Closing a local server (disconnect, disable, removal, manager shutdown or
failure) terminates the process and its controlled descendants: on Windows via
the process tree, on POSIX by capturing the tree with each PID's start identity
before signaling, without touching unrelated processes or recycled PIDs.

## Troubleshooting

- **Server fails to start:** check the command exists, `cwd` is valid, the
  configured variables are right and trust was granted.
- **Server does not appear:** check `.dscode/mcp.json` syntax and the diagnostic
  shown by `/mcp`.
- **Tools do not appear:** check `disabledTools`, the server state and the
  capabilities the server advertises.
- **Windows:** `.cmd` commands are supported; quote paths containing spaces
  inside the `.cmd` file itself.

## Current limitations

- Prompts and resources are discovered when the server advertises them, but
  they have no dedicated TUI surface in this version.
- Binary tool content is not rendered multimodally.
- On POSIX descendant enumeration depends on the `ps` utility; where it is
  unavailable only the root process is signaled.

## Writing your own MCP server

MCP servers follow the [Model Context Protocol specification](https://modelcontextprotocol.io/)
and speak JSON-RPC 2.0. The official TypeScript SDK can be used to implement
compatible STDIO and Streamable HTTP servers.
