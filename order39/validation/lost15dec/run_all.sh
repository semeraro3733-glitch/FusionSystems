#!/bin/sh
# run_redo1b.sh for the families one after the other (from order39/); waits first for a runner of p3 that is
# already running, and stops when the file validation/lost15dec/STOP exists.
#   usage (from order39/): sh validation/lost15dec/run_all.sh
V=validation/lost15dec
while pgrep -f "run_redo1b.sh p3" > /dev/null; do sleep 60; done
for fam in p3 q440 q469 q9302 q453 q425 p9; do
  [ -e "$V/STOP" ] && break
  sh "$V/run_redo1b.sh" "$fam"
done
echo "$(date -u +%T) run_all.sh: end" >> "$V/run_all.log"
