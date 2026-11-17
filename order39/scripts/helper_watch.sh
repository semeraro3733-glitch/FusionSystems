#!/bin/sh
# Helper for a large family: wait up to LIMIT seconds (default 6900) and end early, with one line
# saying why, when something needs attention: fewer Stage 1a GAP processes than active workers
# (work/<family>/workers) for 15 minutes (a worker stopped: floor above the remaining units, all
# units down to the floor done, or the runner died), the follow or publish loop gone, the link
# /home/user/FusionSystems gone, or a new timeout/failure line in the helper log.  Meant to run as
# a tracked background task of the helper session, which is woken when it ends (and which stays
# active while it runs); otherwise it prints a heartbeat at the end.
#   usage: sh scripts/helper_watch.sh [family]        (default r3c4)
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r3c4}; LIMIT=${LIMIT:-6900}
LOG="$DIR/logs/units_${FAM}_helper.log"
PAT='timeout\|giving up\|failed\|no result'
count() { if [ -f "$LOG" ]; then grep -c "$PAT" "$LOG"; else echo 0; fi; }
want() { f=$(cat "$DIR/work/$FAM/workers" 2>/dev/null); case "$f" in ''|*[!0-9]*) echo 4;; *) echo "$f";; esac; }
done_units() { ls "$DIR/data/stage1a/$FAM"/u*.txt.gz 2>/dev/null | wc -l; }
base=$(count); t=0; short=0
while [ "$t" -lt "$LIMIT" ]; do
  sleep 60; t=$((t + 60))
  n=$(pgrep -f 'FS39_RunUnit' | wc -l)
  if [ "$n" -lt "$(want)" ]; then short=$((short + 60)); else short=0; fi
  [ "$short" -ge 900 ] && { echo "only $n of $(want) Stage 1a GAP processes for 15 minutes ($(done_units) units done, floor $(cat "$DIR/work/$FAM/floor" 2>/dev/null || echo 1)) $(date -u)"; exit 0; }
  pgrep -f 'sh scripts/helper_loop.sh' > /dev/null || { echo "publish loop not running $(date -u)"; exit 0; }
  pgrep -f 'sh scripts/helper_follow.sh' > /dev/null || { echo "follow loop not running $(date -u)"; exit 0; }
  [ -e /home/user/FusionSystems ] || { echo "/home/user/FusionSystems is gone $(date -u)"; exit 0; }
  if [ "$(count)" -gt "$base" ]; then echo "new problem lines in $(basename "$LOG"):"; grep "$PAT" "$LOG" | tail -3; exit 0; fi
done
echo "heartbeat after $LIMIT s: $(pgrep -f 'FS39_RunUnit' | wc -l) Stage 1a GAP processes, follow and publish loops running; $(done_units) units done, floor $(cat "$DIR/work/$FAM/floor" 2>/dev/null || echo 1) $(date -u)"
