#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../.." && pwd)   # the top directory of the repository
# p9.86633: Stage 2 with the e7r4 automizer candidates, seeds 1 and 2 one after the other (14 December 2026).
DIR=$REPO/computations/order39
cd $DIR || exit 1
echo -5 > /proc/self/autogroup
for s in 1 2; do
    timeout 43200 gap -q -b -o 6g -l ";$DIR/../../gap" -c "SEED := $s; LOGFILE := \"$DIR/validation/p9_6576_sys/stage2_86633_seed$s.log\";" validation/p9_6576_sys/stage2_86633_e7r4.g > validation/p9_6576_sys/stage2_86633_seed$s.out 2>&1
done
touch validation/p9_6576_sys/stage2_86633.done
