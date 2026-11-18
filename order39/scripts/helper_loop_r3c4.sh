#!/bin/sh
# The r3c4 helper's publish loop, its own copy of scripts/helper_loop.sh (the shared helper scripts
# are kept as on the default branch so that the helper branches never conflict): every INTERVAL
# seconds (default 1800) raise the floor from the first machine's published units
# (scripts/helper_sync_r3c4.sh) and publish the finished outputs on the helper branch, merged with
# the default branch (scripts/helper_publish_r3c4.sh).
#   usage: nohup sh scripts/helper_loop_r3c4.sh [family] >> logs/helper_loop.log 2>&1 &
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r3c4}; INTERVAL=${INTERVAL:-1800}
while :; do
  sleep "$INTERVAL"
  sh "$DIR/scripts/helper_sync_r3c4.sh" "$FAM"
  sh "$DIR/scripts/helper_publish_r3c4.sh" "$FAM"
done
