#!/bin/sh
# Rerun the Stage 1a error groups of a family given by units (lines "idx;error;..." in
# data/stage1a/<family>/u<j>.txt.gz) with more memory, one after the other, at nice 10 and with
# oom_score_adj 1000 (the OOM killer takes this process first): scripts/recompute_group.g
# (FS39_RecomputeGroup) generates the group again from its parent and age, runs Stage 1a, and Stage 2
# if it survives (logs/stage2_<label>*.log as for the other groups).  The new Stage 1a line goes to
# data/stage1a/<family>_reruns.txt, which replaces the error line when the family is assembled.
# A group with a line there is skipped.
# With a fourth argument DEFER (a rank, e.g. 6), Stage 1a is FS39_CheapDefer( S, DEFER )
# (scripts/cheap_defer.g: Aut(E) not computed for the candidates E with |E| > 3^6 and rank >= DEFER,
# which are kept as candidates; a rejection is valid as it stands, a survivor stays an error).
#   usage: sh scripts/rerun_errors.sh rank pclass [MEM [DEFER]]      (MEM default 7g)
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
R=$1; C=$2; MEM=${3:-7g}; DEFER=${4:-}; FAM="r${R}c${C}"
if [ -n "$DEFER" ]; then
  EXTRA="scripts/cheap_defer.g"; CALL="FS39_RecomputeGroupDeferred( $R, $C, IDX, $DEFER )"; NOTE=" and Aut(E) deferred for rank >= $DEFER"
else
  EXTRA=""; CALL="FS39_RecomputeGroup( $R, $C, IDX )"; NOTE=""
fi
OUT="data/stage1a/${FAM}_reruns.txt"
touch "$OUT"
for idx in $(for f in data/stage1a/$FAM/u*.txt.gz; do zcat "$f" | awk -F';' '$2 == "error" { print $1 }'; done | sort -n); do
  grep -q "^$idx;" "$OUT" && continue
  L="$FAM.$idx"
  nice -n 10 timeout 21600 gap -q -b -o "$MEM" -l ";$DIR/../../gap" scripts/stage2.g scripts/unit1a.g scripts/recompute_group.g $EXTRA \
      -c 'SetInfoLevel( InfoFusionSystems, 1 ); '"$(echo "$CALL" | sed "s/IDX/$idx/")"'; QUIT;' > "work/recompute/$L.run" 2>&1 < /dev/null &
  pid=$!
  sleep 2; for p in $(pgrep -P $pid) $pid; do echo 1000 > /proc/$p/oom_score_adj 2>/dev/null; done
  wait $pid; rc=$?
  if [ -s "work/recompute/${L}_1a.txt" ] && ! head -n 1 "work/recompute/${L}_1a.txt" | grep -q ";error;"; then
    head -n 1 "work/recompute/${L}_1a.txt" >> "$OUT"
    echo "$L rc=$rc $(head -n 1 "work/recompute/${L}_1a.txt" | cut -c1-80) $(cat logs/stage2_${L}_result.log 2>/dev/null | cut -c1-60) $(date -u) (rerun of a Stage 1a error with $MEM$NOTE)" >> work/recompute/done.txt
  else
    # (an error again, e.g. the memory limit inside FS38_Cheap: not recorded as a result, so the
    # group is tried again by a later run with more memory)
    echo "$L rc=$rc no Stage 1a result with $MEM$NOTE: $(head -n 1 "work/recompute/${L}_1a.txt" 2>/dev/null | cut -c1-60) $(date -u)" >> work/recompute/done.txt
  fi
done
