#!/bin/bash
# tools/maps.sh 1 2 3   pictures of those maps -> shots/m_<id>.png     tools/maps.sh card 0 1 2 3   renew the select screen pictures
G=~/Downloads/Godot_v4.7.2-stable_win64_console.exe; ids=(arena bamboo summit crucible); c=""; [ "$1" = card ] && { c="card=1"; shift; }
$G --headless --path . --import > /dev/null 2>&1
one() { timeout 45 $G --path . --resolution 1280x720 -- --maps map=$1 $c 2>&1 | grep -E "SCRIPT|SHADER|ERROR|gd:|card" | head -8; [ -z "$c" ] && bash tools/mont.sh shots/m_${ids[$1]}.png 2 800 shots/t_*_${ids[$1]}_*.png; }
for i in "$@"; do one $i & sleep 1; done; wait
