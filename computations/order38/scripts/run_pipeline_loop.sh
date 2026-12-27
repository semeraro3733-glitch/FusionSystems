#!/bin/sh
# Periodic Stage 1b / Stage 2 rounds on the new Stage 1a survivors while the
# sweep runs: every INTERVAL seconds (default 2 h), if analyze.py lists more
# Stage 1a survivors than Stage 1b has processed, run Stage 1b, analyze1b.py
# and Stage 2 (which skip the groups already done), then refresh the tables.
#   usage: nohup sh scripts/run_pipeline_loop.sh [INTERVAL] >> logs/pipeline_loop.log 2>&1 &
# (run a single copy: two copies share the data files and the logs)
INTERVAL=${1:-7200}
DIR=$(cd "$(dirname "$0")/.." && pwd)
GAP="gap -q -b -l ;$DIR/../../gap"
# the live data files are untracked; data/snapshot/ holds the copies committed
# by this loop (after a loss of the container they are restored from there)
mkdir -p "$DIR/data/snapshot"
for f in stage1a_survivors.txt stage1b.txt stage1b_survivors.txt stage2.txt stage2_skip.txt; do
  [ -s "$DIR/data/$f" ] || { [ -s "$DIR/data/snapshot/$f" ] && cp "$DIR/data/snapshot/$f" "$DIR/data/$f"; }
  touch "$DIR/data/$f"
done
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
    b0=$!
    timeout 36000 $GAP -o 6g -c 'Read("'"$DIR"'/scripts/run_stage1b.g"); FS38_RunStage1bAll( [ 1, 2 ] ); QUIT;' > logs/pipeline_stage1b_1.log 2>&1 &
    b1=$!
    # only these two (detached Stage 2 processes of earlier rounds may still run)
    wait $b0 $b1
    python3 -I scripts/analyze1b.py > /dev/null 2>&1
    # Stage 2, one group per GAP process (FS38_RunStage2All picks the first
    # pending group that is neither done nor in data/stage2_skip.txt).  A
    # group taking longer than STAGE2_DETACH seconds (default 2 hours) is
    # detached: its process keeps running and writes its result itself, the
    # id goes to the skip list (removed again by merge_separate.sh once the
    # result is there), and the loop goes on with the next group.
    : > logs/pipeline_stage2.log
    while true; do
      sh scripts/merge_separate.sh
      SKIP=$(grep -o '^[0-9]*' data/stage2_skip.txt 2>/dev/null | tr '\n' ',' | sed 's/,$//')
      pend=$(awk -F';' 'NR==FNR{a[$1];next} !($1 in a){print $1}' data/stage2.txt data/stage1b_survivors.txt | grep -vxF -f data/stage2_skip.txt | grep -c "")
      [ "$pend" -gt 0 ] || break
      before=$(grep -c '' data/stage2.txt); t0=$(date +%s)
      $GAP -o 12g -c 'Read("'"$DIR"'/scripts/run_stage2.g"); FS38_RunStage2All( 10^9, [ '"$SKIP"' ], 1 ); QUIT;' >> logs/pipeline_stage2.log 2>&1 < /dev/null &
      gp=$!
      while kill -0 $gp 2>/dev/null && [ $(( $(date +%s) - t0 )) -lt ${STAGE2_DETACH:-7200} ]; do sleep 15; done
      if kill -0 $gp 2>/dev/null; then
        cur=$(ls -t logs/stage2_[0-9]*.log 2>/dev/null | grep -v "_separate\|_aborted\|_result\|_gap416" | while read f; do grep -q DONE "$f" || { echo "$f"; break; }; done)
        id=$(basename "$cur" .log | sed 's/stage2_//')
        if [ -n "$id" ] && [ $(stat -c %Y "$cur") -ge $t0 ]; then
          echo "$id" >> data/stage2_skip.txt
          echo "$(date '+%F %T') Stage 2 of $id detached (over ${STAGE2_DETACH:-7200} s), process $gp keeps running"
        else
          wait $gp
        fi
      elif [ "$(grep -c '' data/stage2.txt)" = "$before" ]; then
        echo "$(date '+%F %T') Stage 2 process ended without a result; stopping this round"
        break
      fi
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
  for f in stage1a_survivors.txt stage1b.txt stage1b_survivors.txt stage2.txt stage2_skip.txt; do cp "data/$f" "data/snapshot/$f"; done
  cp tables/stage1a_stats.tex data/snapshot/ 2>/dev/null
  cd "$DIR/.." && git add order38/tables order38/data/archive order38/data/snapshot > /dev/null 2>&1
  if ! git diff --cached --quiet; then
    git -c user.name="Claude" -c user.email="noreply@anthropic.com" commit -q -m "order38: data and tables refreshed by the pipeline loop ($(grep -c '' order38/data/stage1a_survivors.txt) Stage 1a survivors, $(grep -c '' order38/data/stage1b_survivors.txt) Stage 1b survivors, $(grep -c '' order38/data/stage2.txt) Stage 2 results, $(ls order38/data/archive | wc -l) archived Stage 1a blocks)

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01FNGzsZYJvShTj5Z4BBe7kY" > /dev/null 2>&1 && git push -q -u origin claude/magma-fusion-systems-fast-5tza3s > /dev/null 2>&1
  fi
  cd "$DIR"
  sleep "$INTERVAL"
done
