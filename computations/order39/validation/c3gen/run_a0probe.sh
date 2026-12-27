#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../.." && pwd)   # the top directory of the repository
# Run validation/c3gen/a0probe.g on a list of parents (8 December 2026); detached, niced.
#   sh validation/c3gen/run_a0probe.sh NSAMPLE SEED ORD#ID ...
cd $REPO/computations/order39
NS=$1; SEED=$2; shift 2
for p in "$@"; do
    o=${p%#*}; i=${p#*#}
    nice -n 10 gap -q -b -o 3g -l ";$REPO/gap" scripts/unit1a.g \
        -c "PORD := $o; PID := $i; NSAMPLE := $NS; SEED := $SEED;" validation/c3gen/a0probe.g < /dev/null \
        > logs/a0probe_${o}_${i}.log 2>&1
done
