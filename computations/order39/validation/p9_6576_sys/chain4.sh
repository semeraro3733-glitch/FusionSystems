#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../.." && pwd)   # the top directory of the repository
# chain4.sh (14 December 2026, 11:07 UTC): helper B's groups 86079, 86235, 86247 and 86259 (B's note of 11:02 UTC):
# Stage 2 with seeds 1 and 2 (rerun4.g), then the exotic test, the identification and the invariants of each.
cd "$(dirname "$0")/../.." || exit 1
echo -5 > /proc/self/autogroup
V=validation/p9_6576_sys
G="gap -q -b -l ;$REPO/gap"
timeout 14400 $G -o 4g $V/rerun4.g > $V/rerun4.out 2>&1 < /dev/null
for i in 86079 86235 86247 86259; do
  [ -f $V/systems_${i}_seed1.g ] || continue
  timeout 7200 $G -o 4g -c "ID9 := $i;" $V/exotic.g > $V/exotic_$i.out 2>&1 < /dev/null
  timeout 7200 $G -o 4g -c "ID9 := $i;" $V/ident.g > $V/ident_$i.out 2>&1 < /dev/null
done
timeout 7200 $G -o 3g $V/invariants4.g > $V/invariants4.out 2>&1 < /dev/null
touch $V/chain4.done
