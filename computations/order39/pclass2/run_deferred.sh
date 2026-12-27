#!/bin/sh
# Stage 2 for the groups of the family pc2fibre whose run ran out of memory with the default limit
# (pclass2/fibre/pc2fibre_deferred.txt, written by run_pc2fibre.sh or by hand): one at a time, with
# MEM (default 10g) and TLIMIT (default 48 hours), after the Stage 2 runs of the known groups
# (known.5, known.6, which need the same memory) are finished.  Runs until the follow-up of the
# fibre products is finished and no deferred group without a result is left.  The GAP processes
# carry the marker FS39_DEFERRED, so that scripts/oom_protect.sh leaves their oom_score_adj at 0.
#   usage: sh pclass2/run_deferred.sh
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
MEM=${MEM:-10g}; TLIMIT=${TLIMIT:-172800}
DEF=pclass2/fibre/pc2fibre_deferred.txt
FAILED=pclass2/fibre/pc2fibre_deferred_failed.txt
while :; do
  # wait for the known groups
  while pgrep -f 'FS39_RunStage2\( "known"' > /dev/null || [ ! -s logs/stage2_known.5_result.log ] || [ ! -s logs/stage2_known.6_result.log ]; do sleep 300; done
  todo=""
  # (a group whose deferred run failed too is listed in $FAILED and not tried again)
  [ -f "$DEF" ] && todo=$(cut -d';' -f1 "$DEF" | sort -un | while read i; do [ -s "logs/stage2_pc2fibre.${i}_result.log" ] || grep -q "^$i;" "$FAILED" 2>/dev/null || echo "$i"; done)
  if [ -z "$todo" ]; then
    grep -q "pc2fibre follow-up finished" pclass2/fibre/done.txt 2>/dev/null && break
    sleep 1800; continue
  fi
  for i in $todo; do
    L="pc2fibre.$i"
    # (a run interrupted earlier continues from its checkpoint)
    [ -f "logs/stage2_${L}.run" ] && cp "logs/stage2_${L}.run" "logs/stage2_${L}_default.run"
    timeout "$TLIMIT" gap -q -b -o "$MEM" -l ";$DIR/../../gap" scripts/stage2.g \
        -c 'FS39_DEFERRED := true; SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2( "pc2fibre", 0, '"$i"' ); QUIT;' > "logs/stage2_${L}.run" 2>&1 < /dev/null
    rc=$?
    if [ ! -s "logs/stage2_${L}_result.log" ]; then
      echo "$L;deferred run rc=$rc;$(tail -n 1 "logs/stage2_${L}.log" 2>/dev/null | cut -c1-120)" >> logs/stage2_unfinished.txt
      # (a run killed from outside, rc 137 without the memory message of GAP, e.g. by the memory
      # cgroup, is tried again, at most three times)
      if [ $rc = 137 ] && ! grep -q "reached the pre-set memory limit" "logs/stage2_${L}.run" 2>/dev/null; then
        echo "$i" >> logs/stage2_pc2fibre_killed_deferred.txt
        [ "$(grep -c "^$i\$" logs/stage2_pc2fibre_killed_deferred.txt)" -lt 3 ] && continue
      fi
      echo "$i;deferred run with $MEM ended without a result, rc=$rc ($(date -u))" >> "$FAILED"
    fi
  done
done
echo "deferred pc2fibre runs finished $(date -u)" >> pclass2/fibre/done.txt
