#!/bin/bash
# tools/siege.sh "seed who s1 s2 [halves]" ...   whole CPU sieges side by side without graphics, for example "1 0,2,1,3 .5 .5"     tools/siege.sh test   the player's part
G=~/Downloads/Godot_v4.7.2-stable_win64_console.exe
[ "$1" = test ] && { timeout 80 $G --headless --path . --fixed-fps 60 -- --siege test=1 2>&1 | grep -E "PASS|FAIL|SCRIPT|gd:|dbg"; exit; }
for a in "$@"; do set -- $a; ( timeout ${T:-100} $G --headless --path . --fixed-fps 60 -- --siege seed=$1 who=$2 s1=$3 s2=$4 halves=${5:-2} 2>&1 | grep -E "^\[|SCRIPT|gd:[0-9]" | head -${N:-24} ) & done; wait
