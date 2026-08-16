# janhoon.agents

Omarchy agents bar widget with **Cursor** and **Grok** collectors alongside
the packaged Claude, Codex, and Fireworks ones.

The panel is a display: collectors write JSON to
`~/.local/state/omarchy/agents/usage/` and the widget draws whatever appears
there.

| Collector | Limits | Local stats |
|---|---|---|
| `claude` | Anthropic OAuth usage (packaged) | packaged |
| `codex` | Codex app-server RPC (packaged) | packaged |
| `cursor` | Cursor dashboard RPC (monthly included + on-demand cap) | conversation-search session counts |
| `fireworks` | prepaid balance (packaged) | packaged |
| `grok` | Grok CLI billing (one weekly included window; same source as Pi `/xai-usage`) | native Grok `updates.jsonl` plus pi/omp xAI sessions |

Grok Build / Grok Chat product rows are a breakdown of that weekly allowance,
not a second quota, so they are not shown.

## Install

```bash
omarchy plugin add https://github.com/janhoon/omarchy-agents.git --enable --yes
```

That clones into `~/.config/omarchy/plugins/janhoon.agents/`. Enable places the
widget on the right of the bar (it replaces the stock `omarchy.agents` slot
via `clonedFrom`).

Then hook PATH so any leftover `omarchy-agent-usage-update` call still finds
this wrapper. Either:

```bash
~/.config/omarchy/plugins/janhoon.agents/install.sh
```

or paste `hypr/path.lua` into `~/.config/hypr/hyprland.lua` after Omarchy
defaults, then:

```bash
hyprctl reload
omarchy restart shell
```

The widget also invokes `bin/omarchy-agent-usage-update` by plugin-relative
path, so a restart is enough even before PATH is updated.

## Update

```bash
omarchy plugin update janhoon.agents --yes
omarchy restart shell
```

## Refresh

Default interval is 15 minutes (`refreshIntervalSec: 900`).

- Open the panel and press `r` or Enter
- `omarchy-shell omarchy.agents refresh` (clone keeps the built-in IPC target)
- `~/.config/omarchy/plugins/janhoon.agents/bin/omarchy-agent-usage-update --force`
- `…/omarchy-agent-usage-update --force grok` for one agent

Change the interval:

```bash
omarchy bar set janhoon.agents refreshIntervalSec 300 --json
```

## Auth

- **Cursor** — signed-in Cursor IDE (`~/.config/Cursor/User/globalStorage/state.vscdb`)
- **Grok** — `grok login` (`~/.grok/auth.json`). Expired tokens are refreshed
  into `~/.cache/omarchy/agent-usage/grok-oauth.json`; `auth.json` is not rewritten.

## Layout

This is a normal Omarchy plugin: `manifest.json` at the repo root, collectors
in `bin/`. `omarchy plugin add` clones the whole tree.
