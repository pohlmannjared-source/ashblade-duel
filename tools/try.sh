#!/bin/bash
# tools/try.sh name   a quick draft of one fighter (no baked shading), imported and photographed
G=~/Downloads/Godot_v4.7.2-stable_win64_console.exe
DRAFT=1 T=${T:-112} bash tools/bl.sh tools/fighter_$1.py > shots/$1.log 2>&1; grep -E "NaN|^tris|Error|line [0-9]+, in <mod" -A1 shots/$1.log | cut -c1-300
$G --headless --path . --import 2>&1 | grep -iE "error" | head -3; timeout 30 $G --path . --position 1400,800 --scene res://scenes/viewer.tscn -- $1 shots/v_$1 2>&1 | grep -iE "error|warn" | grep -v leak | head -5
