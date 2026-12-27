#!/bin/sh
# c9e5list2.sh CACHEDIR NAME... (14 December 2026, 10:56 UTC): as c9e5list.sh, but with C9E5FILE :=
# scripts/c9e5_orbits.g, which replaces FS39_C9E5CandidatesG6 of scripts/c9e5.g (W6-orbits of lines and hyperplanes,
# hyperplane stabilizers by duality, W6-conjugacy test in the permutation action on the vectors; notes.md, "Class 3").
# The codes are looked up in t6u145.out, t6classes.out and t6u142.out (#CODE lines), or given as NAME:CODE.
# Same output files as c9e5list.sh (c9e5s2_<name>.out, stage2c_<name>.log, a line in c9e5s2_runs.txt, now with the
# suffix "[orbits]"); a group with "#P DONE" in its output is skipped.
DIR=$(cd "$(dirname "$0")/../.." && pwd)
V=validation/p9_29515
CD=$1; shift
cd "$DIR" || exit 1
mkdir -p "$CD"
for arg in "$@"; do
  name=${arg%%:*}
  [ -f "$V/c9e5s2_$name.out" ] && grep -q "^#P DONE" "$V/c9e5s2_$name.out" && continue
  if [ "$name" != "$arg" ]; then code=${arg#*:}; else
    code=$(cat "$V/t6u145.out" "$V/t6classes.out" "$V/t6u142.out" 2>/dev/null | grep "^#CODE $name " | head -1 | cut -d' ' -f3); fi
  [ -n "$code" ] || { echo "$name $(date -u +%d.%H:%M) no code in t6u145.out, t6classes.out or t6u142.out [orbits]" >> "$V/c9e5s2_runs.txt"; continue; }
  t0=$(date +%s)
  timeout 43200 gap -q -b -o 5g -l ";$DIR/../../gap" \
      -c "FS39_C9E5CacheDir := \"$DIR/$CD\"; C9E5FILE := \"$DIR/scripts/c9e5_orbits.g\"; CODE := $code; NAME := \"$name\"; LOGFILE := \"$DIR/$V/stage2c_$name.log\";" \
      "$V/stage2_c9e5.g" > "$V/c9e5s2_$name.out" 2>&1 < /dev/null
  echo "$name $(date -u +%d.%H:%M) $(( $(date +%s) - t0 )) s: $(grep "^#P $name: " "$V/c9e5s2_$name.out" | head -1) [orbits]" >> "$V/c9e5s2_runs.txt"
done
