#!/bin/bash
# tools/shots.sh seed every count [extra]  -> shots/f_*.png + montage shots/m.png
G=~/Downloads/Godot_v4.7.2-stable_win64_console.exe; rm -f shots/f_*.png
timeout 100 $G --path . --position 1300,700 --resolution 1280x720 --fixed-fps 60 -- --shots out=f seed=$1 every=$2 count=$3 $4 2>&1 | grep -E 'SCRIPT|ERROR: [^0-9BP]|gd:' | head
bash tools/mont.sh shots/m.png 3 800 shots/f_*.png
