#!/bin/bash
# tools/sim.sh "seed s1 s2 rounds [a b]" ...   CPU-vs-CPU balance runs in parallel (no graphics)
G=~/Downloads/Godot_v4.7.2-stable_win64_console.exe
for a in "$@"; do set -- $a; ( timeout 100 $G --headless --path . --fixed-fps 60 -- --sim rounds=$4 seed=$1 s1=$2 s2=$3 a=${5:-0} b=${6:-1} 2>&1 | grep -E 'RESULT|^[A-Z]+ [A-Z]+ [{]|SCRIPT|NAN|gd:|WARNING' | sed "s/^/[seed $1 $2v$3] /;s/&//g" | head -12 ) & done; wait
