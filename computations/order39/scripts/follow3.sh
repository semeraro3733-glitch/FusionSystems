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
  # (29 November 2026) a pass whose workers were killed (out of memory) also returns; so the family is
  # recorded as done only when every Stage 1b survivor has a result, after at most three more passes
  for pass in 1 2 3; do
    missing=$(awk -F';' '$2=="survive" { print $1 }' "$DIR/data/stage1b/$FAM.txt" | while read i; do [ -s "$DIR/logs/stage2_${FAM}.${i}_result.log" ] || echo "$i"; done | wc -l)
    [ "$missing" -eq 0 ] && break
    echo "$FAM: $missing Stage 1b survivors without a Stage 2 result after the pass; pass $pass again $(date -u)" >> "$DIR/logs/campaign3.log"
    sh "$DIR/scripts/run_stage2_par.sh" "$W" "$R:$C"
  done
  echo "2 $FAM" >> "$DIR/logs/campaign3_done.txt"
  echo "2-done $FAM $(date -u)" >> "$DIR/logs/campaign3.log"
done
