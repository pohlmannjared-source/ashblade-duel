#!/bin/bash
G=~/Downloads/Godot_v4.7.2-stable_win64_console.exe
timeout 100 $G --headless --path . --import 2>&1 | grep -E 'SCRIPT|Parse'
for w in "$@"; do timeout 50 $G --path . --position 1400,800 --scene res://scenes/viewer.tscn -- $w shots/$w 2>&1 | grep -E 'SCRIPT|ERROR: [^0-9BP]|WARN|at:.*res'; done
