#!/bin/bash
# i3-style scratchpad toggle for one app (⌥⇧letter, bound in aerospace.toml).
#   not running / no window -> launch it (its rule makes it float here)
#   focused                 -> hide it on the hidden workspace "S"
#   anywhere else           -> bring it to this workspace and focus it
# Usage: scratchpad.sh <bundle-id>
export PATH="/opt/homebrew/bin:$PATH"
bundle=$1

read -r win ws < <(aerospace list-windows --monitor all --app-bundle-id "$bundle" \
  --format '%{window-id} %{workspace}' | head -n 1)

if [[ -z $win ]]; then
  open -b "$bundle"
  exit 0
fi

here=$(aerospace list-workspaces --focused)
focused=$(aerospace list-windows --focused --format '%{window-id}' 2>/dev/null)

if [[ $win == "$focused" ]]; then
  aerospace move-node-to-workspace --window-id "$win" S
else
  [[ $ws != "$here" ]] && aerospace move-node-to-workspace --window-id "$win" "$here"
  aerospace focus --window-id "$win"
fi
sketchybar --trigger aerospace_workspace_change 2>/dev/null || true
