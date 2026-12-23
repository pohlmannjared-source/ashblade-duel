#!/bin/bash
# tools/table.sh rounds seed skill [part]   every fighter against every other: rounds won in total and per pairing
# 36 pairings are a lot for one go: part 1, 2 or 3 plays twelve of them. Without a part it adds up what is in shots/table_SEED_*.txt
P=("0 1" "0 2" "0 3" "0 4" "0 5" "0 6" "0 7" "0 8" "1 2" "1 3" "1 4" "1 5" "1 6" "1 7" "1 8" "2 3" "2 4" "2 5" "2 6" "2 7" "2 8" "3 4" "3 5" "3 6" "3 7" "3 8" "4 5" "4 6" "4 7" "4 8" "5 6" "5 7" "5 8" "6 7" "6 8" "7 8")
if [ -n "$4" ]; then bash tools/matrix.sh $1 $2 $3 "${P[@]:$((($4-1)*12)):12}" > shots/table_$2_$4.txt; cat shots/table_$2_$4.txt
else cat shots/table_$2_?.txt | grep -oE '"[A-Z ]+": [0-9]+' | awk -F'": ' '{gsub(/"/,"",$1); n[$1]+=$2} END {for (k in n) print "TOTAL", k, n[k]}' | sort -k4 -n; fi
