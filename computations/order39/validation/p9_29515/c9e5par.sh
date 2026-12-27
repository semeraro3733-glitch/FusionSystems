#!/bin/sh
# (14 December 2026) Parallel form of c9e5all.sh for the groups of t6classes.out after the first.  It waits until
# the store c9e5_cache has a file (the candidates in G6, written by the run for the first group, p9.29515, as soon
# as they are computed and before their lift through R), then runs Stage 2 with FS39_USE_C9E5 := true
# (stage2_c9e5.g) for the other groups, P at a time (default 2), each group under a lock directory
# c9e5par_locks/<name>.  A group with "#P DONE" in its output is skipped.  Same output files as c9e5all.sh:
# c9e5s2_<name>.out, stage2c_<name>.log, one line per group in c9e5s2_runs.txt.
#   run: nohup setsid sh validation/p9_29515/c9e5par.sh [P] > /dev/null 2>&1 &
DIR=$(cd "$(dirname "$0")/../.." && pwd)
V=validation/p9_29515
P=${1:-2}
cd "$DIR" || exit 1
mkdir -p "$V/c9e5par_locks"
until ls "$V"/c9e5_cache/*.g > /dev/null 2>&1; do sleep 60; done
worker() {
  grep "^#CODE" "$V/t6classes.out" | tail -n +2 | while read -r tag name code; do
    [ -f "$V/c9e5s2_$name.out" ] && grep -q "^#P DONE" "$V/c9e5s2_$name.out" && continue
    mkdir "$V/c9e5par_locks/$name" 2>/dev/null || continue
    t0=$(date +%s)
    timeout 43200 gap -q -b -o 5g -l ";$DIR/../../gap" -c "CODE := $code; NAME := \"$name\"; LOGFILE := \"$DIR/$V/stage2c_$name.log\";" \
        "$V/stage2_c9e5.g" > "$V/c9e5s2_$name.out" 2>&1 < /dev/null
    echo "$name $(date -u +%d.%H:%M) $(( $(date +%s) - t0 )) s: $(grep '^#P p9' "$V/c9e5s2_$name.out" | head -1)" >> "$V/c9e5s2_runs.txt"
  done
}
k=1
while [ "$k" -le "$P" ]; do
  worker &
  k=$((k + 1))
done
wait
