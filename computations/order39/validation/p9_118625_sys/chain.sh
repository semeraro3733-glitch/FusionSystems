#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../.." && pwd)   # the top directory of the repository
# chain.sh (14 Dec 2026, 17:40 UTC): when rerun.g has written data/systems/p9.118625.g and compared the seed-1 run with
# helper B's line, run ident_118625.g (products and diagonal systems of the factors).  Output ident_118625.out.
DIR=$REPO/computations/order39
cd $DIR || exit 1
V=validation/p9_118625_sys
until grep -q "^#P seed 1 against helper B" $V/rerun.out 2>/dev/null; do
  pgrep -f "p9_118625_sys/rerun[.]g" > /dev/null || { echo "#NORERUN $(date -u +%H:%M)" >> $V/chain.log; exit 1; }
  sleep 30
done
[ -f data/systems/p9.118625.g ] || { echo "#NOSYS $(date -u +%H:%M)" >> $V/chain.log; exit 1; }
echo "#START ident $(date -u +%H:%M)" >> $V/chain.log
timeout 14400 /opt/gapenv/lib/python3.11/site-packages/gap/gap -q -b -o 6g -l "/opt/gapenv/lib/python3.11/site-packages/gap;$DIR/../../gap" $V/ident_118625.g > $V/ident_118625.out 2>&1 < /dev/null
echo "#EXIT ident $? $(date -u +%H:%M)" >> $V/chain.log
