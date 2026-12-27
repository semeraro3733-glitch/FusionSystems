#!/bin/sh
# Stage 2 for the survivors of Stage 1b found so far (data/stage1b/part_*.txt)
# which have no result yet, NPROC groups at a time, each in its own GAP
# process with a time limit (three attempts of TMO/3, TMO/2 and TMO seconds
# with different seeds, see FS57_Seed in stage2.g; a group which exceeds them is
# listed in logs/stage2_timeout.txt and is left for a separate run; its
# checkpoint is kept).  Resumable.
#   usage: sh scripts/run_stage2_sweep.sh [NPROC]
DIR=$(cd "$(dirname "$0")/.." && pwd)
NPROC=${1:-1}; TMO=${TMO:-1800}; MEM=${MEM:-3g}
# logs/sweep_nproc (if present) overrides NPROC, e.g. while a group runs
# separately with more memory
[ -s "$(cd "$(dirname "$0")/.." && pwd)/logs/sweep_nproc" ] && NPROC=$(cat "$(cd "$(dirname "$0")/.." && pwd)/logs/sweep_nproc")
export DIR TMO MEM
mkdir -p "$DIR/logs" "$DIR/data/systems"
touch "$DIR/logs/stage2_timeout.txt"
ids=$(cat "$DIR"/data/stage1b/part_*.txt 2>/dev/null | awk -F';' '$2=="survive"{print $1}' | sort -nu)
for id in $ids; do
  [ -s "$DIR/logs/stage2_${id}_result.log" ] && continue
  grep -qx "$id" "$DIR/logs/stage2_timeout.txt" && continue
  echo $id
done | xargs -r -P "$NPROC" -I{} sh -c '
  id={}
  # up to three attempts with different seeds and growing time limits (an
  # interrupted run continues after the last Borel subgroup of its checkpoint)
  for a in 1 2 3; do
    case $a in 1) T=$((TMO / 3));; 2) T=$((TMO / 2));; 3) T=$TMO;; esac
    SEED=$a timeout -k 10 $T sh "$DIR/scripts/run_stage2.sh" $id
    [ -s "$DIR/logs/stage2_${id}_result.log" ] && break
    echo "$id attempt $a (seed $a, $T s) not finished $(date -u +%FT%TZ)" >> "$DIR/logs/stage2_attempts.txt"
  done
  [ -s "$DIR/logs/stage2_${id}_result.log" ] || echo $id >> "$DIR/logs/stage2_timeout.txt"
'
