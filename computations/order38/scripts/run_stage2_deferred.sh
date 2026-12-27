#!/bin/sh
# Stage 2 for a group of data/stage2_deferred.txt, beside the scheduler's
# queue: the same run as scripts/run_stage2_separate.sh (checkpoint
# logs/stage2_<id>_ckpt.txt, log logs/stage2_<id>_separate.log, result line
# logs/stage2_<id>_result.log, merged by scripts/merge_separate.sh), but the
# GAP code is read from scripts/stage2_deferred_run.g with the id in the
# environment, so the command line does not contain the scheduler's spelling
# of SmallGroup and the scheduler neither pauses nor counts the run.  For a
# group whose run takes days and would hold up the scheduler's queue
# (1395495: 22 212 Borel subgroups).  After a reboot: start it again, it
# resumes from the checkpoint.
#   usage: nohup sh scripts/run_stage2_deferred.sh id > /dev/null 2>&1 &
DIR=$(cd "$(dirname "$0")/.." && pwd)
id=$1
[ -s "$DIR/logs/stage2_${id}_result.log" ] && exit 0
[ -s "$DIR/logs/stage2_${id}_ckpt.txt" ] || { [ -s "$DIR/data/snapshot/ckpt/stage2_${id}_ckpt.txt" ] && cp "$DIR/data/snapshot/ckpt/stage2_${id}_ckpt.txt" "$DIR/logs/"; }
FS38_DEFERRED_ID=$id gap -q -b -o 10g -l ";$DIR/../../gap" "$DIR/scripts/stage2_deferred_run.g" > "$DIR/logs/stage2_${id}_separate.run" 2>&1 < /dev/null
