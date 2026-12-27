#!/bin/sh
# A second Stage 2 instance on a family whose Stage 2 already runs (in scripts/follow3.sh), taking the
# groups in the opposite order (REVERSE=1 of scripts/run_stage2_par.sh), so that the two meet in the
# middle (29 November 2026: r6c3 with two more workers once q9302 is done).
#   usage: sh scripts/stage2_reverse.sh rank:pclass [W]
DIR=$(cd "$(dirname "$0")/.." && pwd)
SPEC=$1; W=${2:-2}
REVERSE=1 sh "$DIR/scripts/run_stage2_par.sh" "$W" "$SPEC"
echo "$SPEC: reverse Stage 2 pass ($W workers) done $(date -u)" >> "$DIR/logs/stage2_done.txt"
