#!/bin/bash
# tools/table.sh rounds seed skill   every fighter against every other: rounds won in total and per pairing
bash tools/matrix.sh $1 $2 $3 "0 1" "0 2" "0 3" "0 4" "0 5" "1 2" "1 3" "1 4" "1 5" "2 3" "2 4" "2 5" "3 4" "3 5" "4 5" > shots/table_$2.txt; cat shots/table_$2.txt
grep -oE '"[A-Z ]+": [0-9]+' shots/table_$2.txt | awk -F'": ' '{gsub(/"/,"",$1); n[$1]+=$2} END {for (k in n) print "TOTAL", k, n[k]}' | sort -k4 -n
