#!/bin/bash
# Workspace pill: yellow when focused, plain when it has windows, hidden when empty.
export PATH="/opt/homebrew/bin:$PATH"
sid=$1
focused=${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}
if [ "$sid" = "$focused" ]; then
  sketchybar --set "$NAME" drawing=on background.drawing=on \
    background.color=0xfffabd2f label.color=0xff282828
elif [ "$(aerospace list-windows --workspace "$sid" --count 2>/dev/null)" -gt 0 ]; then
  sketchybar --set "$NAME" drawing=on background.drawing=on \
    background.color=0xff3c3836 label.color=0xffebdbb2
else
  sketchybar --set "$NAME" drawing=off
fi
