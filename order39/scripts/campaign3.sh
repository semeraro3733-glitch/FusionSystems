#!/bin/sh
# Stage 1a of the remaining families, one after another, with W processes (default 3).
# The queue scripts/campaign3_queue.txt (lines "small rank pclass" for a family with a
# group file, "units rank pclass" for a large family) is read again before each family,
# so it may be edited while the campaign runs; logs/campaign3_done.txt records the
# families whose Stage 1a is complete ("1a r<rank>c<pclass>").  Stage 1b and Stage 2
# are done by scripts/follow3.sh.  Everything is resumable: start the script again after
# an interruption.
DIR=$(cd "$(dirname "$0")/.." && pwd)
W=${W:-3}
touch "$DIR/logs/campaign3_done.txt"
while :; do
  next=$(awk 'FILENAME == ARGV[1] { done[$2] = 1; next } /^(small|units) / { f = "r" $2 "c" $3; if (!(f in done)) { print; exit } }' \
         "$DIR/logs/campaign3_done.txt" "$DIR/scripts/campaign3_queue.txt")
  [ -z "$next" ] && break
  set -- $next; kind=$1; R=$2; C=$3; FAM="r${R}c${C}"
  echo "1a-start $FAM $(date -u)" >> "$DIR/logs/campaign3.log"
  if [ "$kind" = "small" ]; then
    # (a Stage 1a run of this family started by hand: wait for it)
    while pgrep -f "run_stage1a_wd.sh $R $C" > /dev/null; do sleep 60; done
    [ -f "$DIR/data/stage1a/$FAM.txt" ] || sh "$DIR/scripts/run_stage1a_wd.sh" "$R" "$C" "$W"
    [ -f "$DIR/data/stage1a/$FAM.txt" ] && echo "1a $FAM" >> "$DIR/logs/campaign3_done.txt"
  else
    sh "$DIR/scripts/run_units.sh" "$R" "$C" "$W"
    sh "$DIR/scripts/finish_units.sh" "$R" "$C" && echo "1a $FAM" >> "$DIR/logs/campaign3_done.txt"
  fi
  grep -q "^1a $FAM\$" "$DIR/logs/campaign3_done.txt" || { echo "1a-incomplete $FAM $(date -u)" >> "$DIR/logs/campaign3.log"; break; }
done
echo "campaign3 Stage 1a: queue finished $(date -u)" >> "$DIR/logs/campaign3.log"
