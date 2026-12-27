#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../.." && pwd)   # the top directory of the repository
# Recompute (FusionSystems 1.2.9, order38 pipeline FS38_Stage2Ckpt) every 3^8 group which the audit
# (audit38_out.txt) marks DIFFERENT, once; results appended to reruns.txt next to the published line.
D=$REPO/computations/order39/validation/radical_lift
O=$REPO/computations/order38
mkdir -p $O/logs
while :; do
  for id in $(grep -A4 "^#A" $D/audit38_out.txt | tr -d '\n' | sed 's/#A/\n#A/g' | grep DIFFERENT | sed -n 's/^#A 3^8 #\([0-9]*\):.*/\1/p' | sort -un); do
    grep -q "^3^8 #$id:" $D/reruns.txt 2>/dev/null && continue
    rm -f $O/logs/stage2_${id}_result.log $O/logs/stage2_${id}_ckpt.txt
    timeout 14400 gap -q -b -o 4g -l ";$O/../../gap" -c 'LoadPackage("sglppow"); Read("'"$O"'/scripts/stage2_ckpt.g"); r := FS38_Stage2Ckpt( SmallGroup( 6561, '"$id"' ), "SmallGroup(6561,'"$id"')", "'"$O"'/logs/stage2_'"$id"'_separate.log", "'"$O"'/logs/stage2_'"$id"'_ckpt.txt" ); res := OutputTextFile( "'"$O"'/logs/stage2_'"$id"'_result.log", false ); SetPrintFormattingStatus( res, false ); AppendTo( res, '"$id"', ";", Length( r.descriptions ), ";", r.time, ";", JoinStringsWithSeparator( r.descriptions, " | " ), function() if r.incomplete then return ";INCOMPLETE"; else return ""; fi; end(), "\n" ); CloseStream( res ); QUIT;' > $O/logs/stage2_${id}_separate.run 2>&1 < /dev/null
    cp $O/logs/stage2_${id}_separate.log $D/rerun_38_${id}.log 2>/dev/null
    echo "3^8 #$id: DIFFERENT in the audit; Stage 2 recomputed with FusionSystems 1.2.9 (FS38_Stage2Ckpt): $(cat $O/logs/stage2_${id}_result.log 2>/dev/null | cut -c1-300) -- published: $(grep "^$id;" $O/data/snapshot/stage2.txt | cut -c1-300) $(date -u)" >> $D/reruns.txt
  done
  grep -q "#A done" $D/audit38_out.txt && break
  pgrep -f audit38.g > /dev/null || break
  sleep 300
done
echo "rerun_different38 finished $(date -u)" >> $D/reruns.txt
