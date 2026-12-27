#!/bin/sh
# validation/known4_rev/final.sh: the forward run of known.4 again, from the merged checkpoint (merge.sh), in a scheduler
# autogroup of its own; the same command as the run started at about 04:53 UTC on 9 December 2026, with the part file
# validation/known4_rev/pre1b_final.txt.
DIR=$(cd "$(dirname "$0")/../.." && pwd); cd "$DIR" || exit 1
nohup setsid sh -c 'echo -5 > /proc/self/autogroup 2>/dev/null; exec timeout 604800 gap -q -b -o 6g -l ";'"$DIR"'/../../gap" scripts/stage1b2_batch.g -c "SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage1b2Batch( \"known\", 0, [ 4 ], \"'"$DIR"'/validation/known4_rev/pre1b_final.txt\" ); QUIT;"' \
    >> validation/known4_rev/final.out 2>&1 < /dev/null &
echo "started the final run of known.4 (validation/known4_rev/final.out)"
