#!/bin/bash
# tools/model.sh crane swallow ...   builds, imports and photographs fighters
G=~/Downloads/Godot_v4.7.2-stable_win64_console.exe
for a in "$@"; do ( T=${T:-170} bash tools/bl.sh tools/fighter_$a.py > shots/$a.log 2>&1; grep -E "Error|error|EXPORTED tris|line [0-9]+, in <mod" -A1 shots/$a.log | sed 's/C:.*ashblade//' | cut -c1-600 ) & done; wait
$G --headless --path . --import 2>&1 | grep -iE "error" | head
for a in "$@"; do $G --path . --position 1400,800 --scene res://scenes/viewer.tscn -- $a shots/v_$a 2>&1 | grep -iE "error|warn" | grep -v leak | head -5; done
