#!/bin/bash
# ⌥/ : the cheatsheet (tmux + ~/.config/cheatsheet/sheet.txt) in a floating,
# centred Ghostty window, like Super+/ (rofi) on Arch. Esc closes it.
export PATH="/opt/homebrew/bin:$PATH"
cmd="/usr/bin/env PATH=/opt/homebrew/bin:/usr/bin:/bin $HOME/.config/tmux/scripts/cheatsheet.sh"

before=$(aerospace list-windows --monitor all --format '%{window-id}' | sort)
osascript -e "tell application \"Ghostty\" to new window with configuration {command:\"$cmd\"}" >/dev/null
for _ in 1 2 3 4 5 6 7 8 9 10; do
  sleep 0.1
  new=$(comm -13 <(echo "$before") <(aerospace list-windows --monitor all --format '%{window-id}' | sort) | head -n 1)
  if [[ -n $new ]]; then
    aerospace layout --window-id "$new" floating
    osascript -l JavaScript "$HOME/.config/aerospace/center.js" com.mitchellh.ghostty >/dev/null 2>&1
    exit 0
  fi
done
