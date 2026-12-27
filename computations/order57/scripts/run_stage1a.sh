#!/bin/sh
# Stage 1a over all groups of order 5^7 in NPROC processes (process k takes
# the library numbers congruent to k modulo NPROC), resumable: a group with
# a line in the output is skipped, and a process which has died is started
# again (at most RETRY times) until all groups are done.
#   usage: sh scripts/run_stage1a.sh [NPROC] [OUTDIR]     (default OUTDIR: data/stage1a)
#   IDS=<file>: only the library numbers listed in the file
DIR=$(cd "$(dirname "$0")/.." && pwd)
NPROC=${1:-2}; OUT=${2:-$DIR/data/stage1a}; MEM=${MEM:-3g}; RETRY=${RETRY:-20}
P=${P:-5}; N=${N:-7}; FSDIR=${FSDIR:-$DIR}
mkdir -p "$OUT" "$FSDIR/logs"
TAG=$(basename "$OUT")
one() {
  k=$1
  if [ -n "$IDS" ]; then CALL='FS57_RunList( "'"$IDS"'", '"$k"', '"$NPROC"', "'"$OUT"'/part_'"$k"'.txt" );'
  else CALL='FS57_Run( '"$k"', '"$NPROC"', "'"$OUT"'/part_'"$k"'.txt" );'; fi
  try=0
  while [ $try -lt $RETRY ]; do
    gap -q -b -o $MEM -l ";$DIR/../../gap" -c 'FS76_P := '"$P"'; FS76_N := '"$N"'; FS76_DIR := "'"$FSDIR"'";' "$DIR/scripts/stage1a.g" \
        -c "$CALL"' Print( "FINISHED\n" ); QUIT;' >> "$FSDIR/logs/${TAG}_$k.log" 2>&1 < /dev/null
    if tail -n 3 "$FSDIR/logs/${TAG}_$k.log" | grep -q FINISHED; then break; fi
    try=$((try + 1)); echo "# restart $try $(date -u +%FT%TZ)" >> "$FSDIR/logs/${TAG}_$k.log"
  done
}
for k in $(seq 1 $NPROC); do one $k & done
wait
echo "done $(date -u +%FT%TZ)" > "$FSDIR/logs/${TAG}_done.txt"
