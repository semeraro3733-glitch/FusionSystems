#!/bin/sh
# Stage 2 for the groups which exceeded the time limits of the sweep or whose
# set-up did not finish under them (logs/stage2_timeout.txt), with the list of
# the Borel subgroups kept in a file (PERSIST=true: an interrupted run
# continues without repeating the set-up) and a limit of TLONG seconds.
# Several workers may run at the same time: a worker claims a group with the
# lock file logs/locks/long_<id> (its process id); a group whose GAP process
# is running is never claimed.
#   MODE=normal (default): the groups of logs/stage2_timeout.txt, with MEM
#     (default 2500m); a group which reaches the memory limit is passed to
#     logs/stage2_bigmem.txt, a group which reaches the time limit is left for
#     a decision by hand ("<id> long run (... s) not finished" in
#     logs/stage2_attempts.txt);
#   MODE=bigmem: the groups of logs/stage2_bigmem.txt, with MEM (default 5g).
#   usage: [MODE=bigmem] sh scripts/run_stage2_long.sh        (resumable)
DIR=$(cd "$(dirname "$0")/.." && pwd)
TLONG=${TLONG:-14400}; MODE=${1:-${MODE:-normal}}
if [ "$MODE" = bigmem ]; then LIST="$DIR/logs/stage2_bigmem.txt"; MEM=${MEM:-4500m}; TAG="bigmem run"
else LIST="$DIR/logs/stage2_timeout.txt"; MEM=${MEM:-3g}; TAG="long run"; fi
mkdir -p "$DIR/logs/locks"
while :; do
  id=""
  for i in $(cat "$LIST" 2>/dev/null); do
    [ -s "$DIR/logs/stage2_${i}_result.log" ] && continue
    grep -q "^$i $TAG (" "$DIR/logs/stage2_attempts.txt" 2>/dev/null && continue
    [ "$MODE" = normal ] && grep -qx "$i" "$DIR/logs/stage2_bigmem.txt" 2>/dev/null && continue
    pgrep -f "FS76_RunStage2\( $i \)" > /dev/null 2>&1 && continue
    lock="$DIR/logs/locks/long_$i"
    if [ -s "$lock" ] && kill -0 "$(cat "$lock")" 2>/dev/null; then continue; fi
    echo $$ > "$lock"; id=$i; break
  done
  [ -z "$id" ] && break
  echo "$id $TAG started (MEM $MEM) $(date -u +%FT%TZ)" >> "$DIR/logs/stage2_attempts.txt"
  LONGRUN=1 PERSIST=true MEM=$MEM timeout -k 10 $TLONG sh "$DIR/scripts/run_stage2.sh" $id
  if [ ! -s "$DIR/logs/stage2_${id}_result.log" ]; then
    if grep -q 'reached the pre-set memory limit' "$DIR/logs/stage2_${id}.run" 2>/dev/null && [ "$MODE" = normal ]; then
      grep -qx "$id" "$DIR/logs/stage2_bigmem.txt" 2>/dev/null || echo "$id" >> "$DIR/logs/stage2_bigmem.txt"
      echo "$id $TAG: memory limit $MEM reached, passed to the bigmem runs $(date -u +%FT%TZ)" >> "$DIR/logs/stage2_attempts.txt"
    else
      echo "$id $TAG ($TLONG s) not finished $(date -u +%FT%TZ)" >> "$DIR/logs/stage2_attempts.txt"
    fi
  fi
  rm -f "$DIR/logs/locks/long_$id"
done
