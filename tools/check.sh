#!/bin/bash
# tools/check.sh   do all scripts compile? Takes a few seconds; run it before the longer checks
G=~/Downloads/Godot_v4.7.2-stable_win64_console.exe
o=$(timeout 25 $G --headless --path . --quit-after 5 -- --lock 2>&1 | grep -E "SCRIPT ERROR|Parse Error|gd:[0-9]" | head -12); [ -z "$o" ] && echo "scripts ok" || { echo "$o"; exit 1; }
