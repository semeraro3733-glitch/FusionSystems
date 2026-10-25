#!/bin/sh
# Starts the main Stage 1a sweep (library numbers 1..1350000) as soon as the
# four tail processes (1350001..1396077) have written DONE.
DIR=$(cd "$(dirname "$0")/.." && pwd)
until [ "$(grep -l DONE "$DIR"/data/stage1a/progress_t*.txt 2>/dev/null | wc -l)" -eq 4 ]; do sleep 120; done
cd "$DIR" && MEM=4g sh scripts/run_stage1a.sh 4 1350000
