#!/bin/sh
# The whole pipeline (Stages 1a, 1b, 2) for the groups of order P^N, with
# data and logs in FSDIR (default order76/validation/<P>_<N>); used for the
# validation runs on smaller orders (e.g. P=7 N=5).
#   usage: P=7 N=5 sh scripts/run_pipeline.sh [NPROC]
DIR=$(cd "$(dirname "$0")/.." && pwd)
NPROC=${1:-1}; P=${P:-7}; N=${N:-5}
FSDIR=${FSDIR:-$DIR/validation/${P}_${N}}
export P N FSDIR
mkdir -p "$FSDIR/data" "$FSDIR/logs"
[ -s "$FSDIR/data/stage1a.txt" ] || sh "$DIR/scripts/run_stage1a.sh" "$NPROC"
sh "$DIR/scripts/run_stage1b.sh" "$NPROC"
sh "$DIR/scripts/run_stage2_all.sh" "$NPROC"
echo "DONE" > "$FSDIR/logs/pipeline_done.txt"
