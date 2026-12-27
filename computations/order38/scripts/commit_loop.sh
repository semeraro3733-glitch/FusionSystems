#!/bin/sh
# Every INTERVAL seconds (default 30 minutes): archive the complete Stage 1a
# blocks, copy the live data files (complete lines only) to data/snapshot/
# and commit and push them, so that a reclaimed container loses at most
# INTERVAL of work even during a long pipeline round (the pipeline loop
# itself commits only at the end of a round).
#   usage: nohup sh scripts/commit_loop.sh [INTERVAL] >> logs/commit_loop.log 2>&1 &
INTERVAL=${1:-1800}
DIR=$(cd "$(dirname "$0")/.." && pwd)
while true; do
  cd "$DIR" || exit 1
  python3 -I scripts/archive_stage1a.py > /dev/null 2>&1
  for f in stage1a_survivors.txt stage1b.txt stage1b_survivors.txt stage2.txt stage2_skip.txt; do
    [ -f "data/$f" ] && python3 -I -c '
import sys
src, dst = sys.argv[1], sys.argv[2]
data = open(src).read()
if data and not data.endswith("\n"):
    data = data[: data.rfind("\n") + 1]
open(dst, "w").write(data)' "data/$f" "data/snapshot/$f"
  done
  # also the checkpoints of the separate Stage 2 runs (scripts/stage2_ckpt.g;
  # an unfinished last block in the copy is ignored when read)
  mkdir -p data/snapshot/ckpt
  for f in logs/stage2_*_ckpt.txt; do [ -f "$f" ] && cp "$f" data/snapshot/ckpt/; done
  cd "$DIR/.." && git add order38/data/archive order38/data/snapshot > /dev/null 2>&1
  if ! git diff --cached --quiet; then
    git -c user.name="Claude" -c user.email="noreply@anthropic.com" commit -q -m "order38: data snapshot ($(grep -c '' order38/data/snapshot/stage1b.txt) through Stage 1b, $(grep -c '' order38/data/snapshot/stage2.txt) Stage 2 results, $(ls order38/data/archive | wc -l) archived Stage 1a blocks)

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01FNGzsZYJvShTj5Z4BBe7kY" > /dev/null 2>&1 && echo "$(date '+%F %T') committed"
  fi
  # push every unpushed commit (also those of a round whose push failed)
  if [ -n "$(git log --oneline origin/claude/magma-fusion-systems-fast-5tza3s..HEAD 2>/dev/null)" ]; then
    git push -q -u origin claude/magma-fusion-systems-fast-5tza3s > /dev/null 2>&1 && echo "$(date '+%F %T') pushed" || echo "$(date '+%F %T') push failed"
  fi
  sleep "$INTERVAL"
done
