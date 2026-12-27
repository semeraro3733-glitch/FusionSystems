#!/bin/sh
# run_redo1b_list.sh (26 December 2026, 02:26 UTC): as run_redo1b.sh, but only for the indices in the file LIST
# (one index per line, all with a reject line in data/stage1b/<fam>_lost15dec.txt), with the output OUT, the log
# OUT.log and the output of the last chunk in OUT.gap_last.  For a share of a family on another machine (the lines
# are joined afterwards; notes.md).  Resumable (the indices already in OUT are skipped); stops before the next chunk
# when the file validation/lost15dec/STOP exists.
#   usage (from order39/): sh validation/lost15dec/run_redo1b_list.sh <fam> <list> <out>   (MEM default 2g, CHUNK default 40)
DIR=$(pwd); FAM=$1; LIST=$2; OUT=$3; MEM=${MEM:-2g}; CHUNK=${CHUNK:-40}
V=validation/lost15dec
LOG=$OUT.log; LAST=$OUT.gap_last
[ -s "$LIST" ] || { echo "run_redo1b_list.sh: no list $LIST"; exit 1; }
touch "$OUT"
echo "$(date -u +%T) run_redo1b_list.sh $FAM $LIST: start (MEM $MEM, CHUNK $CHUNK; $(wc -l < "$LIST") indices, $(wc -l < "$OUT") lines in the output)" >> "$LOG"
while [ ! -e "$V/STOP" ]; do
  IDS=$(awk -F';' 'FILENAME==ARGV[1] { done[$1]=1; next } !($1 in done) { print $1 }' "$OUT" "$LIST" | head -n "$CHUNK" | paste -sd, -)
  if [ -z "$IDS" ]; then echo "$(date -u +%T) run_redo1b_list.sh $FAM: all done ($(wc -l < "$OUT") lines)" >> "$LOG"; break; fi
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
[ -e "$V/STOP" ] && echo "$(date -u +%T) run_redo1b_list.sh $FAM: stopped (STOP file; $(wc -l < "$OUT") lines in the output)" >> "$LOG"
