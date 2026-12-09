#!/bin/bash
# The menu bar is hidden, so the bar carries the time: "Tue 08 Dec  23:04"
sketchybar --set "$NAME" label="$(date '+%a %d %b  %H:%M')"
