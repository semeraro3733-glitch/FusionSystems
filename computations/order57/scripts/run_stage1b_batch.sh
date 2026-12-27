#!/bin/sh
# Stage 1b (with the second pass of Stage 1a) for the survivors of the first
# pass found so far, in NPROC processes; resumable.  A process which writes
# nothing for STALL seconds is killed (the group it was treating is tried
# once more and then recorded as an error).
#   usage: sh scripts/run_stage1b_batch.sh [NPROC]
DIR=$(cd "$(dirname "$0")/.." && pwd)
NPROC=${1:-1}; MEM=${MEM:-3g}; STALL=${STALL:-1500}
OUT="$DIR/data/stage1b"; mkdir -p "$OUT" "$DIR/logs"
one() {
  k=$1
  f="$OUT/part_$k.txt"; att="$OUT/attempts_$k.txt"; log="$DIR/logs/stage1b_batch_$k.log"
  try=0
  while [ $try -lt 6 ]; do
    gap -q -b -o $MEM -l ";$DIR/../../gap" "$DIR/scripts/stage1b_batch.g" \
        -c 'FS57_Stage1bBatch( '"$k"', '"$NPROC"', "'"$f"'", "'"$att"'" ); Print( "FINISHED\n" ); QUIT;' >> "$log" 2>&1 < /dev/null &
    pid=$!
    # watchdog
    while kill -0 $pid 2>/dev/null; do
      sleep 30
      [ -f "$att" ] || continue
      age=$(( $(date +%s) - $(stat -c %Y "$att") ))
      if [ $age -gt $STALL ]; then echo "# stalled, killed $(date -u +%FT%TZ)" >> "$log"; kill -9 $pid; fi
    done
    if tail -n 3 "$log" | grep -q FINISHED; then break; fi
    try=$((try + 1)); echo "# restart $try $(date -u +%FT%TZ)" >> "$log"
  done
}
for k in $(seq 1 $NPROC); do one $k & done
wait
