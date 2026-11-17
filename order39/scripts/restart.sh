#!/bin/sh
# Restart the runners of the second campaign if they are not running (after a restart of the
# machine); everything they do is resumable.
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
if ! pgrep -f 'sh scripts/campaign3.sh' > /dev/null; then
  if ! grep -q "queue finished" logs/campaign3.log 2>/dev/null; then
    nohup sh scripts/campaign3.sh >> logs/campaign3.out 2>&1 &
    echo "restarted campaign3"
  fi
fi
if ! pgrep -f 'sh scripts/follow3.sh' > /dev/null; then
  nohup sh scripts/follow3.sh >> logs/follow3.out 2>&1 &
  echo "restarted follow3"
fi
# Stage 2 of r6c4.8 (first campaign), until it has a result
if [ ! -s logs/stage2_r6c4.8_result.log ] && ! pgrep -f 'FS39_RunStage2\( 6, 4, 8 \)' > /dev/null; then
  MEM=7g TLIMIT=172800 nohup sh scripts/run_stage2.sh 6 4 8 > /dev/null 2>&1 &
  echo "restarted Stage 2 of r6c4.8"
fi
