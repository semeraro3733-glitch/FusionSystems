#!/bin/sh
# validation/known4_rev/run.sh: the second worker of the Stage 2 Borel loop of known.4, from the last Borel subgroup
# down (rev.g; 9 December 2026).  Resumable: it continues from logs/stage2_known.4_ckpt_rev.txt.  Its log is
# logs/stage2_known.4_rev.log; it ends with "MET i" when it reaches a Borel subgroup i of the forward checkpoint.
DIR=$(cd "$(dirname "$0")/../.." && pwd); cd "$DIR" || exit 1
W="$DIR/validation/known4_rev"
echo "# start $(date -u)" >> "$W/run.out"
timeout 604800 gap -q -b -o 6g -l ";$DIR/../../gap" scripts/stage1b2_batch.g "$W/rev.g" \
    -c "FS39_REV_LOG := \"$DIR/logs/stage2_known.4_rev.log\"; FS39_REV_CKPT := \"$DIR/logs/stage2_known.4_ckpt_rev.txt\"; SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage1b2Batch( \"known\", 0, [ 4 ], \"$W/pre1b.txt\" ); QUIT;" \
    >> "$W/run.out" 2>&1 < /dev/null
echo "# end $(date -u) (exit code $?)" >> "$W/run.out"
