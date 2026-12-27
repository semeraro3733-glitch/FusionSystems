#!/bin/sh
# Runner for the units of the families q469, q453, q440 (validation/r4c3_big/notes.md; 8 December 2026): Stage 1a for
# the descendants of 729#PID with |P_2(S)| = 27 that survive the filter of filt39.h.
# The unit inputs are validation/r4c3_big/units<PID>p/u<i>.txt.gz (500 lines each, checked against
# units<PID>p/manifest.txt), lines "<idx> <36 digits of P> <mask> <node> <orbit size mod T>": the groups left by the
# Aut(S) lemmas of the notes (pred39.py, from 8 December 2026).  UNITSUF= (empty) takes the full units of the filter,
# units<PID>/ (3000 lines each), instead.
#   usage: sh validation/r4c3_big/run39.sh PID W [UNITLIST]   (UNITLIST: a file with one unit number per line, in the
#          order to be taken; default all units of the manifest)
# Results: data/stage1a/q<PID>/u<i>.txt.gz (lines idx;<Stage 1a line>;ms) and data/stage1a/q<PID>/u<i>_codes.txt (the
# survivors: idx;729;PID;node;code), the layout of the units of the families, so that scripts/helper_follow.sh q<PID>
# does Stage 1b and Stage 2.  A unit whose GAP process stops keeps its lock and its partial file work/q<PID>/u<i>.txt;
# remove the locks of units without a result before a new run, which then resumes.
DIR=$(cd "$(dirname "$0")/../.." && pwd)
PID=${1:?PID}; W=${2:-1}; LIST=${3:-}
FAM="q$PID"; V="$DIR/validation/r4c3_big"; UD="$V/units$PID${UNITSUF-p}"; WORK="$DIR/work/$FAM"; OUTD="$DIR/data/stage1a/$FAM"; LOG="$DIR/logs/units_$FAM.log"
mkdir -p "$WORK/locks" "$WORK/in" "$OUTD" "$DIR/logs"
[ -n "$LIST" ] || { LIST="$WORK/units_default.txt"; cut -d';' -f1 "$UD/manifest.txt" > "$LIST"; }
worker() {
  while read -r i; do
    [ -f "$OUTD/u$i.txt.gz" ] && continue
    mkdir "$WORK/locks/u$i" 2>/dev/null || continue
    IN="$WORK/in/u$i.txt"
    if [ ! -s "$IN" ]; then zcat "$UD/u$i.txt.gz" > "$IN.tmp" && mv "$IN.tmp" "$IN"; fi
    h=$(sha256sum < "$IN" | cut -c1-64); want=$(awk -F';' -v i="$i" '$1 == i { print $5 }' "$UD/manifest.txt")
    if [ "$h" != "$want" ]; then echo "u$i: input does not match units$PID/manifest.txt $(date -u)" >> "$LOG"; continue; fi
    cd "$DIR"
    gap -q -b -o 3g -l ";$DIR/../../gap" "$DIR/scripts/stage1a.g" "$V/unit39.g" \
        -c 'FS39_Run39Unit( '"$PID"', "'"$IN"'", "'"$WORK/u$i.txt"'", "'"$WORK/u${i}_codes.txt"'" ); QUIT;' \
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
echo "$FAM: workers finished $(date -u)" >> "$LOG"
