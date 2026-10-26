#!/bin/sh
# Merges the results of the separate Stage 2 runs (scripts/run_stage2_separate.sh)
# into the pipeline's data: for each logs/stage2_<id>_result.log whose id has
# no line in data/stage2.txt yet, append the line, copy the log to
# logs/stage2_<id>.log and remove the id from data/stage2_skip.txt.
# Run by the pipeline loop at every iteration.
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR" || exit 1
for f in logs/stage2_*_result.log; do
  [ -s "$f" ] || continue
  id=$(basename "$f" _result.log | sed 's/stage2_//')
  grep -q "^$id;" data/stage2.txt && continue
  cat "$f" >> data/stage2.txt
  [ -f "logs/stage2_${id}_separate.log" ] && cp "logs/stage2_${id}_separate.log" "logs/stage2_$id.log"
  sed -i "/^$id\$/d" data/stage2_skip.txt
  echo "$(date '+%F %T') merged the separate Stage 2 result of $id: $(cut -d';' -f2 "$f") systems"
done
# ids in the skip list whose result is already in data/stage2.txt (detached
# pipeline processes write it themselves) leave the list
for id in $(grep -o '^[0-9]*' data/stage2_skip.txt 2>/dev/null); do
  grep -q "^$id;" data/stage2.txt && sed -i "/^$id\$/d" data/stage2_skip.txt && echo "$(date '+%F %T') $id has its Stage 2 result; removed from the skip list"
done
