#!/bin/bash
# tools/sheet.sh who:moves:out ...   (renders contact sheets in parallel, 2 at a time)
G=~/Downloads/Godot_v4.7.2-stable_win64_console.exe
for a in "$@"; do IFS=: read w m o <<< "$a"; ( timeout 60 $G --path . --position 1500,900 --scene res://scenes/sheet.tscn -- $w $m shots/$o 2>&1 | grep -E 'SCRIPT|ERROR: [^0-9BP]|gd:' | head -12 ) & [ $(jobs -r | wc -l) -ge 2 ] && wait -n; done; wait
