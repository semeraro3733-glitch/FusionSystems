#!/bin/sh
# Stage 1b again for the reject lines of data/stage1b/<fam>_lost15dec.txt (validation/lost15dec/redo1b.g), in
# chunks of CHUNK groups per GAP process; output validation/lost15dec/<fam>_stage1b_redo.txt, log <fam>_redo.log
# (start, stop, and the last 30 lines of the GAP output of a chunk that gave no new line; the output of the last
# chunk is in <fam>_gap_last.out).  Resumable (the indices already in the output are skipped); stops before the
# next chunk when the file validation/lost15dec/STOP exists.  A chunk whose GAP process ends without a new line
# gives an error line for its first group.
#   usage (from order39/): sh validation/lost15dec/run_redo1b.sh <fam>      (MEM default 2g, CHUNK default 40)
DIR=$(pwd); FAM=$1; MEM=${MEM:-2g}; CHUNK=${CHUNK:-40}
V=validation/lost15dec
IN=data/stage1b/${FAM}_lost15dec.txt; OUT=$V/${FAM}_stage1b_redo.txt; LOG=$V/${FAM}_redo.log; LAST=$V/${FAM}_gap_last.out
touch "$OUT"
echo "$(date -u +%T) run_redo1b.sh $FAM: start (MEM $MEM, CHUNK $CHUNK; $(wc -l < "$OUT") lines in the output)" >> "$LOG"
while [ ! -e "$V/STOP" ]; do
  IDS=$(awk -F';' 'FILENAME==ARGV[1] { done[$1]=1; next } $2=="reject" && !($1 in done) { print $1 }' "$OUT" "$IN" | head -n "$CHUNK" | paste -sd, -)
  if [ -z "$IDS" ]; then echo "$(date -u +%T) run_redo1b.sh $FAM: all done ($(wc -l < "$OUT") lines)" >> "$LOG"; break; fi
  before=$(wc -l < "$OUT")
  gap -q -b -o "$MEM" -l ";$DIR/../../gap" "$V/redo1b.g" \
      -c "FS39_RedoLost1b( \"$FAM\", [ $IDS ], \"$DIR/$OUT\" ); QUIT;" < /dev/null > "$LAST" 2>&1
  after=$(wc -l < "$OUT")
  if [ "$after" -le "$before" ]; then
    first=${IDS%%,*}
    echo "$first;error;the GAP process ended without a result (memory limit $MEM?)" >> "$OUT"
    { echo "$(date -u +%T) chunk starting at $first gave no line; last lines of the GAP output:"; tail -30 "$LAST"; } >> "$LOG"
  fi
done
[ -e "$V/STOP" ] && echo "$(date -u +%T) run_redo1b.sh $FAM: stopped (STOP file; $(wc -l < "$OUT") lines in the output)" >> "$LOG"
