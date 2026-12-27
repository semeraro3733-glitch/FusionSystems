#!/bin/sh
# c9e5list.sh CACHEDIR NAME... (14 December 2026): Stage 2 with FS39_USE_C9E5 := true (stage2_c9e5.g) for the named
# groups, one after the other, with the candidate store FS39_C9E5CacheDir := CACHEDIR (relative to order39).  The
# codes are the #CODE lines of t6u145.out (built from validation/c3gen/res9x_2187_9109.txt; p9.89873 checked against
# helper A's code).  Same output files as c9e5all.sh: c9e5s2_<name>.out, stage2c_<name>.log, one line per group in
# c9e5s2_runs.txt.  A group with "#P DONE" in its output is skipped.  For the u145 groups (T6 classes 2 and 3 of
# t6u145.out), whose T6 is not conjugate to that of p9.29515, so that the first group of each class computes the
# candidates in G6 and the others take them from CACHEDIR.
# (14 December, 07:00 UTC) A name not in t6u145.out is looked up in t6classes.out (class 1: p9.29515, 29516,
# 106293-106298), so that the groups of class 1 can be run from the store c9e5_cache in the same way.
# (14 December, 07:40 UTC) An argument NAME:CODE gives the pc code directly (for groups in neither file, e.g. p3
# groups): c9e5list.sh CACHEDIR p3.6450:<code> ...  A group whose T6 is conjugate to a stored T6 takes the stored
# candidates in G6; otherwise its run computes them and adds a file to CACHEDIR, which the later groups then find.
#   run: nohup setsid sh validation/p9_29515/c9e5list.sh validation/p9_29515/c9e5_cache_u145 p9.89873 p9.89819 ... &
DIR=$(cd "$(dirname "$0")/../.." && pwd)
V=validation/p9_29515
CD=$1; shift
cd "$DIR" || exit 1
mkdir -p "$CD"
for arg in "$@"; do
  name=${arg%%:*}
  [ -f "$V/c9e5s2_$name.out" ] && grep -q "^#P DONE" "$V/c9e5s2_$name.out" && continue
  if [ "$name" != "$arg" ]; then code=${arg#*:}; else
    code=$(cat "$V/t6u145.out" "$V/t6classes.out" 2>/dev/null | grep "^#CODE $name " | head -1 | cut -d' ' -f3); fi
  [ -n "$code" ] || { echo "$name $(date -u +%d.%H:%M) no code in t6u145.out or t6classes.out" >> "$V/c9e5s2_runs.txt"; continue; }
  t0=$(date +%s)
  timeout 43200 gap -q -b -o 5g -l ";$DIR/../../gap" \
      -c "FS39_C9E5CacheDir := \"$DIR/$CD\"; CODE := $code; NAME := \"$name\"; LOGFILE := \"$DIR/$V/stage2c_$name.log\";" \
      "$V/stage2_c9e5.g" > "$V/c9e5s2_$name.out" 2>&1 < /dev/null
  echo "$name $(date -u +%d.%H:%M) $(( $(date +%s) - t0 )) s: $(grep "^#P $name: " "$V/c9e5s2_$name.out" | head -1)" >> "$V/c9e5s2_runs.txt"
done
