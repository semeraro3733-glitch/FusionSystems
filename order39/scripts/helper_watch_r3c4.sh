#!/bin/sh
# The r3c4 helper's own copy of scripts/helper_watch.sh (the shared helper scripts are kept as on the
# default branch so that the helper branches never conflict).
# Helper for a large family: wait up to LIMIT seconds (default 6900) and end early, with one line
# saying why, when something needs attention:
#   * the floor (work/<family>/floor) is above the highest unit without a result here: no worker
#     takes a new unit (the end of the helper's part, or a wrong floor);
#   * fewer Stage 1a GAP processes than min(active workers in work/<family>/workers, units without
#     a result here) for 10 minutes (a worker stopped, or the runner died);
#   * the follow loop or the publish loop (scripts/helper_loop_r3c4.sh) gone, the link
#     /home/user/FusionSystems gone, a new timeout/failure line in the helper log, or a new line of
#     the publish loop saying that nothing was published (a conflict to look at, a failed push).
# Meant to run as a tracked background task of the helper session, which is woken when it ends
# (and which stays active while it runs); otherwise it prints a heartbeat at the end.
#   usage: sh scripts/helper_watch_r3c4.sh [family]        (default r3c4)
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r3c4}; LIMIT=${LIMIT:-6900}
WORK="$DIR/work/$FAM"; OUTD="$DIR/data/stage1a/$FAM"
LOG="$DIR/logs/units_${FAM}_helper.log"; PLOG="$DIR/logs/helper_loop.log"
PAT='timeout\|giving up\|failed\|no result'; PPAT='not published\|push of .* failed'
count() { if [ -f "$LOG" ]; then grep -c "$PAT" "$LOG"; else echo 0; fi; }
pcount() { if [ -f "$PLOG" ]; then grep -c "$PPAT" "$PLOG"; else echo 0; fi; }
want() { f=$(cat "$WORK/workers" 2>/dev/null); case "$f" in ''|*[!0-9]*) echo 4;; *) echo "$f";; esac; }
floor() { f=$(cat "$WORK/floor" 2>/dev/null); case "$f" in ''|*[!0-9]*) echo 1;; *) echo "$f";; esac; }
ndone() { ls "$OUTD"/u*.txt.gz 2>/dev/null | wc -l; }
# the units of the list without a result here (whatever the floor), in ascending order
left() { cut -d';' -f1 "$WORK/units.txt" | while read -r j; do [ -f "$OUTD/u$j.txt.gz" ] || echo "$j"; done; }
base=$(count); pbase=$(pcount); t=0; short=0
while [ "$t" -lt "$LIMIT" ]; do
  sleep 60; t=$((t + 60))
  [ -f "$WORK/units.txt" ] || { echo "work/$FAM/units.txt is missing $(date -u)"; exit 0; }
  L=$(left); nl=$(echo "$L" | grep -c .); top=$(echo "$L" | tail -1)
  [ "$nl" -eq 0 ] && { echo "all units of $FAM done here $(date -u)"; exit 0; }
  [ "$(floor)" -gt "$top" ] && { echo "floor $(floor) is above the highest unit not done here (u$top), so no new units are taken; $(ndone) units done $(date -u)"; exit 0; }
  n=$(pgrep -f 'FS39_RunUnit' | wc -l)
  w=$(want); [ "$nl" -lt "$w" ] && w=$nl
  if [ "$n" -lt "$w" ]; then short=$((short + 60)); else short=0; fi
  [ "$short" -ge 600 ] && { echo "only $n Stage 1a GAP processes for 10 minutes, expected $w; $(ndone) units done, floor $(floor) $(date -u)"; exit 0; }
  pgrep -f 'sh scripts/helper_loop_r3c4.sh' > /dev/null || { echo "publish loop (helper_loop_r3c4.sh) not running $(date -u)"; exit 0; }
  pgrep -f 'sh scripts/helper_follow.sh' > /dev/null || { echo "follow loop not running $(date -u)"; exit 0; }
  [ -e /home/user/FusionSystems ] || { echo "/home/user/FusionSystems is gone $(date -u)"; exit 0; }
  if [ "$(count)" -gt "$base" ]; then echo "new problem lines in $(basename "$LOG"):"; grep "$PAT" "$LOG" | tail -3; exit 0; fi
  if [ "$(pcount)" -gt "$pbase" ]; then echo "new problem lines in $(basename "$PLOG"):"; grep "$PPAT" "$PLOG" | tail -3; exit 0; fi
done
echo "heartbeat after $LIMIT s: $(pgrep -f 'FS39_RunUnit' | wc -l) Stage 1a GAP processes, follow and publish loops running; $(ndone) units done, floor $(floor) $(date -u)"
