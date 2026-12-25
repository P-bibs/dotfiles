#!/bin/bash
# One-time GNOME setup: custom keyboard shortcuts.
# Settings are stored in dconf, so this only needs to run once per machine.
set -e

BASE=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings
SCHEMA=org.gnome.settings-daemon.plugins.media-keys.custom-keybinding
SANDBOX="$HOME/Development/sandbox"

add_shortcut() {
  local id=$1 name=$2 binding=$3 command=$4
  local path="$BASE/$id/"
  gsettings set "$SCHEMA:$path" name "$name"
  gsettings set "$SCHEMA:$path" command "$command"
  gsettings set "$SCHEMA:$path" binding "$binding"

  # Add this shortcut to the list GNOME reads, keeping any existing ones
  local list
  list=$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings)
  if [[ $list != *"'$path'"* ]]; then
    if [[ $list == "@as []" || $list == "[]" ]]; then
      list="['$path']"
    else
      list="${list%]}, '$path']"
    fi
    gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "$list"
  fi
}

# Super+C: new Claude Code session in the sandbox (terminal closes when Claude exits)
add_shortcut claude-sandbox 'Claude Code (sandbox)' '<Super>c' \
  "gnome-terminal --working-directory=$SANDBOX -- zsh -ic claude"

# Super+Shift+C: same, but start straight into a voice call
add_shortcut claude-sandbox-voice 'Claude Code voice call (sandbox)' '<Super><Shift>c' \
  "gnome-terminal --working-directory=$SANDBOX -- zsh -ic \"claude '/voice call'\""

echo "GNOME shortcuts installed."
