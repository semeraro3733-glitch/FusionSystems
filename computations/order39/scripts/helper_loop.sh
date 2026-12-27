#!/bin/sh
# Helper for the r3c4 family: every INTERVAL seconds (default 1800) raise the floor from the
# first machine's published units (scripts/helper_sync.sh) and commit and push the finished units
# (scripts/helper_publish.sh), so that they survive a loss of this machine.
#   usage: nohup sh scripts/helper_loop.sh [family] >> logs/helper_loop.log 2>&1 &
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r3c4}; INTERVAL=${INTERVAL:-1800}
while :; do
  sleep "$INTERVAL"
  sh "$DIR/scripts/helper_sync.sh" "$FAM"
  sh "$DIR/scripts/helper_publish.sh" "$FAM"
done
