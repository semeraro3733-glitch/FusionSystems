#!/bin/sh
# Stage 1a over all groups of order p^n in NPROC processes (process k takes
# the library numbers k, k+NPROC, ...).  Output: data/stage1a/part_<k>.txt.
#   usage: sh scripts/run_stage1a.sh [NPROC]        (P, N, FSDIR from the environment)
DIR=$(cd "$(dirname "$0")/.." && pwd)
NPROC=${1:-4}; P=${P:-7}; N=${N:-6}; FSDIR=${FSDIR:-$DIR}
mkdir -p "$FSDIR/data/stage1a" "$FSDIR/logs"
for k in $(seq 1 $NPROC); do
  rm -f "$FSDIR/data/stage1a/part_$k.txt"
  gap -q -b -o 3g -l ";$DIR/../../gap" -c 'FS76_P := '"$P"'; FS76_N := '"$N"'; FS76_DIR := "'"$FSDIR"'";' "$DIR/scripts/reduce.g" \
      -c 'FS76_Run( '"$k"', '"$NPROC"', NrSmallGroups( FS76_ORDER ), FS76_Path( "data/stage1a/part_'"$k"'.txt" ) ); Print( FS76_Counts, "\n", FS76_Timers, "\n" ); QUIT;' \
      > "$FSDIR/logs/stage1a_$k.log" 2>&1 < /dev/null &
done
wait
cat "$FSDIR"/data/stage1a/part_*.txt | sort -t';' -k1 -n > "$FSDIR/data/stage1a.txt"
