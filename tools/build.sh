#!/bin/bash
# Rebuild models in parallel:  tools/build.sh crane rakshasa weapons
BD="/c/Program Files/Blender Foundation/Blender 5.2"
for a in "$@"; do f=tools/fighter_$a.py; [ -f $f ] || f=tools/$a.py
 ( timeout 110 "$BD/blender.exe" -b --factory-startup --python $f > shots/$a.log 2>&1; grep -hE 'Error|EXPORTED|line [0-9]' shots/$a.log | sed 's/C:.*ashblade//' ) & done; wait
