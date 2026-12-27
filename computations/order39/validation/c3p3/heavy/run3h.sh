#!/bin/sh
# run3h.sh PID [TAG [MEM [OUTDIR]]] (14 December 2026): run3.sh step 1 with heavy/cand3h.g + heavy/ladder3h.g (Aut(Q)
# as a permutation group instead of G_M; for the parents where Size( G_M ) exceeds the memory), then step 2 (enum3).
# With OUTDIR (validation runs) all output goes there; without it, to validation/c3p3 under the names of run3.sh.
PID=$1; TAG=${2:-x}; MEM=${3:-3g}; OUTD=${4:-}
DIR=$(cd "$(dirname "$0")/../../.." && pwd)
C3=$DIR/validation/c3p3
cd "$DIR" || exit 1
O=${OUTD:-$C3}; PORD=6561
[ -x "$C3/enum3" ] || gcc -O2 -march=native -o "$C3/enum3" "$C3/enum3.c" || exit 1
NODES=$O/nodes3${TAG}_${PORD}_$PID.txt; DAT=$O/cand3${TAG}_${PORD}_$PID.dat
LADLOG=$O/lad3${TAG}_${PORD}_$PID.log; ELOG=$O/enum3${TAG}_${PORD}_$PID.log; RES=$O/res3${TAG}_${PORD}_$PID.txt
OX=""; [ -n "$OUTD" ] && OX="OUTDIR := \"$OUTD\";"
if ! grep -q "mass check ok" "$O/cand3${TAG}_${PORD}_$PID.out" 2>/dev/null || [ ! -s "$NODES" ]; then
    rm -f "$NODES"
    timeout 28800 nice -n 10 gap -q -b -o "$MEM" -l ";$DIR/../../gap" scripts/unit1a.g \
        -c "PORD := $PORD; PID := $PID; NSAMPLE := 0; NOQUIT := true; TAG := \"$TAG\"; $OX $GAPX" \
        "$C3/heavy/cand3h.g" "$C3/heavy/ladder3h.g" < /dev/null > "$LADLOG" 2>&1
    grep -q "mass check ok" "$O/cand3${TAG}_${PORD}_$PID.out" 2>/dev/null && [ -s "$NODES" ] || { echo "run3h $PID: ladder failed (see $LADLOG)"; exit 1; }
fi
if ! grep -q "^COUNT OK" "$ELOG" 2>/dev/null; then
    nice -n 10 "$C3/enum3" "$DAT" "$NODES" > "$RES.tmp" 2> "$ELOG" && mv "$RES.tmp" "$RES"
    grep -q "^COUNT OK" "$ELOG" || { echo "run3h $PID: enumeration failed or count mismatch (see $ELOG)"; exit 1; }
fi
echo "run3h $PID: $(grep -c . "$RES") residual U; $(tail -2 "$ELOG" | head -1 | sed 's/.*complete in tier 1/complete in tier 1/; s/; reasons.*//')"
