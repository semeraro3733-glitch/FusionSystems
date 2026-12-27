#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../.." && pwd)   # the top directory of the repository
# chain.sh (14 Dec 2026): after rerun.g (seeds 1 and 2 of p9.119950 and p9.119975) has ended, sc_nfy.g for each group
# whose seed-1 systems file exists.  Output: sc_nfy_<ID9>.out (written by the script), sc_nfy_<ID9>.log (stdout).
DIR=$REPO/computations/order39
cd $DIR || exit 1
V=validation/p9_9107_sys
until grep -q "^#EXIT" $V/rerun.out 2>/dev/null; do sleep 20; done
for id in 119950 119975; do
  [ -f $V/systems_${id}_seed1.g ] || { echo "#NOSYS $id $(date -u +%H:%M)" >> $V/chain.log; continue; }
  timeout 7200 gap -q -b -o 4g -l ";$DIR/../../gap" -c "ID9 := $id;" $V/sc_nfy.g > $V/sc_nfy_$id.log 2>&1 < /dev/null
  echo "#EXIT $id $? $(date -u +%H:%M)" >> $V/chain.log
done
touch $V/chain.done
