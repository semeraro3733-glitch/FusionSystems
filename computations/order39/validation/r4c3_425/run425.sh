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
# From 8 December 2026 (about 21:30 UTC), with PRE1B=1 (the default): unit425b.g instead of unit425.g, i.e. Stage 1a
# and, for each survivor, the prefilter of Stage 1b (scripts/stage1b.g) in the same process; its rejections
# (work/q425/u<i>_pre1b.txt, lines of Stage 1b) become data/stage1b/q425_partu<i>of1.txt when the unit is done, which
# scripts/helper_follow.sh q425 merges into data/stage1b/q425.txt as a part file of its own (notes.md).  PRE1B=0: as
# before.
DIR=$(cd "$(dirname "$0")/../.." && pwd)
W=${1:-1}; LIST=${2:-}; PRE1B=${PRE1B:-1}
V="$DIR/validation/r4c3_425"; WORK="$DIR/work/q425"; OUTD="$DIR/data/stage1a/q425"; LOG="$DIR/logs/units_q425.log"
mkdir -p "$WORK/locks" "$WORK/in" "$OUTD" "$DIR/logs"
[ -n "$LIST" ] || { LIST="$WORK/units_default.txt"; seq 1 112 > "$LIST"; }
worker() {
  while read -r i; do
    [ -f "$OUTD/u$i.txt.gz" ] && continue
    # (from 9 December 2026) units recorded from the reports of the helper sessions, and units listed in
    # work/q425/skip.txt (local to this machine, not in git; scripts/restart.sh writes it from the unit lists given to
    # helper sessions), are not computed here
    grep -q "^A $i " "$DIR/data/helpers/q425.txt" 2>/dev/null && continue
    grep -qx "$i" "$WORK/skip.txt" 2>/dev/null && continue
    mkdir "$WORK/locks/u$i" 2>/dev/null || continue
    IN="$WORK/in/u$i.txt"
    if [ ! -s "$IN" ]; then zcat "$V/units/u$i.txt.gz" > "$IN.tmp" && mv "$IN.tmp" "$IN"; fi
    h=$(sha256sum < "$IN" | cut -c1-64); want=$(awk -F';' -v i="$i" '$1 == i { print $5 }' "$V/units/manifest.txt")
    if [ "$h" != "$want" ]; then echo "u$i: input does not match units/manifest.txt $(date -u)" >> "$LOG"; continue; fi
    cd "$DIR"
    if [ "$PRE1B" = 1 ]; then
      gap -q -b -o 3g -l ";$DIR/../../gap" "$DIR/scripts/stage1b2_batch.g" "$V/unit425b.g" \
          -c 'FS39_Run425UnitB( "'"$IN"'", "'"$WORK/u$i.txt"'", "'"$WORK/u${i}_codes.txt"'", "'"$WORK/u${i}_pre1b.txt"'" ); QUIT;' \
          >> "$WORK/u$i.run" 2>&1 < /dev/null
    else
      gap -q -b -o 3g -l ";$DIR/../../gap" "$DIR/scripts/stage1a.g" "$V/unit425.g" \
          -c 'FS39_Run425Unit( "'"$IN"'", "'"$WORK/u$i.txt"'", "'"$WORK/u${i}_codes.txt"'" ); QUIT;' \
          >> "$WORK/u$i.run" 2>&1 < /dev/null
    fi
    if grep -q "^Error" "$WORK/u$i.run"; then echo "u$i: GAP error, see $WORK/u$i.run $(date -u)" >> "$LOG"; continue; fi
    nin=$(wc -l < "$IN"); n=$(cut -d';' -f1 "$WORK/u$i.txt" 2>/dev/null | sort -u | wc -l)
    if [ "$n" -lt "$nin" ]; then echo "u$i: $n of $nin lines only, see $WORK/u$i.run $(date -u)" >> "$LOG"; continue; fi
    s=$(grep -c ';survive;' "$WORK/u$i.txt"); e=$(grep -c ';error;' "$WORK/u$i.txt"); p=0
    # the rejections of the prefilter of Stage 1b first, so that they are there when the survivors become visible
    if [ -s "$WORK/u${i}_pre1b.txt" ]; then
      p=$(cut -d';' -f1 "$WORK/u${i}_pre1b.txt" | sort -u | wc -l)
      sort -t';' -k1,1n -u "$WORK/u${i}_pre1b.txt" > "$DIR/data/stage1b/q425_partu${i}of1.txt.tmp" && \
        mv "$DIR/data/stage1b/q425_partu${i}of1.txt.tmp" "$DIR/data/stage1b/q425_partu${i}of1.txt"
    fi
    sort -t';' -k1,1n -u "$WORK/u$i.txt" | gzip -9 -c > "$OUTD/u$i.txt.gz.tmp" && mv "$OUTD/u$i.txt.gz.tmp" "$OUTD/u$i.txt.gz"
    [ -f "$WORK/u${i}_codes.txt" ] && mv "$WORK/u${i}_codes.txt" "$OUTD/u${i}_codes.txt"
    rm -f "$WORK/u$i.txt" "$WORK/u$i.run" "$IN" "$WORK/u${i}_pre1b.txt"
    echo "u$i: done ($n groups, $s survive, $p of them rejected by the prefilter of Stage 1b, $e errors) $(date -u)" >> "$LOG"
  done < "$LIST"
}
k=1
while [ "$k" -le "$W" ]; do worker & sleep 3; k=$((k + 1)); done
wait
echo "q425: workers finished $(date -u)" >> "$LOG"
