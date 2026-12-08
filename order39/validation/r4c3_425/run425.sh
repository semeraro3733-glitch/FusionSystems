#!/bin/sh
# Runner for the units of the family q425 (validation/r4c3_425/notes.md; 8 December 2026): Stage 1a for the descendants
# of 729#425 that survive the filter of ladder/filt425.h, without the groups whose only flag is II.0 (Lemma II.0).
# The 112 unit inputs are validation/r4c3_425/units/u<i>.txt.gz (3000 lines each, the last 157; checked against
# units/manifest.txt), lines "<idx> <39 digits of P> <mask> <node> <orbit size mod T>".
#   usage: sh validation/r4c3_425/run425.sh W [UNITLIST]      (UNITLIST: a file with one unit number per line, in the
#          order to be taken; default 1 .. 112)
# Results: data/stage1a/q425/u<i>.txt.gz (lines idx;<Stage 1a line>;ms) and data/stage1a/q425/u<i>_codes.txt (the
# survivors: idx;729;425;node;code), the layout of the units of the families, so that scripts/helper_follow.sh q425
# does Stage 1b and Stage 2.  A unit whose GAP process stops (error, memory, restart) keeps its lock and its partial
# file work/q425/u<i>.txt; scripts/restart.sh removes the locks of units without a result, and the next run resumes.
DIR=$(cd "$(dirname "$0")/../.." && pwd)
W=${1:-1}; LIST=${2:-}
V="$DIR/validation/r4c3_425"; WORK="$DIR/work/q425"; OUTD="$DIR/data/stage1a/q425"; LOG="$DIR/logs/units_q425.log"
mkdir -p "$WORK/locks" "$WORK/in" "$OUTD" "$DIR/logs"
[ -n "$LIST" ] || { LIST="$WORK/units_default.txt"; seq 1 112 > "$LIST"; }
worker() {
  while read -r i; do
    [ -f "$OUTD/u$i.txt.gz" ] && continue
    mkdir "$WORK/locks/u$i" 2>/dev/null || continue
    IN="$WORK/in/u$i.txt"
    if [ ! -s "$IN" ]; then zcat "$V/units/u$i.txt.gz" > "$IN.tmp" && mv "$IN.tmp" "$IN"; fi
    h=$(sha256sum < "$IN" | cut -c1-64); want=$(awk -F';' -v i="$i" '$1 == i { print $5 }' "$V/units/manifest.txt")
    if [ "$h" != "$want" ]; then echo "u$i: input does not match units/manifest.txt $(date -u)" >> "$LOG"; continue; fi
    cd "$DIR"
    gap -q -b -o 3g -l ";$DIR/../gap" "$DIR/scripts/stage1a.g" "$V/unit425.g" \
        -c 'FS39_Run425Unit( "'"$IN"'", "'"$WORK/u$i.txt"'", "'"$WORK/u${i}_codes.txt"'" ); QUIT;' \
        >> "$WORK/u$i.run" 2>&1 < /dev/null
    if grep -q "^Error" "$WORK/u$i.run"; then echo "u$i: GAP error, see $WORK/u$i.run $(date -u)" >> "$LOG"; continue; fi
    nin=$(wc -l < "$IN"); n=$(cut -d';' -f1 "$WORK/u$i.txt" 2>/dev/null | sort -u | wc -l)
    if [ "$n" -lt "$nin" ]; then echo "u$i: $n of $nin lines only, see $WORK/u$i.run $(date -u)" >> "$LOG"; continue; fi
    s=$(grep -c ';survive;' "$WORK/u$i.txt"); e=$(grep -c ';error;' "$WORK/u$i.txt")
    sort -t';' -k1,1n -u "$WORK/u$i.txt" | gzip -9 -c > "$OUTD/u$i.txt.gz.tmp" && mv "$OUTD/u$i.txt.gz.tmp" "$OUTD/u$i.txt.gz"
    [ -f "$WORK/u${i}_codes.txt" ] && mv "$WORK/u${i}_codes.txt" "$OUTD/u${i}_codes.txt"
    rm -f "$WORK/u$i.txt" "$WORK/u$i.run" "$IN"
    echo "u$i: done ($n groups, $s survive, $e errors) $(date -u)" >> "$LOG"
  done < "$LIST"
}
k=1
while [ "$k" -le "$W" ]; do worker & sleep 3; k=$((k + 1)); done
wait
echo "q425: workers finished $(date -u)" >> "$LOG"
