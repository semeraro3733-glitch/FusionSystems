#!/bin/sh
# Compares the outputs of run_batch.sh (in the scratch directory <W>) with the reference results of the real
# order39 directory: the Stage 1b lines of data/stage1b/q425*.txt without their last field (the time), and the
# Stage 2 results logs/stage2_q425.<i>_result.log (field 2, the number of systems) and logs logs/stage2_q425.<i>.log
# without the times.  usage: sh validation/autcache/batch/cmp_batch.sh <W>
R=$(cd "$(dirname "$0")/../../.." && pwd)
W=$1
[ -n "$W" ] && [ -s "$W/part.txt" ] || { echo "usage: $0 <scratch directory of run_batch.sh>"; exit 1; }
cd "$R" || exit 1
strip() { sed -E 's/[0-9]+ ms|time [0-9]+|[0-9]+(\.[0-9]+)? s\b//g' "$1"; }
bad=0
for i in 312101 312179 312180 312233 312234 312102; do
  a=$(grep -h "^$i;" data/stage1b/q425*.txt | awk -F';' -v OFS=';' '{ NF = NF - 1; print }')
  b=$(grep "^$i;" "$W/part.txt" | awk -F';' -v OFS=';' '{ NF = NF - 1; print }')
  if [ -n "$a" ] && [ "$a" = "$b" ]; then s1="Stage 1b line the same"; else s1="Stage 1b line DIFFERENT"; bad=1; fi
  s2="no Stage 2 (rejected in Stage 1b)"
  if [ -s "$W/order39/logs/stage2_q425.${i}_result.log" ]; then
    x=$(cut -d';' -f2,3 "logs/stage2_q425.${i}_result.log"); y=$(cut -d';' -f2,3 "$W/order39/logs/stage2_q425.${i}_result.log")
    strip "$W/order39/logs/stage2_q425.$i.log" > "$W/stripped.b"
    if [ "${x%%;*}" = "${y%%;*}" ] && strip "logs/stage2_q425.$i.log" | cmp -s - "$W/stripped.b"; then
      s2="Stage 2: ${y%%;*} systems as before, log the same up to times, ${y#*;} ms (before ${x#*;} ms)"
    else
      s2="Stage 2 DIFFERENT: before $x, now $y"; bad=1
    fi
  elif [ -s "logs/stage2_q425.${i}_result.log" ]; then
    s2="Stage 2 MISSING"; bad=1
  fi
  echo "q425.$i: $s1; $s2"
done
[ "$bad" = 0 ] && echo "# all the same" || echo "# DIFFERENCES"
