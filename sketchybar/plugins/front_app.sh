#!/bin/bash
# Name of the focused app ($INFO is set by the front_app_switched event).
if [ "$SENDER" = "front_app_switched" ]; then
  sketchybar --set "$NAME" label="$INFO"
fi
