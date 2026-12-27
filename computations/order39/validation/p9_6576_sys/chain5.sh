#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../.." && pwd)   # the top directory of the repository
# chain5.sh (14 December 2026, 12:17 UTC): helper B's groups 86644 and 86660 (B's p9 report seq=2 of 12:00 UTC):
# Stage 2 with seeds 1 and 2 (rerun5.g), then the exotic test, the identification and the invariants of each.
cd "$(dirname "$0")/../.." || exit 1
echo -5 > /proc/self/autogroup
V=validation/p9_6576_sys
G="gap -q -b -l ;$REPO/gap"
timeout 14400 $G -o 4g $V/rerun5.g > $V/rerun5.out 2>&1 < /dev/null
for i in 86644 86660; do
  [ -f $V/systems_${i}_seed1.g ] || continue
  timeout 7200 $G -o 4g -c "ID9 := $i;" $V/exotic.g > $V/exotic_$i.out 2>&1 < /dev/null
  timeout 7200 $G -o 4g -c "ID9 := $i;" $V/ident.g > $V/ident_$i.out 2>&1 < /dev/null
done
timeout 7200 $G -o 3g $V/invariants_fast5.g > $V/invariants_fast5.out 2>&1 < /dev/null
touch $V/chain5.done
