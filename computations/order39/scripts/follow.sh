#!/bin/sh
# Stage 1b and Stage 2 for the given families (arguments "rank:pclass"), each as soon
# as its Stage 1a result data/stage1a/r<rank>c<pclass>.txt exists.
#   usage: sh scripts/follow.sh 2:8 2:7 2:4 ...      (MEM, TLIMIT as in run_stage2.sh)
DIR=$(cd "$(dirname "$0")/.." && pwd)
for x in "$@"; do
  R=${x%:*}; C=${x#*:}; FAM="r${R}c${C}"
  while [ ! -f "$DIR/data/stage1a/$FAM.txt" ]; do sleep 30; done
  sh "$DIR/scripts/run_stage1b.sh" $R $C
  sh "$DIR/scripts/run_stage2.sh" $R $C
done
echo "FOLLOW DONE ($*) $(date -u)" >> "$DIR/logs/follow_done.txt"
