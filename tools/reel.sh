#!/bin/bash
# tools/reel.sh "who=crane seq=light,light out=name ..." ...   filmstrips of real in-game motion, saved to shots/ (two at a time)
G=~/Downloads/Godot_v4.7.2-stable_win64_console.exe
for a in "$@"; do ( timeout 90 $G --path . --fixed-fps 60 --resolution 640x440 -- --reel $a 2>&1 | grep -E 'SCRIPT|Parse|gd:' | head -12 ) & [ $(jobs -r | wc -l) -ge 2 ] && wait -n; done; wait
