#!/bin/sh
# Periodic Stage 1b / Stage 2 rounds on the new Stage 1a survivors while the
# sweep runs: every INTERVAL seconds (default 2 h), if analyze.py lists more
# Stage 1a survivors than Stage 1b has processed, run Stage 1b, analyze1b.py
# and Stage 2 (which skip the groups already done), then refresh the tables.
#   usage: nohup sh scripts/run_pipeline_loop.sh [INTERVAL] >> logs/pipeline_loop.log 2>&1 &
# (run a single copy: two copies share the data files and the logs)
INTERVAL=${1:-7200}
DIR=$(cd "$(dirname "$0")/.." && pwd)
GAP="gap -q -b -l ;$DIR/../gap"
# the live data files are untracked; data/snapshot/ holds the copies committed
# by this loop (after a loss of the container they are restored from there)
mkdir -p "$DIR/data/snapshot"
for f in stage1a_survivors.txt stage1b.txt stage1b_survivors.txt stage2.txt; do
  [ -s "$DIR/data/$f" ] || { [ -s "$DIR/data/snapshot/$f" ] && cp "$DIR/data/snapshot/$f" "$DIR/data/$f"; }
  touch "$DIR/data/$f"
done
touch "$DIR/data/stage2_skip.txt"
while true; do
  cd "$DIR" || exit 1
  python3 -I scripts/analyze.py > /dev/null 2>&1
  n1a=$(grep -c "" data/stage1a_survivors.txt)
  n1b=$(grep -c "" data/stage1b.txt)
  # Stage 1b survivors without a Stage 2 result (and not in the skip list)
  pend=$(awk -F';' 'NR==FNR{a[$1];next} !($1 in a){print $1}' data/stage2.txt data/stage1b_survivors.txt | grep -vxF -f data/stage2_skip.txt | grep -c "")
  if [ "$n1a" -gt "$n1b" ] || [ "$pend" -gt 0 ]; then
    echo "$(date '+%F %T') round: $n1a Stage 1a survivors, $n1b through Stage 1b, $pend groups pending in Stage 2"
    # Stage 1b in two parallel processes (ids even / odd); a dense band of
    # survivors produces them faster than one process handles them
    timeout 36000 $GAP -o 6g -c 'Read("'"$DIR"'/scripts/run_stage1b.g"); FS38_RunStage1bAll( [ 0, 2 ] ); QUIT;' > logs/pipeline_stage1b.log 2>&1 &
    timeout 36000 $GAP -o 6g -c 'Read("'"$DIR"'/scripts/run_stage1b.g"); FS38_RunStage1bAll( [ 1, 2 ] ); QUIT;' > logs/pipeline_stage1b_1.log 2>&1 &
    wait
    python3 -I scripts/analyze1b.py > /dev/null 2>&1
    # Stage 2 in batches of six groups per GAP process (a long-lived process
    # was observed to slow down considerably), until a batch adds nothing.
    # The groups in data/stage2_skip.txt (one id per line) are left to
    # separate runs (scripts/run_stage2_separate.sh); a batch running longer
    # than STAGE2_BATCH_LIMIT seconds is stopped and the group it was working
    # on is moved to the skip list and started as a separate run.
    : > logs/pipeline_stage2.log
    before=-1; after=$(grep -c '' data/stage2.txt); deferred=0
    while [ "$after" != "$before" ] || [ "$deferred" = 1 ]; do
      before=$after; deferred=0
      SKIP=$(grep -o '^[0-9]*' data/stage2_skip.txt 2>/dev/null | tr '\n' ',' | sed 's/,$//')
      t0=$(date +%s)
      timeout ${STAGE2_BATCH_LIMIT:-7200} $GAP -o 12g -c 'Read("'"$DIR"'/scripts/run_stage2.g"); FS38_RunStage2All( 10^9, [ '"$SKIP"' ], 6 ); QUIT;' >> logs/pipeline_stage2.log 2>&1
      if [ $? = 124 ]; then
        # the group being worked on: the newest Stage 2 log without DONE
        cur=$(ls -t logs/stage2_[0-9]*.log 2>/dev/null | grep -v "_separate\|_aborted\|_result\|_gap416" | while read f; do grep -q DONE "$f" || { echo "$f"; break; }; done)
        id=$(basename "$cur" .log | sed 's/stage2_//')
        if [ -n "$id" ] && [ $(stat -c %Y "$cur") -ge $t0 ]; then
          echo "$id" >> data/stage2_skip.txt
          mv "$cur" "logs/stage2_${id}_pipeline_aborted.log"
          nohup sh scripts/run_stage2_separate.sh "$id" > /dev/null 2>&1 < /dev/null &
          echo "$(date '+%F %T') Stage 2 of $id deferred to a separate run (batch over ${STAGE2_BATCH_LIMIT:-7200} s)"
          deferred=1
        fi
      fi
      after=$(grep -c '' data/stage2.txt)
    done
    python3 -I scripts/survivors_table.py > /dev/null 2>&1
    echo "$(date '+%F %T') done: $(grep -c '' data/stage1b_survivors.txt) Stage 1b survivors, $(grep -c '' data/stage2.txt) Stage 2 results, $(grep -c INCOMPLETE data/stage2.txt) incomplete"
  fi
  # results of the separate Stage 2 runs
  sh scripts/merge_separate.sh
  # archive the complete blocks of the Stage 1a output and commit the data
  # (the part files are not tracked, the other data files are committed as
  # copies in data/snapshot/, so that a reclaimed container loses at most
  # one iteration: see scripts/archive_stage1a.py)
  python3 -I scripts/archive_stage1a.py > /dev/null 2>&1
  python3 -I scripts/analyze.py > /dev/null 2>&1
  for f in stage1a_survivors.txt stage1b.txt stage1b_survivors.txt stage2.txt; do cp "data/$f" "data/snapshot/$f"; done
  cp tables/stage1a_stats.tex data/snapshot/ 2>/dev/null
  cd "$DIR/.." && git add order38/tables order38/data/archive order38/data/snapshot order38/data/stage2_skip.txt > /dev/null 2>&1
  if ! git diff --cached --quiet; then
    git -c user.name="Claude" -c user.email="noreply@anthropic.com" commit -q -m "order38: data and tables refreshed by the pipeline loop ($(grep -c '' order38/data/stage1a_survivors.txt) Stage 1a survivors, $(grep -c '' order38/data/stage1b_survivors.txt) Stage 1b survivors, $(grep -c '' order38/data/stage2.txt) Stage 2 results, $(ls order38/data/archive | wc -l) archived Stage 1a blocks)

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01FNGzsZYJvShTj5Z4BBe7kY" > /dev/null 2>&1 && git push -q -u origin claude/magma-fusion-systems-fast-5tza3s > /dev/null 2>&1
  fi
  cd "$DIR"
  sleep "$INTERVAL"
done
