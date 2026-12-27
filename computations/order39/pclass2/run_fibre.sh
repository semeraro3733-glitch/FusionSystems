#!/bin/sh
# The fibre products of Lemma 8 (pclass2/fibre.g) for a = 1, n = 2, in chunks of the numbers
# of the groups R of order 3^7 (392 .. 9310, the groups of p-class at most 2), one GAP process
# per chunk.  W workers (default 1) take the chunks which are not finished; a chunk being worked
# on has a lock directory pclass2/fibre/lock_n2_<a> holding the pid of its GAP process (a lock
# whose process is gone is removed).  A chunk whose output ends with "# done" is skipped, and an
# unfinished chunk is continued (FB_Resume in fibre.g), so the run is resumable.  When all chunks
# are finished, "fibre n = 2 done" is appended to pclass2/fibre/done.txt.
#   usage: W=4 sh pclass2/run_fibre.sh
DIR=$(cd "$(dirname "$0")/.." && pwd)
W=${W:-1}
mkdir -p "$DIR/pclass2/fibre"
chunk_done() { tail -1 "$DIR/pclass2/fibre/n2_$1.txt" 2>/dev/null | grep -q "^# done"; }
all_done() {
  a=392
  while [ $a -le 9310 ]; do
    chunk_done $a || return 1
    a=$((a + 500))
  done
  return 0
}
worker() {
  a=392
  while [ $a -le 9310 ]; do
    b=$((a + 499)); [ $b -gt 9310 ] && b=9310
    L="$DIR/pclass2/fibre/lock_n2_$a"
    if ! chunk_done $a; then
      if [ -f "$L/pid" ] && ! kill -0 "$(cat "$L/pid")" 2>/dev/null; then rm -rf "$L"; fi
      if mkdir "$L" 2>/dev/null; then
        out="$DIR/pclass2/fibre/n2_$a.txt"; grp="$DIR/pclass2/fibre/n2_${a}_groups.txt"
        gap -q -b -o 3g -l ";$DIR/../../gap" "$DIR/pclass2/fibre.g" \
            -c 'FB_Run( 2, "'"$out"'", "'"$grp"'", [ '"$a"', '"$b"' ] ); QUIT;' > "$DIR/pclass2/fibre/n2_$a.run" 2>&1 < /dev/null &
        echo $! > "$L/pid"
        wait $!
        rm -rf "$L"
      fi
    fi
    a=$((b + 1))
  done
}
pass=0
while ! all_done && [ $pass -lt 3 ]; do
  k=1
  while [ $k -le $W ]; do worker & k=$((k + 1)); sleep 2; done
  wait
  pass=$((pass + 1))
done
all_done && echo "fibre n = 2 done $(date -u)" >> "$DIR/pclass2/fibre/done.txt"
