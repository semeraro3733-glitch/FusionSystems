#!/bin/sh
# The fibre products of Lemma 8 (pclass2/fibre.g) for a = 1, n = 2, in chunks of the numbers
# of the groups R of order 3^7 (392 .. 9310, the groups of p-class at most 2), one GAP process
# per chunk, niced; a chunk whose output ends with "# done" is skipped, so the run is resumable.
#   usage: sh pclass2/run_fibre.sh
DIR=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$DIR/pclass2/fibre"
a=392
while [ $a -le 9310 ]; do
  b=$((a + 499)); [ $b -gt 9310 ] && b=9310
  out="$DIR/pclass2/fibre/n2_$a.txt"; grp="$DIR/pclass2/fibre/n2_${a}_groups.txt"
  if ! tail -1 "$out" 2>/dev/null | grep -q "^# done"; then
    # (an unfinished chunk is continued by FB_Run, see FB_Resume in fibre.g)
    gap -q -b -o 3g -l ";$DIR/../gap" "$DIR/pclass2/fibre.g" \
        -c 'FB_Run( 2, "'"$out"'", "'"$grp"'", [ '"$a"', '"$b"' ] ); QUIT;' > "$DIR/pclass2/fibre/n2_$a.run" 2>&1 < /dev/null
  fi
  a=$((b + 1))
done
echo "fibre n = 2 done $(date -u)" >> "$DIR/pclass2/fibre/done.txt"
