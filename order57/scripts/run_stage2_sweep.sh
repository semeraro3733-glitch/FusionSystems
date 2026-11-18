#!/bin/sh
# Stage 2 for the survivors of Stage 1b found so far (data/stage1b/part_*.txt)
# which have no result yet, NPROC groups at a time, each in its own GAP
# process with a time limit of TMO seconds (a group which exceeds it is
# listed in logs/stage2_timeout.txt and is left for a separate run; its
# checkpoint is kept).  Resumable.
#   usage: sh scripts/run_stage2_sweep.sh [NPROC]
DIR=$(cd "$(dirname "$0")/.." && pwd)
NPROC=${1:-1}; TMO=${TMO:-1800}; MEM=${MEM:-3g}
export DIR TMO MEM
mkdir -p "$DIR/logs" "$DIR/data/systems"
touch "$DIR/logs/stage2_timeout.txt"
ids=$(cat "$DIR"/data/stage1b/part_*.txt 2>/dev/null | awk -F';' '$2=="survive"{print $1}' | sort -n)
for id in $ids; do
  [ -s "$DIR/logs/stage2_${id}_result.log" ] && continue
  grep -qx "$id" "$DIR/logs/stage2_timeout.txt" && continue
  echo $id
done | xargs -r -P "$NPROC" -I{} sh -c '
  id={}
  timeout -k 10 $TMO sh "$DIR/scripts/run_stage2.sh" $id
  [ -s "$DIR/logs/stage2_${id}_result.log" ] || echo $id >> "$DIR/logs/stage2_timeout.txt"
'
