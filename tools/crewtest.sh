#!/bin/bash
# tools/crewtest.sh "port per lag jitter loss guests [together=1] [drop1=20] [dropH=20] [late=20] [cases=1]" ...   online sieges between copies of the game on this PC, shortened (one-way ms, ms, %)
# drop1: the first guest leaves after so many seconds, dropH: the host does, late: someone tries to join after so many
G=~/Downloads/Godot_v4.7.2-stable_win64_console.exe; F='^(HOST|LINK|ME|HALF|RESULT|STAGES|AFTER|LEAVING|TIME|FAIL|PASS)|SCRIPT ERROR|res:|^ERROR|CrashHandler|^CASE|^DONE'
run() { local tag=$1 wait=$2; shift 2; sleep $wait; timeout ${T:-108} $G --headless --path . --max-fps 60 -- --crew "$@" 2>&1 | grep -aE "$F" | grep -v "leaked at exit\|BUG: Unref\|PagedAlloc" | sed "s/^/[$tag] /" | head -30; }
for a in "$@"; do set -- $a; p=$1; o="port=$p per=$2 lag=$3 jitter=$4 loss=$5"; n=$6; x="$7 $8 $9"; d1=$(echo $x | grep -o 'drop1=[0-9]*' | cut -d= -f2); dh=$(echo $x | grep -o 'dropH=[0-9]*' | cut -d= -f2); lt=$(echo $x | grep -o 'late=[0-9]*' | cut -d= -f2); tg=$(echo $x | grep -oE '(together|cases)=1')
 run "$p host" 0 role=host guests=$n pick=0 seed=$p $o ${dh:+drop=$dh} $tg &
 for i in $(seq 1 $n); do run "$p g$i" $((i+1)) role=guest pick=$((i*2)) seed=$p$i $o $tg $([ $i = 1 ] && [ -n "$d1" ] && echo drop=$d1) & done
 [ -n "$lt" ] && run "$p late" $lt role=guest pick=8 $o &
done; wait
