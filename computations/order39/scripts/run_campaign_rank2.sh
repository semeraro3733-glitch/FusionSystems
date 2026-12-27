#!/bin/sh
# Stage 1a for all groups of rank 2 (17 599 groups), family after family
DIR=$(cd "$(dirname "$0")/.." && pwd)
for c in 8 3 7 4 6 5; do sh "$DIR/scripts/run_stage1a.sh" 2 $c ${W:-3}; done
echo "RANK2 STAGE1A DONE $(date -u)" >> "$DIR/logs/stage1a_done.txt"
