#!/bin/sh
# Runner for the units of the reduced descendants of 3^6#122 (r3c3_122/notes.md; 1 December 2026).
#   usage: sh r3c3_122/run122.sh W [UNITLIST]      (UNITLIST: a file with one unit number per line, in the order to be
#          taken; default: 1216 down to 1).  Results: data/stage1a/q122/u<i>.txt.gz (lines i;c;<Stage 1a/T122>;ms) and
#          data/stage1a/q122/u<i>_codes.txt (i;c;code;movers of the survivors).  Stage 1a runs without the radical-chain
#          test (FS39_USE_RADICAL_CHAINS := false; same lines, half the time on these groups).
DIR=$(cd "$(dirname "$0")/.." && pwd)
W=${1:-2}; LIST=${2:-}
WORK="$DIR/work/q122"; OUTD="$DIR/data/stage1a/q122"; LOG="$DIR/logs/units_q122.log"
mkdir -p "$WORK/locks" "$OUTD" "$DIR/logs"
[ -n "$LIST" ] || { LIST="$WORK/units_default.txt"; seq 1216 -1 1 > "$LIST"; }
worker() {
  while read -r i; do
    [ -f "$OUTD/u$i.txt.gz" ] && continue
    mkdir "$WORK/locks/u$i" 2>/dev/null || continue
    cd "$DIR"
    gap -q -b -o 3g -l ";$DIR/../../gap" "$DIR/scripts/unit1a.g" "$DIR/r3c3_122/unit122.g" \
        -c 'FS39_USE_RADICAL_CHAINS := false; FS39_Run122Unit( '"$i"', "'"$WORK/u$i.txt"'", "'"$WORK/u${i}_codes.txt"'" ); QUIT;' \
        >> "$WORK/u$i.run" 2>&1 < /dev/null
    n=$(cut -d';' -f2 "$WORK/u$i.txt" 2>/dev/null | sort -u | wc -l)
    if grep -q "^Error" "$WORK/u$i.run"; then echo "u$i: GAP error, see $WORK/u$i.run $(date -u)" >> "$LOG"; continue; fi
    sort -t';' -k2,2n -u "$WORK/u$i.txt" | gzip -9 -c > "$OUTD/u$i.txt.gz.tmp" && mv "$OUTD/u$i.txt.gz.tmp" "$OUTD/u$i.txt.gz"
    [ -f "$WORK/u${i}_codes.txt" ] && mv "$WORK/u${i}_codes.txt" "$OUTD/u${i}_codes.txt"
    s=$(grep -c ';survive;' "$WORK/u$i.txt"); t=$(grep -c 'T122' "$WORK/u$i.txt")
    rm -f "$WORK/u$i.txt" "$WORK/u$i.run"
    echo "u$i: done ($n groups, $s survive, $t rejected by T122) $(date -u)" >> "$LOG"
    # Stage 2 of the survivors (r3c3_122/stage2_122.g), one GAP process per unit, at most 6 hours
    if [ -s "$OUTD/u${i}_codes.txt" ]; then
      mkdir -p "$DIR/data/stage2/q122"
      timeout 21600 gap -q -b -o 6g -l ";$DIR/../../gap" "$DIR/scripts/stage2.g" "$DIR/r3c3_122/stage2_122.g" \
          -c 'FS39_Run122Stage2( '"$i"', "'"$OUTD/u${i}_codes.txt"'", "'"$DIR/data/stage2/q122/u$i.txt"'" ); QUIT;' \
          > "$WORK/u${i}_s2.run" 2>&1 < /dev/null
      rc=$?
      n2=$(wc -l < "$DIR/data/stage2/q122/u$i.txt" 2>/dev/null || echo 0); ns=$(wc -l < "$OUTD/u${i}_codes.txt")
      k2=$(awk -F';' '$2 != "0" || /INCOMPLETE/' "$DIR/data/stage2/q122/u$i.txt" 2>/dev/null | wc -l)
      echo "u$i: Stage 2 $n2 of $ns (rc=$rc), $k2 with systems or INCOMPLETE $(date -u)" >> "$LOG"
      [ "$rc" = 0 ] && [ "$n2" -ge "$ns" ] && rm -f "$WORK/u${i}_s2.run"
    fi
  done < "$LIST"
}
for k in $(seq 1 "$W"); do worker & sleep 3; done
wait
echo "q122: workers finished $(date -u)" >> "$LOG"
