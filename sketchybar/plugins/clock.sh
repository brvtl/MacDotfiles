#!/bin/bash
# Matches polybar's date module: "Mon 08 Dec  23:04"
sketchybar --set "$NAME" label="$(date '+%a %d %b  %H:%M')"
