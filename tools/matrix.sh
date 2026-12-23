#!/bin/bash
# tools/matrix.sh rounds seed skill "a b" "a b" ...   win counts for several pairings, six processes at a time (no graphics)
G=~/Downloads/Godot_v4.7.2-stable_win64_console.exe; R=$1; S=$2; K=$3; shift 3
for a in "$@"; do set -- $a; ( o=$(timeout 100 $G --headless --path . --fixed-fps 60 -- --sim rounds=$R seed=$S s1=$K s2=$K a=$1 b=$2 2>&1 | grep -E 'RESULT|SCRIPT|NAN'); echo "$1-$2 ${o:-TIMEOUT}" | sed 's/"_t": 0.0,//' ) & while [ $(jobs -r | wc -l) -ge 6 ]; do wait -n; done; done; wait
