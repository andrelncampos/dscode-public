# dscode Task Completion Notification

When the AI assistant finishes a turn, dscode can run a notification script to send
the result to your chosen channel (Slack, system notifications, a webhook, etc.).

## How it works

Set the `notify` field in `.dscode/settings.json` to the full path of an executable
script or program. When a turn ends in a notifyable status, dscode starts that
program detached and passes context as environment variables. Notification failures
are ignored and never interrupt the session.

The script runs when the turn ends as `completed`, `failed`, `partial`,
`ask_permission`, `waiting_for_user` or `permission_denied`. An `interrupted` turn
(the user cancelled it) does not trigger a notification.

## Injected environment variables

| Variable | Description |
| --- | --- |
| `DURATION` | Turn duration in seconds (integer) |
| `STATUS` | Turn status: `completed`, `failed`, `partial`, `ask_permission`, `waiting_for_user` or `permission_denied` |
| `FAIL_REASON` | Failure reason, set only on failure; provider message text is stripped |
| `BODY` | Text content of the last assistant reply |
| `TITLE` | Session title (matches the resume list title) |

## Configuration

Edit `.dscode/settings.json` at the project root and add the `notify` field:

```json
{
  "notify": "/path/to/your-notify-script.sh"
}
```

You can also declare custom environment variables for the script in `env`, such as
a Slack webhook URL:

```json
{
  "env": {
    "SLACK_WEBHOOK_URL": "https://hooks.slack.com/services/*****/****/**********"
  },
  "notify": "/path/to/notify-slack.sh"
}
```

The `env` variables are injected into the script's execution environment. Settings
are project-local: there is no user-level settings layer for `notify` or `env`.

## Slack notification

### 1. Get a Slack webhook URL

1. Create a [Slack app](https://api.slack.com/apps).
2. In the app page, go to **Incoming Webhooks** → **Add New Webhook to Workspace**
   and generate a webhook URL.

### 2. Create the notification script

Create `/path/to/notify-slack.sh`:

```bash
#!/usr/bin/env bash
SLACK_WEBHOOK_URL="${SLACK_WEBHOOK_URL:-}"
CURRENT_DIR=$(pwd)
BRANCH=$(git branch --show-current 2>/dev/null)
curl -X POST "$SLACK_WEBHOOK_URL" \
  -H "Content-type: application/json" \
  --data "$(node -e '
process.stdout.write(JSON.stringify({
  text: `dscode turn ${process.env.STATUS} · cwd: ${process.env.CURRENT_DIR} · branch: ${process.env.BRANCH} · duration: ${process.env.DURATION}s`
}))' CURRENT_DIR="$CURRENT_DIR" BRANCH="$BRANCH")"
```

Make the script executable:

```bash
chmod +x /path/to/notify-slack.sh
```

### 3. Configure settings

```json
{
  "env": {
    "SLACK_WEBHOOK_URL": "https://hooks.slack.com/services/*****/****/**********"
  },
  "notify": "/path/to/notify-slack.sh"
}
```

## Feishu / WeCom webhook notification

Use `node` to build JSON (it escapes special characters) and `curl` to send it. Pass
`WEBHOOK_URL` via `env`:

```bash
#!/bin/bash
WEBHOOK_URL="${WEBHOOK_URL:-}"

PAYLOAD=$(node -e "
process.stdout.write(JSON.stringify({
  msg_type: 'interactive',
  card: {
    header: { title: { tag: 'plain_text', content: 'dscode: ' + (process.env.TITLE || '') + ' ' + process.env.STATUS + ' [' + process.env.DURATION + 's]' } },
    elements: [{ tag: 'markdown', content: (process.env.BODY || '').slice(0, 2000) || '(no output)' }]
  }
}))
")

curl -s -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD"
```

```json
{
  "env": {
    "WEBHOOK_URL": "https://open.feishu.cn/open-apis/bot/v2/hook/xxxxxxxxxx"
  },
  "notify": "/path/to/notify-feishu.sh"
}
```

This pattern also works for other webhook services — just adjust the JSON payload.

## Terminal notification (iTerm2 / Windows Terminal)

On iTerm2 or Windows Terminal you can use the OSC 9 escape sequence for a native
notification with no dependencies:

```bash
#!/bin/bash
printf '\033]9;dscode: turn %s (%ss)\007' "${STATUS:-completed}" "${DURATION}"
```

```json
{
  "notify": "/path/to/notify.sh"
}
```

## macOS system notification

```bash
#!/bin/bash
osascript -e "display notification \"Turn ${STATUS:-completed}, took ${DURATION}s\" with title \"dscode\""
```

```json
{
  "notify": "/path/to/notify.sh"
}
```

## Linux system notification

Requires `libnotify-bin`:

```bash
sudo apt install libnotify-bin   # Debian/Ubuntu
```

```bash
#!/bin/bash
notify-send "dscode" "Turn ${STATUS:-completed}, took ${DURATION}s"
```

```json
{
  "notify": "/path/to/notify.sh"
}
```

## Custom notification scripts

You can write the notification program in any language (Python, Node.js, Ruby,
etc.) using the injected environment variables and any additional variables passed
via `env`. Point `notify` to a full path that the operating system can start directly.
