#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../.." && pwd)   # the top directory of the repository
# chain3.sh (14 December 2026, 11:01 UTC): helper B's groups 86657 and 86661 (B's notes of 10:17 and 10:30 UTC):
# Stage 2 with seeds 1 and 2 (rerun3.g), then the exotic test, the identification and the invariants of each.
cd "$(dirname "$0")/../.." || exit 1
V=validation/p9_6576_sys
G="gap -q -b -l ;$REPO/gap"
timeout 14400 $G -o 4g $V/rerun3.g > $V/rerun3.out 2>&1 < /dev/null
for i in 86657 86661; do
  [ -f $V/systems_${i}_seed1.g ] || continue
  timeout 7200 $G -o 4g -c "ID9 := $i;" $V/exotic.g > $V/exotic_$i.out 2>&1 < /dev/null
  timeout 7200 $G -o 4g -c "ID9 := $i;" $V/ident.g > $V/ident_$i.out 2>&1 < /dev/null
done
timeout 7200 $G -o 3g $V/invariants3.g > $V/invariants3.out 2>&1 < /dev/null
touch $V/chain3.done
