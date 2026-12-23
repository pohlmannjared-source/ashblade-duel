#!/bin/bash
# tools/stack.sh out a b ...   shots/a.png over shots/b.png ... -> shots/out.png
O=$1; shift; for n in "$@"; do cp shots/$n.png "$TEMP/s_$n.png"; done; bash tools/bl.sh tools/stack.py "$@" | grep Error; cp "$TEMP/st.png" shots/$O.png
