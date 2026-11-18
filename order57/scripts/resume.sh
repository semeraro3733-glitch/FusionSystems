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
# the validation run on the groups of order 5^6
if [ ! -s validation/5_6/logs/pipeline_done.txt ] && ! running "scripts/run_pipeline.sh"; then
  N=6 start pipeline_5_6 sh scripts/run_pipeline.sh 1
fi
