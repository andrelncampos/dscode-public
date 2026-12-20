# MCP servers in DsCode

DsCode connects to MCP (Model Context Protocol) servers and exposes their tools to
the assistant under the name `mcp__<server>__<tool>`, for example
`mcp__github__search_code`.

## Where to configure

MCP servers are configured per project in `.dscode/mcp.json` at the project root.
There is no global MCP layer. The legacy `mcpServers` field in
`.dscode/settings.json` is accepted only so old files keep loading and is ignored —
it never starts a server. A server registered by a local skill also exists, and a
server added for the current session lives in memory only.

File shape:

```json
{
  "servers": {
    "github": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-github"],
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "<your-token>"
      }
    },
    "docs": {
      "type": "http",
      "url": "https://example.invalid/mcp",
      "headers": { "Authorization": "Bearer <token>" }
    }
  }
}
```

## Server fields

`type` selects the transport: `stdio` or `http`. A legacy entry without `type` is
read as `stdio` only when it has a non-empty `command` and no `url`; every other
shape is rejected with a warning naming the file, server, transport and field, and
the other valid entries keep loading.

| Field | Transport | Required | Description |
| --- | --- | --- | --- |
| `type` | both | yes (inferred for legacy stdio) | `stdio` or `http` |
| `command` | stdio only | yes | Executable to start (for example `npx`, `node`, `python`). When it is `npx`, `-y` is prepended if missing. |
| `args` | stdio only | no | Arguments for the command |
| `env` | stdio only | no | Environment variables for the server process |
| `url` | http only | yes | HTTP(S) endpoint of the server |
| `headers` | http only | no | HTTP headers sent to the server |
| `disabled` | both | no | `true` hides the server without deleting the entry |
| `disabledTools` | both | no | Tool names hidden from the assistant |

Fields of the other transport are rejected (for example, `url` in a `stdio` entry).
When two sources use the same server name, precedence is: session server,
`.dscode/mcp.json`, local skill, built-in skill.

## Secrets and trust

Keep secret values out of plain text. After the server entry exists, store a secret
with:

```text
/mcp-set-secret <serverId> env.GITHUB_PERSONAL_ACCESS_TOKEN
/mcp-set-secret <serverId> headers.Authorization
```

The command asks for the value and stores it encrypted in `.dscode/mcp.json`. Only
secret-classified names are accepted: `env` names ending in `_TOKEN`, `_API_KEY`,
`_SECRET` or `_PASSWORD`, and the headers `Authorization`, `Proxy-Authorization`
and `X-API-Key`.

A project MCP server needs project trust before it starts. The prompt offers
**Permitir uma vez**, **Confiar no projeto** and **Negar**. Choosing **Confiar no
projeto** records `trust.mcpServers.<name>.approved = true` in
`.dscode/settings.json`; the other choices live only in memory.

## Using MCP

Type `/mcp` to see the status of the configured servers and the tools each one
exposes. To invoke a tool, describe the task in the conversation; the assistant
calls the named tool, for example `mcp__github__search_code`.

## Troubleshooting

- **Server fails to start:** check that `command` is installed (`npx` requires
  Node.js), that `env` values are set, and that the terminal has network access.
- **Server does not appear:** check the `.dscode/mcp.json` syntax, confirm the
  server appears with `/mcp`, and confirm project trust was granted.
- **Tools do not appear:** check `disabledTools` and the server status in `/mcp`.
- **Windows:** `.cmd` batch commands are supported; make sure the filename ends
  with `.cmd`.

## Writing your own MCP server

MCP servers follow the [Model Context Protocol](https://modelcontextprotocol.io/)
specification and communicate using JSON-RPC 2.0. A server implements `initialize`
(handshake), `tools/list` (available tools) and `tools/call` (execution). See the
official documentation for details.
