#!/bin/sh
# The r5c4 helper's copy (the helper scripts with a family suffix are the versions this helper
# runs; the unsuffixed ones are left exactly as on the default branch, so that the helper branches
# do not conflict with each other).
# Helper for the r3c4 family: every INTERVAL seconds (default 1800) raise the floor from the
# first machine's published units (scripts/helper_sync_r5c4.sh) and commit and push the finished units
# (scripts/helper_publish_r5c4.sh), so that they survive a loss of this machine.
#   usage: nohup sh scripts/helper_loop_r5c4.sh r5c4 >> logs/helper_loop.log 2>&1 &
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r5c4}; INTERVAL=${INTERVAL:-1800}
while :; do
  sleep "$INTERVAL"
  sh "$DIR/scripts/helper_sync_r5c4.sh" "$FAM"
  sh "$DIR/scripts/helper_publish_r5c4.sh" "$FAM"
done
