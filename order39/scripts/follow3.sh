#!/bin/sh
# Stage 1b and Stage 2 for the families of scripts/campaign3_queue.txt whose Stage 1a is
# complete (logs/campaign3_done.txt), with W processes (default 1), in the order of the
# queue; records "2 r<rank>c<pclass>" in logs/campaign3_done.txt.  Waits for Stage 1a of
# the next family.  Resumable.
DIR=$(cd "$(dirname "$0")/.." && pwd)
W=${W:-1}
touch "$DIR/logs/campaign3_done.txt"
while :; do
  next=$(awk 'FILENAME == ARGV[1] { if ($1 == "2") done[$2] = 1; next } /^(small|units) / { f = "r" $2 "c" $3; if (!(f in done)) { print; exit } }' \
         "$DIR/logs/campaign3_done.txt" "$DIR/scripts/campaign3_queue.txt")
  [ -z "$next" ] && break
  set -- $next; R=$2; C=$3; FAM="r${R}c${C}"
  while ! grep -q "^1a $FAM\$" "$DIR/logs/campaign3_done.txt"; do sleep 120; done
  sh "$DIR/scripts/run_stage1b_par.sh" "$R" "$C" "$W"
  sh "$DIR/scripts/run_stage2_par.sh" "$W" "$R:$C"
  echo "2 $FAM" >> "$DIR/logs/campaign3_done.txt"
  echo "2-done $FAM $(date -u)" >> "$DIR/logs/campaign3.log"
done
