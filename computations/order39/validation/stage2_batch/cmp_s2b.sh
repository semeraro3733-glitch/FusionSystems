#!/bin/sh
# compare the Stage 2 results and logs of the batch run (VAL/logs) with those of single processes (order39/logs)
VAL=$1; O=$2; fam=$3; list=$4
ok=0; bad=0
for i in $(tr ',' ' ' < "$list"); do
  L=$fam.$i
  a=$(head -n1 "$O/logs/stage2_${L}_result.log" | cut -d';' -f1,2,4-)
  b=$(head -n1 "$VAL/logs/stage2_${L}_result.log" 2>/dev/null | cut -d';' -f1,2,4-)
  # the logs without times
  la=$(sed -E 's/[0-9]+ ms/N ms/g; s/[0-9]+(\.[0-9]+)? s\b/N s/g' "$O/logs/stage2_${L}.log" | md5sum | cut -c1-12)
  lb=$(sed -E 's/[0-9]+ ms/N ms/g; s/[0-9]+(\.[0-9]+)? s\b/N s/g' "$VAL/logs/stage2_${L}.log" 2>/dev/null | md5sum | cut -c1-12)
  if [ "$a" = "$b" ]; then r=same; ok=$((ok + 1)); else r=DIFFERENT; bad=$((bad + 1)); fi
  if [ "$la" = "$lb" ]; then lg="log same"; else lg="log differs"; fi
  echo "$L: $r ($lg) | $(echo "$a" | cut -c1-80)"
done
echo "$fam: $ok same, $bad different"
