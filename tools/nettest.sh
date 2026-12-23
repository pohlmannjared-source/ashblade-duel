#!/bin/bash
# tools/nettest.sh "port lag jitter loss rounds [hp=.3] [quit_at=2]" ...   two copies of the game duel each other over this PC's Hamachi address (one-way ms, ms, %)
G=~/Downloads/Godot_v4.7.2-stable_win64_console.exe; F='^(CASE|HOST|LINK|KO|LOBBY|DONE|DROPPED|LEAVING)|SCRIPT ERROR|Parse Error|res:|^ERROR|CrashHandler'
for a in "$@"; do set -- $a; x="$6 $7 $8 $9"; for r in host guest; do ( [ $r = guest ] && sleep 1.5; timeout ${T:-100} $G --headless --path . --max-fps 60 -- --net role=$r port=$1 lag=$2 jitter=$3 loss=$4 rounds=$5 $x seed=$1$([ $r = host ] && echo 1) 2>&1 | grep -aE "$F" | sed "s/^/[$1 ${2}ms $r] /" | grep -v "leaked at exit" | head -30 ) & done; done; wait
