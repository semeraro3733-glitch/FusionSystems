#!/bin/sh
# queue2.sh (14 December 2026, 21:17 UTC): validation/p3_stage2/queue.sh with the GAP file of the run as a variable:
# RUNG=validation/p3_stage2/run_wq.g (the default, as queue.sh) or RUNG=validation/p3_stage2/run_wq_nou.g (the same
# without the U-test of the setup, for the groups whose U-test attempt reached the memory limit).  Everything else as
# in queue.sh: a group with a result log is skipped; a lock directory work/p3/s2lock_<index> keeps two workers apart
# (a lock made by hand keeps every worker off that group); the group gets a line in logs/stage2_unfinished.txt when it
# is taken over, and a line in logs/stage2_resumed.txt when its result is written; a group stopped by the time limit
# keeps its checkpoint, so a second pass over the list continues it.
#   run (in order39): RUNG=validation/p3_stage2/run_wq_nou.g MEM=6g TL=10800 sh validation/p3_stage2/queue2.sh <list> <worker>
DIR=$(cd "$(dirname "$0")/../.." && pwd); cd "$DIR" || exit 1
LIST=$1; W=${2:-1}; MEM=${MEM:-6g}; TL=${TL:-10800}; RUNG=${RUNG:-validation/p3_stage2/run_wq.g}
[ -f "$RUNG" ] || { echo "# no file $RUNG"; exit 1; }
mkdir -p work/p3
while read -r i; do
  [ -z "$i" ] && continue
  L=p3.$i
  [ -s "logs/stage2_${L}_result.log" ] && continue
  mkdir "work/p3/s2lock_$i" 2> /dev/null || continue
  code=$(grep -h "^$i;" data/stage1a/p3/u*_codes.txt | head -n 1 | cut -d';' -f5)
  if [ -z "$code" ]; then echo "# $L: no code found"; rmdir "work/p3/s2lock_$i"; continue; fi
  n0=$(grep -c "^E " "logs/stage2_${L}_ckpt.txt" 2> /dev/null); n0=${n0:-0}
  grep -q "^$L;" logs/stage2_unfinished.txt || echo "$L;rc=124;Stage 2 not ended inside a Stage 1b+2 batch of the local p3 loop (3600 s), $n0 Borel subgroups in the checkpoint; continued by validation/p3_stage2/queue2.sh (${RUNG##*/}, scripts/stage2_wq.g, -o $MEM)" >> logs/stage2_unfinished.txt
  echo "# $L start $(date -u +%T) worker $W, $n0 Borel subgroups in the checkpoint, TL $TL, ${RUNG##*/}"
  timeout "$TL" gap -q -b -o "$MEM" -l ";$DIR/../../gap" "$RUNG" \
      -c "FS39_P3Resume( $i, $code ); QUIT;" < /dev/null >> "validation/p3_stage2/run_$i.out" 2>&1
  rc=$?
  n1=$(grep -c "^E " "logs/stage2_${L}_ckpt.txt" 2> /dev/null)
  echo "# $L end $(date -u +%T) rc=$rc, ${n1:-0} Borel subgroups in the checkpoint"
  if [ -s "logs/stage2_${L}_result.log" ]; then
    echo "$L;rc=124;resumed from the checkpoint ($n0 Borel subgroups) by validation/p3_stage2/queue2.sh (${RUNG##*/}) $(date -u)" >> logs/stage2_resumed.txt
    echo "# $L result: $(cut -c1-200 "logs/stage2_${L}_result.log")"
  fi
  rmdir "work/p3/s2lock_$i"
done < "$LIST"
echo "# queue $LIST worker $W done $(date -u +%T)"
