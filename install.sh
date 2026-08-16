#!/bin/bash
# Install or refresh janhoon.agents on this machine.
# Fresh machine: omarchy plugin add https://github.com/janhoon/omarchy-agents.git --enable
# This script is for a checkout you already have, or for adding the Hyprland PATH hook.

set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ID="janhoon.agents"
PLUGINS_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/plugins"
TARGET="$PLUGINS_DIR/$PLUGIN_ID"
HYPR="$HOME/.config/hypr/hyprland.lua"
MARKER="janhoon.agents/bin"

fail() { echo "install.sh: $*" >&2; exit 1; }

omarchy plugin validate "$ROOT" || fail "plugin validation failed"

mkdir -p "$PLUGINS_DIR"

if [[ -e $TARGET || -L $TARGET ]]; then
  if [[ $ROOT -ef $TARGET ]]; then
    echo "Already installed at $TARGET"
  else
    echo "Refreshing $TARGET from $ROOT"
    rsync -a --delete --exclude .git "$ROOT"/ "$TARGET"/
  fi
else
  mkdir -p "$TARGET"
  rsync -a --exclude .git "$ROOT"/ "$TARGET"/
  echo "Installed $PLUGIN_ID to $TARGET"
fi

chmod 755 "$TARGET"/bin/omarchy-agent-usage-*

if command -v omarchy-shell >/dev/null 2>&1; then
  omarchy-shell shell rescanPlugins >/dev/null || true
fi

if [[ -f $HYPR ]] && ! grep -Fq "$MARKER" "$HYPR"; then
  cat >>"$HYPR" <<'LUA'

-- Prefer janhoon.agents usage wrapper (Cursor/Grok) over the packaged updater.
dofile((os.getenv("HOME") or "") .. "/.config/omarchy/plugins/janhoon.agents/hypr/path.lua")
LUA
  echo "Appended PATH hook to $HYPR"
  if command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null || true
  fi
else
  echo "Hyprland PATH hook already present or $HYPR missing"
fi

echo
echo "Done. Enable if needed: omarchy plugin enable $PLUGIN_ID --section right"
echo "Then: omarchy restart shell"
echo "Force a scan: omarchy-shell omarchy.agents refresh"
