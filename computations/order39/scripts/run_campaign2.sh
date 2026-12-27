#!/bin/sh
# after the rank 2 campaign: Stage 1a for the small families and for rank 3, p-class 6
DIR=$(cd "$(dirname "$0")/.." && pwd)
while ! grep -q "RANK2 STAGE1A DONE" "$DIR/logs/stage1a_done.txt" 2>/dev/null; do sleep 30; done
for x in "1 9" "9 1" "8 2" "3 7" "4 6" "5 5" "6 4" "3 6"; do sh "$DIR/scripts/run_stage1a_wd.sh" $x ${W:-3}; done
echo "CAMPAIGN2 STAGE1A DONE $(date -u)" >> "$DIR/logs/stage1a_done.txt"
