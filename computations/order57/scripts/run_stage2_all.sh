#!/bin/sh
# Stage 2 over the survivors of Stage 1b (data/stage1b.txt), NPROC groups at a
# time, each in its own GAP process (resumable: finished ids are skipped and
# an interrupted group continues after the last Borel subgroup in its
# checkpoint).  Afterwards data/stage2.txt is assembled from the results
# (scripts/assemble_stage2.py, which also reports missing groups).
#   usage: sh scripts/run_stage2_all.sh [NPROC] [id ...]     (P, N, FSDIR, MEM from the environment)
DIR=$(cd "$(dirname "$0")/.." && pwd)
NPROC=${1:-4}; [ $# -gt 0 ] && shift
FSDIR=${FSDIR:-$DIR}
if [ $# -gt 0 ]; then ids="$*"; else ids=$(awk -F';' '$2=="survive"{print $1}' "$FSDIR/data/stage1b.txt"); fi
echo $ids | tr ' ' '\n' | xargs -P "$NPROC" -n 1 sh "$DIR/scripts/run_stage2.sh"
python3 "$DIR/../order76/scripts/assemble_stage2.py" "$FSDIR"
