#!/bin/sh
# resume.sh (14 December 2026): wait for the Stage 1b+2 batch of the local p3 loop that holds p3.20223 (GAP PID given as
# the first argument) to end; if it left no result for p3.20223, record the group in logs/stage2_unfinished.txt (so that
# the loop does not start it again) and continue its Stage 2 from the checkpoint (validation/p3_20223/resume.g, -o 6g,
# at most 6 h), then record the resumption in logs/stage2_resumed.txt as for the earlier resumed groups.
DIR=$(cd "$(dirname "$0")/../.." && pwd); cd "$DIR" || exit 1
L=p3.20223; PID=$1
while [ -n "$PID" ] && kill -0 "$PID" 2> /dev/null; do sleep 20; done
echo "# batch $PID ended $(date -u +%T)"
if [ -s "logs/stage2_${L}_result.log" ]; then echo "# result already written by the batch"; exit 0; fi
n0=$(grep -c "^E " "logs/stage2_${L}_ckpt.txt")
grep -q "^$L;" logs/stage2_unfinished.txt || echo "$L;rc=124;stopped with the Stage 1b+2 batch after 3600 s, $n0 of 1816 Borel subgroups in the checkpoint; continued by validation/p3_20223/resume.g" >> logs/stage2_unfinished.txt
echo "# start $(date -u +%T), $n0 Borel subgroups in the checkpoint"
timeout 21600 gap -q -b -o 6g -l ";$DIR/../../gap" validation/p3_20223/resume.g < /dev/null
rc=$?
echo "# end $(date -u +%T) rc=$rc"
if [ -s "logs/stage2_${L}_result.log" ]; then
  echo "$L;rc=124;resumed from the checkpoint ($n0 -> 1816 Borel subgroups) $(date -u)" >> logs/stage2_resumed.txt
fi
