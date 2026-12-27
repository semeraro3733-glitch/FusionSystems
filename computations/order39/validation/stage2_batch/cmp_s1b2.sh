#!/bin/sh
# compare the Stage 1b lines (all fields but the time) and the Stage 2 results of the combined runner (V2) with the
# separate runs (reference 1b file, order39/logs)
V2=$1; O=$2; fam=$3; ref=$4; new=$5
s1=0; d1=0; s2=0; d2=0; m2=0
for i in $(tr ',' ' ' < "$V2/list_$fam.txt"); do
  a=$(grep "^$i;" "$ref" | head -n1 | awk -F';' 'BEGIN{OFS=";"} {NF=NF-1; print}')
  b=$(grep "^$i;" "$new" | head -n1 | awk -F';' 'BEGIN{OFS=";"} {NF=NF-1; print}')
  if [ -n "$a" ] && [ "$a" = "$b" ]; then s1=$((s1 + 1)); else d1=$((d1 + 1)); echo "1b DIFFERENT $fam.$i"; echo "  ref: $a" | cut -c1-200; echo "  new: $b" | cut -c1-200; fi
  L=$fam.$i
  if [ -s "$V2/logs/stage2_${L}_result.log" ]; then
    if [ -s "$O/logs/stage2_${L}_result.log" ]; then
      x=$(head -n1 "$O/logs/stage2_${L}_result.log" | cut -d';' -f1,2,4-)
      y=$(head -n1 "$V2/logs/stage2_${L}_result.log" | cut -d';' -f1,2,4-)
      if [ "$x" = "$y" ]; then s2=$((s2 + 1)); else d2=$((d2 + 1)); echo "2 DIFFERENT $L: $x / $y" | cut -c1-250; fi
    else m2=$((m2 + 1)); fi
  fi
done
echo "$fam: Stage 1b lines $s1 same, $d1 different; Stage 2 results $s2 same, $d2 different, $m2 without a reference result"
