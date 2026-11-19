#!/bin/sh
# Stage 2 for the groups which exceeded the time limits of the sweep
# (logs/stage2_timeout.txt), one after the other, with the list of Borel
# subgroups kept in a file (PERSIST=true: an interrupted run continues
# without repeating the set-up) and a limit of TLONG seconds per attempt.
#   usage: sh scripts/run_stage2_long.sh        (resumable)
DIR=$(cd "$(dirname "$0")/.." && pwd)
TLONG=${TLONG:-14400}
for id in $(cat "$DIR/logs/stage2_timeout.txt" 2>/dev/null); do
  [ -s "$DIR/logs/stage2_${id}_result.log" ] && continue
  echo "$id long run started $(date -u +%FT%TZ)" >> "$DIR/logs/stage2_attempts.txt"
  PERSIST=true MEM=${MEM:-3g} timeout -k 10 $TLONG sh "$DIR/scripts/run_stage2.sh" $id
  [ -s "$DIR/logs/stage2_${id}_result.log" ] || echo "$id long run ($TLONG s) not finished $(date -u +%FT%TZ)" >> "$DIR/logs/stage2_attempts.txt"
done
