#!/bin/sh
# Stage 2 for the groups which exceeded the time limits of the sweep or whose
# set-up did not finish under them (logs/stage2_timeout.txt), with the list of
# the Borel subgroups kept in a file (PERSIST=true: an interrupted run
# continues without repeating the set-up) and a limit of TLONG seconds.
# Several workers may run at the same time: a worker claims a group with the
# lock file logs/locks/long_<id> (its process id).  A group whose long run
# did not finish ("<id> long run (... s) not finished" in
# logs/stage2_attempts.txt) is left for a decision by hand.
#   usage: sh scripts/run_stage2_long.sh        (resumable)
DIR=$(cd "$(dirname "$0")/.." && pwd)
TLONG=${TLONG:-14400}
mkdir -p "$DIR/logs/locks"
while :; do
  id=""
  for i in $(cat "$DIR/logs/stage2_timeout.txt" 2>/dev/null); do
    [ -s "$DIR/logs/stage2_${i}_result.log" ] && continue
    grep -q "^$i long run (" "$DIR/logs/stage2_attempts.txt" 2>/dev/null && continue
    lock="$DIR/logs/locks/long_$i"
    if [ -s "$lock" ] && kill -0 "$(cat "$lock")" 2>/dev/null; then continue; fi
    echo $$ > "$lock"; id=$i; break
  done
  [ -z "$id" ] && break
  echo "$id long run started $(date -u +%FT%TZ)" >> "$DIR/logs/stage2_attempts.txt"
  LONGRUN=1 PERSIST=true MEM=${MEM:-3g} timeout -k 10 $TLONG sh "$DIR/scripts/run_stage2.sh" $id
  [ -s "$DIR/logs/stage2_${id}_result.log" ] || echo "$id long run ($TLONG s) not finished $(date -u +%FT%TZ)" >> "$DIR/logs/stage2_attempts.txt"
  rm -f "$DIR/logs/locks/long_$id"
done
