#!/bin/sh
# the end of the second campaign with the cores which Stage 1a no longer needs:
# Stage 2 for r6c4 (two workers) beside Stage 1b for r3c6 (two workers), then
# Stage 2 for r3c6 (two workers, four when r6c4 is finished).
DIR=$(cd "$(dirname "$0")/.." && pwd)
sh "$DIR/scripts/run_stage2_par.sh" 2 6:4 &
sh "$DIR/scripts/run_stage1b_par.sh" 3 6 2
sh "$DIR/scripts/run_stage2_par.sh" 2 3:6 &
wait
sh "$DIR/scripts/run_stage2_par.sh" 4 6:4 3:6
echo "CAMPAIGN2 STAGE2 DONE $(date -u)" >> "$DIR/logs/stage2_done.txt"
