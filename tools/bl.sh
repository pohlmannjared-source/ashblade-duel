#!/bin/bash
# tools/bl.sh script.py [args]   run a script in Blender without a window, showing only what matters
timeout ${T:-110} "/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup -P "$1" -- "${@:2}" 2>&1 | grep -vE '^(Fra:|Saved|Time|Blender |$)|render +\| Saved|^Info|Read blend' 
