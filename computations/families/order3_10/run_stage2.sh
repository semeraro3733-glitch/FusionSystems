#!/bin/sh
# usage: sh run_stage2.sh <file with lines "b1 b2 c">   Stage 2 for these groups T(b1,b2,c), one after the other
cd "$(dirname "$0")" || exit 1
mkdir -p logs data/systems
while read -r a b c; do
  L="T_${a}_${b}_${c}"
  [ -s "logs/stage2_${L}_result.log" ] && continue
  mkdir "logs/lock_$L" 2>/dev/null || continue
  timeout 7000 gap -q -b -o 4g -l ";../../../gap" -c "TR := [\"$a\",\"$b\",\"$c\"];" stage2.g < /dev/null > "logs/stage2_$L.run" 2>&1
  rmdir "logs/lock_$L"
done < "$1"
