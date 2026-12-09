#!/bin/bash
# Battery percentage with a Nerd Font icon; a bolt while charging.
info=$(pmset -g batt)
pct=$(grep -Eo '[0-9]+%' <<<"$info" | head -n 1 | tr -d %)
[[ -z $pct ]] && { sketchybar --set "$NAME" drawing=off; exit 0; }
if grep -q 'AC Power' <<<"$info"; then icon="󰂄"
elif (( pct > 80 )); then icon="󰁹"
elif (( pct > 60 )); then icon="󰂀"
elif (( pct > 40 )); then icon="󰁾"
elif (( pct > 20 )); then icon="󰁼"
else icon="󰁺"; fi
color=0xffebdbb2; (( pct <= 20 )) && color=0xfffb4934
sketchybar --set "$NAME" drawing=on icon="$icon" icon.color=$color label="${pct}%"
