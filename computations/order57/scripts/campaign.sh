#!/bin/sh
# The campaign for the order 5^7: the first pass of Stage 1a over all groups
# in two processes, and a follower which treats the survivors found so far
# (Stage 1b with the second pass of Stage 1a, then Stage 2 with a time limit
# per group), in one process while Stage 1a is running and in two afterwards.
# Everything is resumable; a second copy of this script does nothing.
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
mkdir -p logs data
# (a second copy does nothing; resume.sh also checks this)
[ "$(pgrep -f -- "scripts/campaign.sh" | wc -l)" -gt 2 ] && exit 0
log() { echo "$(date -u +%FT%TZ) $*" >> logs/campaign.log; }
log "campaign (re)started"
P1="$DIR/data/stage1a_pass1"
while true; do
  if [ ! -s logs/stage1a_pass1_done.txt ]; then
    if ! pgrep -f -- "stage1a_pass1/part_" > /dev/null 2>&1; then
      log "starting Stage 1a (first pass)"
      (setsid nohup sh scripts/run_stage1a.sh 2 "$P1" > logs/job_stage1a_pass1.out 2>&1 &)
    fi
    NP=1; final=0
    # (Linux divides the CPU time between sessions, not processes: without
    # this the two Stage 1a processes, which form one session, get one core
    # and the follower the other)
    echo 5 > /proc/$$/autogroup 2>/dev/null
  else
    NP=2; final=1
    echo 0 > /proc/$$/autogroup 2>/dev/null
  fi
  # (with the file logs/pause_follower the follower waits for the end of
  # Stage 1a, which then has both cores)
  if [ $final = 0 ] && [ -e logs/pause_follower ]; then sleep 60; continue; fi
  n1=$(cat data/stage1b/part_*.txt 2>/dev/null | wc -l)
  n2=$(ls logs/stage2_*_result.log 2>/dev/null | wc -l)
  sh scripts/run_stage1b_batch.sh $NP
  TMO=${TMO:-1800} sh scripts/run_stage2_sweep.sh $NP
  m1=$(cat data/stage1b/part_*.txt 2>/dev/null | wc -l)
  m2=$(ls logs/stage2_*_result.log 2>/dev/null | wc -l)
  log "Stage 1a: $(cat $P1/part_*.txt 2>/dev/null | wc -l) groups; Stage 1b: $m1; Stage 2 results: $m2; timeouts: $(wc -l < logs/stage2_timeout.txt)"
  if [ $final = 1 ] && [ "$n1" = "$m1" ] && [ "$n2" = "$m2" ]; then break; fi
  [ "$n1" = "$m1" ] && [ "$n2" = "$m2" ] && sleep 120
done
log "campaign finished"
echo "done $(date -u +%FT%TZ)" > logs/campaign_done.txt
