#!/bin/sh
# AllFusionSystems on all groups of the given orders (small_orders.g), as a
# regression test of the package against the published classifications
# (Parker-Semeraro): 3^4: 15 systems, 3^5: 16, 3^6: 70 (68 without the
# look-up tables), 7^3: 13, 7^4: 8, 7^5: 12.
#   usage: sh scripts/run_regression.sh order [K M]      (ids congruent to K modulo M)
DIR=$(cd "$(dirname "$0")/.." && pwd)
ORD=$1; K=${2:-0}; M=${3:-1}; MEM=${MEM:-1500m}
mkdir -p "$DIR/logs/regress"
OUT="$DIR/logs/regress/small_${ORD}_${K}_${M}.txt"
rm -f "$OUT"
gap -q -b -o $MEM -l ";$DIR/../../gap" -c "ORDER := $ORD; K := $K; M := $M; OUT := \"$OUT\"; MODE := \"complete\";" "$DIR/scripts/small_orders.g" > "$DIR/logs/regress/small_${ORD}_${K}_${M}.run" 2>&1 < /dev/null
