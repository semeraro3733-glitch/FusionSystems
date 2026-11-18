#!/bin/sh
# Helper for a large family: wait up to LIMIT seconds (default 6900) and end early, with one line
# saying why, when something needs attention: no Stage 1a GAP process for 10 minutes (runner dead,
# or all units down to the floor done), the follow or publish loop gone, the link
# /home/user/FusionSystems gone, a new timeout/failure line in the helper log, or a new CONFLICT or
# failed push in the publish loop's log (logs/helper_loop.log).  Meant to run as
# a tracked background task of the helper session, which is woken when it ends (and which stays
# active while it runs); otherwise it prints a heartbeat at the end.
#   usage: sh scripts/helper_watch.sh [family]        (default r3c4)
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r3c4}; LIMIT=${LIMIT:-6900}
LOG="$DIR/logs/units_${FAM}_helper.log"
PAT='timeout\|giving up\|failed\|no result'
count() { if [ -f "$LOG" ]; then grep -c "$PAT" "$LOG"; else echo 0; fi; }
LLOG="$DIR/logs/helper_loop.log"; LPAT='CONFLICT\|push of .* failed'
lcount() { if [ -f "$LLOG" ]; then grep -c "$LPAT" "$LLOG"; else echo 0; fi; }
base=$(count); lbase=$(lcount); t=0; idle=0
while [ "$t" -lt "$LIMIT" ]; do
  sleep 60; t=$((t + 60))
  if [ "$(pgrep -f 'FS39_RunUnit' | wc -l)" -eq 0 ]; then idle=$((idle + 60)); else idle=0; fi
  [ "$idle" -ge 600 ] && { echo "no Stage 1a GAP process for 10 minutes ($(ls "$DIR/data/stage1a/$FAM"/u*.txt.gz 2>/dev/null | wc -l) units done, floor $(cat "$DIR/work/$FAM/floor" 2>/dev/null || echo 1)) $(date -u)"; exit 0; }
  pgrep -f 'sh scripts/helper_loop.sh' > /dev/null || { echo "publish loop not running $(date -u)"; exit 0; }
  pgrep -f 'sh scripts/helper_follow.sh' > /dev/null || { echo "follow loop not running $(date -u)"; exit 0; }
  [ -e /home/user/FusionSystems ] || { echo "/home/user/FusionSystems is gone $(date -u)"; exit 0; }
  if [ "$(count)" -gt "$base" ]; then echo "new problem lines in $(basename "$LOG"):"; grep "$PAT" "$LOG" | tail -3; exit 0; fi
  if [ "$(lcount)" -gt "$lbase" ]; then echo "new problem lines in $(basename "$LLOG"):"; grep "$LPAT" "$LLOG" | tail -3; exit 0; fi
done
echo "heartbeat after $LIMIT s: runner, follow and publish loops running; $(ls "$DIR/data/stage1a/$FAM"/u*.txt.gz 2>/dev/null | wc -l) units done $(date -u)"
