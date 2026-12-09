#!/bin/bash
# i3-style scratchpad toggle for one app (⌥⇧letter, bound in aerospace.toml).
#   not running / no window -> launch it, floating and centred here
#   focused                 -> hide it on the hidden workspace "S"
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
focused=$(aerospace list-windows --focused --format '%{window-id}' 2>/dev/null)

if [[ $win == "$focused" ]]; then
  aerospace move-node-to-workspace --window-id "$win" S
else
  [[ $ws != "$here" ]] && aerospace move-node-to-workspace --window-id "$win" "$here"
  # Float it in case it was opened before its float rule existed
  aerospace layout --window-id "$win" floating 2>/dev/null
  aerospace focus --window-id "$win"
  center
fi
sketchybar --trigger aerospace_workspace_change 2>/dev/null || true
