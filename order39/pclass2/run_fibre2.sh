#!/bin/sh
# The fibre products of Lemma 8 (pclass2/fibre.g), a = 1, n = 3 .. 6, after the run for n = 2
# (pclass2/run_fibre.sh): R runs through the groups of order 3^(9-n) of p-class at most 2, in
# chunks of 100 library numbers; resumable like run_fibre.sh.
#   usage: sh pclass2/run_fibre2.sh
DIR=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$DIR/pclass2/fibre"
while ! grep -q "fibre n = 2 done" "$DIR/pclass2/fibre/done.txt" 2>/dev/null; do sleep 300; done
for n in 3 4 5 6; do
  grep -q "fibre n = $n done" "$DIR/pclass2/fibre/done.txt" 2>/dev/null && continue
  N=$(gap -q -b -c "Print( NrSmallGroups( 3^( 9 - $n ) ), \"\\n\" ); QUIT;" < /dev/null | tr -d '\r')
  a=1
  while [ $a -le $N ]; do
    b=$((a + 99)); [ $b -gt $N ] && b=$N
    out="$DIR/pclass2/fibre/n${n}_$a.txt"; grp="$DIR/pclass2/fibre/n${n}_${a}_groups.txt"
    if ! tail -1 "$out" 2>/dev/null | grep -q "^# done"; then
      # (an unfinished chunk is continued by FB_Run, see FB_Resume in fibre.g)
      gap -q -b -o 3g -l ";$DIR/../gap" "$DIR/pclass2/fibre.g" \
          -c 'FB_Run( '"$n"', "'"$out"'", "'"$grp"'", [ '"$a"', '"$b"' ] ); QUIT;' > "$DIR/pclass2/fibre/n${n}_$a.run" 2>&1 < /dev/null
    fi
    a=$((b + 1))
  done
  echo "fibre n = $n done $(date -u)" >> "$DIR/pclass2/fibre/done.txt"
done
