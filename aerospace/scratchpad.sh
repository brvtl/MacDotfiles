#!/bin/bash
# i3-style scratchpad toggle for one app (⌥⇧letter, bound in aerospace.toml).
#   not running / no window -> launch it, floating and centred here
#   on this workspace       -> hide it on the hidden workspace "S", like i3,
#                              even if another window has focus
#   anywhere else           -> bring it here, focused and centred (center.js)
# Usage: scratchpad.sh <bundle-id>
export PATH="/opt/homebrew/bin:$PATH"
bundle=$1

read -r win ws < <(aerospace list-windows --monitor all --app-bundle-id "$bundle" \
  --format '%{window-id} %{workspace}' | head -n 1)

center() { osascript -l JavaScript "$HOME/.config/aerospace/center.js" "$bundle" >/dev/null 2>&1; }

if [[ -z $win ]]; then
  open -b "$bundle"
  # Wait up to 15s for the window (Spotify is slow), then centre it.
  for _ in $(seq 1 150); do
    sleep 0.1
    if aerospace list-windows --monitor all --app-bundle-id "$bundle" --format '%{window-id}' | grep -q .; then
      sleep 0.3
      center
      break
    fi
  done
  exit 0
fi

here=$(aerospace list-workspaces --focused)

if [[ $ws == "$here" && $here != S ]]; then
  aerospace move-node-to-workspace --window-id "$win" S
  # Some apps (Claude Duet) re-activate as they lose focus, which drags
  # AeroSpace onto S; stay on the workspace we were on.
  for _ in $(seq 1 15); do
    sleep 0.1
    [[ $(aerospace list-workspaces --focused) == S ]] && aerospace workspace "$here"
  done
else
  [[ $ws != "$here" ]] && aerospace move-node-to-workspace --window-id "$win" "$here"
  # Float it in case it was opened before its float rule existed
  aerospace layout --window-id "$win" floating 2>/dev/null
  aerospace focus --window-id "$win"
  center
fi
sketchybar --trigger aerospace_workspace_change 2>/dev/null || true
