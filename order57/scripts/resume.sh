#!/bin/sh
# (Re)start the jobs of the campaign which are not finished and not running.
# Every job is resumable, so this can be called at any time (after a restart
# of the machine or of the session).  The list is edited as the campaign
# moves on.
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
mkdir -p logs data
# (the patterns are regular expressions matched against the command lines)
running() { pgrep -f -- "$1" > /dev/null 2>&1; }
start() { name=$1; shift; echo "starting $name"; (setsid nohup "$@" > "logs/job_$name.out" 2>&1 &); }

# Stage 1a (first pass) with the follower for Stage 1b and Stage 2
if [ ! -s logs/campaign_done.txt ] && ! running "scripts/campaign.sh"; then
  start campaign sh scripts/campaign.sh
fi
# the validation run on the groups of order 5^6 (Stage 2): the 15 groups with
# reference systems first; the other survivors of Stage 1b when the campaign
# for the order 5^7 is finished (the two cores are needed for it)
if [ ! -e logs/pause_validation56 ] && [ ! -s validation/5_6/logs/pipeline_done.txt ] && ! running "scripts/validation56.sh"; then
  if [ ! -s validation/5_6/logs/ps_groups_done.txt ] || [ -s logs/campaign_done.txt ]; then
    start validation_5_6 sh scripts/validation56.sh
  fi
fi
# groups which exceeded the limits of the sweep: long runs.  Memory (8 GB):
# while groups wait in logs/stage2_bigmem.txt, one normal worker (2.5 GB)
# and one bigmem worker (5 GB), the latter started only when at most one
# GAP process of Stage 2 is running; otherwise two normal workers.
pending() { for id in $(cat "$1" 2>/dev/null); do [ -s logs/stage2_${id}_result.log ] || grep -q "^$id $2 (" logs/stage2_attempts.txt || { echo $id; return; }; done; }
nbig=$(pgrep -f -- "run_stage2_long.sh bigmem" | wc -l)
nnorm=$(( $(pgrep -f -- "run_stage2_long.sh" | wc -l) - nbig ))
ngap=$(pgrep -f -- "FS76_RunStage2" | wc -l)
wantn=2; [ -n "$(pending logs/stage2_bigmem.txt 'bigmem run')" ] && wantn=1
running "scripts/run_stage2_sweep.sh" && wantn=1
if [ -n "$(pending logs/stage2_bigmem.txt 'bigmem run')" ] && [ "$nbig" -eq 0 ] && [ "$ngap" -le 1 ]; then
  start stage2_bigmem sh scripts/run_stage2_long.sh bigmem; ngap=$((ngap + 1))
fi
if [ -n "$(pending logs/stage2_timeout.txt 'long run')" ] && [ "$nnorm" -lt "$wantn" ] && [ "$ngap" -lt 2 ]; then
  start stage2_long sh scripts/run_stage2_long.sh
fi
# rows of the table of t-closures of GL_6(5) (types in data/gl6_types.txt)
if [ -s data/gl6_types.txt ] && ! grep -qF "$(cat data/gl6_types.txt)" logs/gl6_done.txt 2>/dev/null && ! running "FS76_MakeClosureRows. 6,"; then
  start gl6 sh scripts/run_gl6.sh
fi
