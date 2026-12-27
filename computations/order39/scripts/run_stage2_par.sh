#!/bin/sh
# Stage 2 for the survivors of Stage 1b of the given families in W parallel workers
# (run_stage2.sh is sequential): the groups without logs/stage2_<label>_result.log are
# dealt out to the workers, each group in its own GAP process as in run_stage2.sh.
#   usage: sh scripts/run_stage2_par.sh W rank:pclass [rank:pclass ...]     (MEM default 3g, TLIMIT default 7200)
#          (a family given by its name: name:0, e.g. q9302:0; REVERSE=1 takes the groups in the opposite order)
DIR=$(cd "$(dirname "$0")/.." && pwd)
W=$1; shift
MEM=${MEM:-3g}; TLIMIT=${TLIMIT:-7200}
mkdir -p "$DIR/data/systems" "$DIR/logs"
TASKS=$(mktemp)
for x in "$@"; do
  R=${x%:*}; C=${x#*:}
  case "$R" in *[!0-9]*) FAM="$R" ;; *) FAM="r${R}c${C}" ;; esac
  for i in $(awk -F';' '$2=="survive" { print $1 }' "$DIR/data/stage1b/$FAM.txt"); do
    [ -s "$DIR/logs/stage2_${FAM}.${i}_result.log" ] || echo "$R $C $i" >> "$TASKS"
  done
done
# REVERSE=1: the groups in the opposite order, for a second instance next to a running one on the
# same family (the two meet in the middle; a group already done is skipped; 29 November 2026)
if [ "${REVERSE:-0}" = 1 ]; then tac "$TASKS" > "$TASKS.r" && mv "$TASKS.r" "$TASKS"; fi
worker() {
  k=$1
  awk -v k="$k" -v w="$W" '(NR % w) + 1 == k' "$TASKS" | while read R C i; do
    case "$R" in *[!0-9]*) L="$R.$i"; RG="\"$R\"" ;; *) L="r${R}c${C}.$i"; RG="$R" ;; esac
    [ -s "$DIR/logs/stage2_${L}_result.log" ] && continue
    timeout "$TLIMIT" gap -q -b -o $MEM -l ";$DIR/../../gap" "$DIR/scripts/stage2.g" \
        -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2( '"$RG"', '"$C"', '"$i"' ); QUIT;' > "$DIR/logs/stage2_${L}.run" 2>&1 < /dev/null
    rc=$?
    if [ ! -s "$DIR/logs/stage2_${L}_result.log" ]; then
      echo "$L;rc=$rc;$(tail -n 1 "$DIR/logs/stage2_${L}.log" 2>/dev/null | cut -c1-120)" >> "$DIR/logs/stage2_unfinished.txt"
    fi
  done
}
for k in $(seq 1 "$W"); do worker "$k" & done
wait
rm -f "$TASKS"
echo "$*: Stage 2 pass (parallel, $W workers) done $(date -u)" >> "$DIR/logs/stage2_done.txt"
