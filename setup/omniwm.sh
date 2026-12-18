#!/usr/bin/env bash

# Bridges OmniWM workspace events into sketchybar.
#
# Without it the spaces pills still update, but only via the 5s "routine"
# backstop in sketchybar/items/spaces.lua, so switching workspaces lags.
# The agent runs `omniwmctl watch ... --exec sketchybar --trigger`, which needs
# OmniWM's IPC socket (general.ipcEnabled = true in omniwm/settings.luau).

AGENT="com.kev.omniwm-sketchybar"
AGENT_SRC="$DOTFILES/omniwm/launchagents/$AGENT.plist"
AGENT_DEST="$HOME/Library/LaunchAgents/$AGENT.plist"

if [ ! -x /opt/homebrew/bin/omniwmctl ]; then
  echo "[skip] omniwmctl not installed, leaving $AGENT alone"
  return 0 2>/dev/null || exit 0
fi

mkdir -p "$HOME/Library/LaunchAgents"
cp "$AGENT_SRC" "$AGENT_DEST"

# Reload so an edited plist takes effect; bootout fails harmlessly if unloaded.
launchctl bootout "gui/$(id -u)/$AGENT" 2>/dev/null
launchctl bootstrap "gui/$(id -u)" "$AGENT_DEST" && echo "[load] $AGENT"
