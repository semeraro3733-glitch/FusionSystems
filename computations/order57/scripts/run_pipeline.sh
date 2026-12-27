#!/bin/sh
# The whole pipeline (Stages 1a, 1b, 2) for the groups of order 5^N, with
# data and logs in FSDIR (default order57/validation/5_<N>); used for the
# validation runs on the orders 5^3, ..., 5^6.
#   usage: N=5 sh scripts/run_pipeline.sh [NPROC]
DIR=$(cd "$(dirname "$0")/.." && pwd)
NPROC=${1:-1}; P=5; N=${N:-5}
FSDIR=${FSDIR:-$DIR/validation/${P}_${N}}
export P N FSDIR
mkdir -p "$FSDIR/data" "$FSDIR/logs"
if [ ! -s "$FSDIR/data/stage1a.txt" ]; then
  sh "$DIR/scripts/run_stage1a.sh" "$NPROC" "$FSDIR/data/stage1a"
  cat "$FSDIR"/data/stage1a/part_*.txt | sort -t';' -k1 -n > "$FSDIR/data/stage1a.txt"
fi
sh "$DIR/scripts/run_stage1b.sh" "$NPROC"
MEM=${MEM:-3g} sh "$DIR/scripts/run_stage2_all.sh" "$NPROC"
echo "DONE" > "$FSDIR/logs/pipeline_done.txt"
