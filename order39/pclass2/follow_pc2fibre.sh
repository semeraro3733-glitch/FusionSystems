#!/bin/sh
# Runs pclass2/run_pc2fibre.sh (Stage 1b and Stage 2 for the new survivors among the fibre
# products) every 30 minutes until the enumeration (run_fibre.sh, run_fibre2.sh) is finished,
# and once more after that.
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
while :; do
  while pgrep -f 'pclass2/run_pc2fibre.sh' > /dev/null; do sleep 60; done
  finished=0; grep -q "fibre n = 2 done" pclass2/fibre/done.txt 2>/dev/null && grep -q "fibre n = 6 done" pclass2/fibre/done.txt 2>/dev/null && finished=1
  sh pclass2/run_pc2fibre.sh >> pclass2/fibre/run_pc2fibre.out 2>&1
  if [ $finished = 1 ]; then echo "pc2fibre follow-up finished $(date -u)" >> pclass2/fibre/done.txt; break; fi
  sleep 1800
done
