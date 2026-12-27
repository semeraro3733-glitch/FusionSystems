#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../.." && pwd)   # the top directory of the repository
# launch8.sh (15 December 2026, 01:51 UTC): launch6.sh for run_hb7.g (wquot3.g, wquot4.g, wquot5.g) for p9.30807 at -o 7g (nice 0), with the resident memory of the GAP process
# sampled once a minute into run_hb7_rss.txt (A's runs ran out of memory at 4g and 8g in Borel 7/34; the samples and the
# InfoFusionSystems level-2 lines of run_hb7.out show which step grows).  A rerun resumes from stage2_hb7_ckpt.txt.
#   run (in order39): nohup sh validation/p9_30807/launch8.sh > /dev/null 2>&1 &
cd $REPO/computations/order39 || exit 1
D=validation/p9_30807
timeout 43200 gap -q -b -o 7g -l ";$REPO/gap" $D/run_hb7.g > $D/run_hb7.out 2>&1 &
T=$!
sleep 5
G=$(pgrep -P $T | head -1)
echo "# $(date -u +%H:%M:%S) timeout $T gap $G" >> $D/run_hb7_rss.txt
while kill -0 $T 2>/dev/null; do
    echo "$(date -u +%H:%M:%S) $(grep VmRSS /proc/$G/status 2>/dev/null | tr -s ' ' | cut -d' ' -f2) kB" >> $D/run_hb7_rss.txt
    sleep 60
done
wait $T
echo "# $(date -u +%H:%M:%S) ended, exit $?" >> $D/run_hb7_rss.txt
