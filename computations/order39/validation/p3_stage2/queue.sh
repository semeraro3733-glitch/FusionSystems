#!/bin/sh
# queue.sh (14 December 2026, 19:40 UTC): Stage 2 of the groups of family p3 listed in a file (one index a line), one
# after the other, each continued from its checkpoint by validation/p3_stage2/run_wq.g (scripts/stage2.g with
# scripts/stage2_wq.g) under -o $MEM and at most $TL seconds.  A group with a result log is skipped, and a lock
# directory work/p3/s2lock_<index> keeps two workers on the same list apart.  The groups are those whose Stage 2 did
# not end inside the Stage 1b+2 batches of the local p3 loop (scripts/helper_follow.sh p3, 3600 s a batch); each gets a
# line in logs/stage2_unfinished.txt when it is taken over here (so that a loop does not start it again), and a line
# in logs/stage2_resumed.txt when its result is written.  A group stopped by the time limit keeps its checkpoint, so a
# second pass over the list (with a larger TL) continues it.
#   run (in order39): MEM=6g TL=10800 sh validation/p3_stage2/queue.sh <list file> <worker name>
DIR=$(cd "$(dirname "$0")/../.." && pwd); cd "$DIR" || exit 1
LIST=$1; W=${2:-1}; MEM=${MEM:-6g}; TL=${TL:-10800}
mkdir -p work/p3
while read -r i; do
  [ -z "$i" ] && continue
  L=p3.$i
  [ -s "logs/stage2_${L}_result.log" ] && continue
  mkdir "work/p3/s2lock_$i" 2> /dev/null || continue
  code=$(grep -h "^$i;" data/stage1a/p3/u*_codes.txt | head -n 1 | cut -d';' -f5)
  if [ -z "$code" ]; then echo "# $L: no code found"; rmdir "work/p3/s2lock_$i"; continue; fi
  n0=$(grep -c "^E " "logs/stage2_${L}_ckpt.txt" 2> /dev/null); n0=${n0:-0}
  grep -q "^$L;" logs/stage2_unfinished.txt || echo "$L;rc=124;Stage 2 not ended inside a Stage 1b+2 batch of the local p3 loop (3600 s), $n0 Borel subgroups in the checkpoint; continued by validation/p3_stage2/queue.sh (scripts/stage2_wq.g, -o $MEM)" >> logs/stage2_unfinished.txt
  echo "# $L start $(date -u +%T) worker $W, $n0 Borel subgroups in the checkpoint, TL $TL"
  timeout "$TL" gap -q -b -o "$MEM" -l ";$DIR/../../gap" validation/p3_stage2/run_wq.g \
      -c "FS39_P3Resume( $i, $code ); QUIT;" < /dev/null >> "validation/p3_stage2/run_$i.out" 2>&1
  rc=$?
  n1=$(grep -c "^E " "logs/stage2_${L}_ckpt.txt" 2> /dev/null)
  echo "# $L end $(date -u +%T) rc=$rc, ${n1:-0} Borel subgroups in the checkpoint"
  if [ -s "logs/stage2_${L}_result.log" ]; then
    echo "$L;rc=124;resumed from the checkpoint ($n0 Borel subgroups) by validation/p3_stage2/queue.sh $(date -u)" >> logs/stage2_resumed.txt
    echo "# $L result: $(cut -c1-200 "logs/stage2_${L}_result.log")"
  fi
  rmdir "work/p3/s2lock_$i"
done < "$LIST"
echo "# queue $LIST worker $W done $(date -u +%T)"
