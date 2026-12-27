#!/bin/sh
# Stage 2 with the candidates of scripts/c9e5.g (FS39_USE_C9E5 := true, validation/p9_29515/stage2_c9e5.g) for the eight
# groups of t6classes.out (one G6-class of T6, 14 December 2026): p9.29515 first, which computes the candidates in
# G6 and stores them (validation/p9_29515/c9e5_cache), then the other seven, which take them from the store.
# Output per group: c9e5s2_<name>.out (with #P and #D lines) and the Stage 2 log stage2c_<name>.log; one line per group
# in c9e5s2_runs.txt.  A group with "#P DONE" in its output is skipped.
#   run: nohup setsid sh validation/p9_29515/c9e5all.sh > /dev/null 2>&1 &
DIR=$(cd "$(dirname "$0")/../.." && pwd)
V=validation/p9_29515
cd "$DIR" || exit 1
grep "^#CODE" $V/t6classes.out | while read -r tag name code; do
  [ -f "$V/c9e5s2_$name.out" ] && grep -q "^#P DONE" "$V/c9e5s2_$name.out" && continue
  t0=$(date +%s)
  # (while scripts/c9e5.g.new waits to replace scripts/c9e5.g) read the new version after stage2.g
  NEWF=""; [ -f scripts/c9e5.g.new ] && NEWF="C9E5FILE := \"$DIR/scripts/c9e5.g.new\";"
  timeout 43200 gap -q -b -o 5g -l ";$DIR/../../gap" -c "CODE := $code; NAME := \"$name\"; LOGFILE := \"$DIR/$V/stage2c_$name.log\"; $NEWF" \
      $V/stage2_c9e5.g > $V/c9e5s2_$name.out 2>&1 < /dev/null
  echo "$name $(date -u +%d.%H:%M) $(( $(date +%s) - t0 )) s: $(grep '^#P p9' $V/c9e5s2_$name.out | head -1)" >> $V/c9e5s2_runs.txt
done
