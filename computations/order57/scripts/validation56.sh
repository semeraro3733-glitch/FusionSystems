#!/bin/sh
# Stage 2 of the validation run on the groups of order 5^6 (Stages 1a and 1b
# done by run_pipeline.sh): first the 15 groups on which Parker and Semeraro
# have fusion systems, then the other survivors of Stage 1b.  Resumable.
DIR=$(cd "$(dirname "$0")/.." && pwd)
P=5; N=6; FSDIR="$DIR/validation/5_6"; MEM=${MEM:-3g}
export P N FSDIR MEM
sh "$DIR/scripts/run_stage2_all.sh" 1 240 276 609 616 630 631 632 633 634 636 639 640 641 642 643 > /dev/null
echo "PS groups done $(date -u +%FT%TZ)" > "$FSDIR/logs/ps_groups_done.txt"
sh "$DIR/scripts/run_stage2_all.sh" 1
echo "DONE" > "$FSDIR/logs/pipeline_done.txt"
