#!/bin/sh
# Stage 2 for the survivors of Stage 1b of one family (or for the given indices), each
# group in its own GAP process with a memory limit MEM (default 4g) and a time limit
# TLIMIT in seconds (default 7200).  A group with logs/stage2_<label>_result.log is
# skipped; an interrupted group continues after the last Borel subgroup of its checkpoint.
#   usage: sh scripts/run_stage2.sh rank pclass [index ...]
DIR=$(cd "$(dirname "$0")/.." && pwd)
R=$1; C=$2; shift 2
MEM=${MEM:-4g}; TLIMIT=${TLIMIT:-7200}
FAM="r${R}c${C}"
mkdir -p "$DIR/data/systems" "$DIR/logs"
if [ $# -gt 0 ]; then IDS="$*"; else IDS=$(awk -F';' '$2=="survive" { print $1 }' "$DIR/data/stage1b/$FAM.txt"); fi
for i in $IDS; do
  L="$FAM.$i"
  [ -s "$DIR/logs/stage2_${L}_result.log" ] && continue
  timeout "$TLIMIT" gap -q -b -o $MEM -l ";$DIR/../../gap" "$DIR/scripts/stage2.g" \
      -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2( '"$R"', '"$C"', '"$i"' ); QUIT;' > "$DIR/logs/stage2_${L}.run" 2>&1 < /dev/null
  rc=$?
  if [ ! -s "$DIR/logs/stage2_${L}_result.log" ]; then
    echo "$L;rc=$rc;$(tail -n 1 "$DIR/logs/stage2_${L}.log" 2>/dev/null | cut -c1-120)" >> "$DIR/logs/stage2_unfinished.txt"
  fi
done
echo "$FAM: Stage 2 pass done $(date -u)" >> "$DIR/logs/stage2_done.txt"
