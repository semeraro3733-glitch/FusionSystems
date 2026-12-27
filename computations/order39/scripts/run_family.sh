#!/bin/sh
# Stage 1a (W processes, with the watchdog), Stage 1b and Stage 2 (in parallel) for one
# family whose group file data/groups/r<rank>c<pclass>.txt exists.  Each stage is
# resumable, so the script can simply be started again after an interruption.
#   usage: sh scripts/run_family.sh rank pclass [W]
DIR=$(cd "$(dirname "$0")/.." && pwd)
R=$1; C=$2; W=${3:-3}; FAM="r${R}c${C}"
echo "$FAM: start $(date -u)" >> "$DIR/logs/family_runs.txt"
[ -f "$DIR/data/stage1a/$FAM.txt" ] || sh "$DIR/scripts/run_stage1a_wd.sh" "$R" "$C" "$W"
sh "$DIR/scripts/run_stage1b_par.sh" "$R" "$C" "$W"
sh "$DIR/scripts/run_stage2_par.sh" "$W" "$R:$C"
echo "$FAM: done $(date -u)" >> "$DIR/logs/family_runs.txt"
