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
    # groups listed in data/stage2_skip.txt (one id per line) are left to manual runs
    SKIP=$(grep -o '^[0-9]*' data/stage2_skip.txt 2>/dev/null | tr '\n' ',' | sed 's/,$//')
    # Stage 2 in batches of six groups per GAP process (a long-lived process
    # was observed to slow down considerably), until a batch adds nothing
    : > logs/pipeline_stage2.log
    before=-1; after=$(grep -c '' data/stage2.txt)
    while [ "$after" != "$before" ]; do
      before=$after
      timeout 72000 $GAP -o 12g -c 'Read("'"$DIR"'/scripts/run_stage2.g"); FS38_RunStage2All( 10^9, [ '"$SKIP"' ], 6 ); QUIT;' >> logs/pipeline_stage2.log 2>&1
      after=$(grep -c '' data/stage2.txt)
    done
    python3 -I scripts/survivors_table.py > /dev/null 2>&1
    echo "$(date '+%F %T') done: $(grep -c '' data/stage1b_survivors.txt) Stage 1b survivors, $(grep -c '' data/stage2.txt) Stage 2 results, $(grep -c INCOMPLETE data/stage2.txt) incomplete"
    # commit the refreshed tables (the data files are not tracked)
    cd "$DIR/.." && git add order38/tables > /dev/null 2>&1 && git -c user.name="Claude" -c user.email="noreply@anthropic.com" commit -q -m "order38: survivor tables refreshed by the pipeline loop ($(grep -c '' order38/data/stage1b_survivors.txt) Stage 1b survivors, $(grep -c '' order38/data/stage2.txt) Stage 2 results)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01FNGzsZYJvShTj5Z4BBe7kY" > /dev/null 2>&1 && git push -q -u origin claude/magma-fusion-systems-fast-5tza3s > /dev/null 2>&1
    cd "$DIR"
  fi
  sleep "$INTERVAL"
done
