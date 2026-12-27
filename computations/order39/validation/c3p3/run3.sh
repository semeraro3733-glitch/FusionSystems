#!/bin/sh
# run3.sh PID [TAG [MEM [PORD]]]: the tier-1 filter on all descendants S of order 3^9 with |P_2(S)| = 3 of
# SmallGroup(PORD = 6561, PID) (codimension 1; 8 December 2026).  Step 1 (GAP): cand3.g (candidate data,
# cand3<TAG>_<PORD>_<PID>.dat) and ladder3.g (orbit ladder up to the top level, nodes3<TAG>_<PORD>_<PID>.txt);
# step 2 (C): enum3 over all nodes, with the orbit count checked against GRPS39 ("COUNT OK" in
# enum3<TAG>_<PORD>_<PID>.log); the U left over ("R" lines) go to res3<TAG>_<PORD>_<PID>.txt for Stage 1a.
# Steps already done (output with its end marker) are skipped.  Extra GAP assignments: environment variable GAPX.
#   sh validation/c3p3/run3.sh 1105201 x
PID=$1; TAG=${2:-p}; MEM=${3:-3g}; PORD=${4:-6561}
DIR=$(cd "$(dirname "$0")/../.." && pwd)
C3=$DIR/validation/c3p3
cd "$DIR" || exit 1
[ -x "$C3/enum3" ] || gcc -O2 -march=native -o "$C3/enum3" "$C3/enum3.c" || exit 1
NODES=$C3/nodes3${TAG}_${PORD}_$PID.txt; DAT=$C3/cand3${TAG}_${PORD}_$PID.dat
LADLOG=$C3/lad3${TAG}_${PORD}_$PID.log; ELOG=$C3/enum3${TAG}_${PORD}_$PID.log; RES=$C3/res3${TAG}_${PORD}_$PID.txt
if ! grep -q "mass check ok" "$C3/cand3${TAG}_${PORD}_$PID.out" 2>/dev/null || [ ! -s "$NODES" ]; then
    rm -f "$NODES"
    timeout 14400 nice -n 10 gap -q -b -o "$MEM" -l ";$DIR/../../gap" scripts/unit1a.g \
        -c "PORD := $PORD; PID := $PID; NSAMPLE := 0; NOQUIT := true; TAG := \"$TAG\"; $GAPX" \
        "$C3/cand3.g" "$C3/ladder3.g" < /dev/null > "$LADLOG" 2>&1
    grep -q "mass check ok" "$C3/cand3${TAG}_${PORD}_$PID.out" 2>/dev/null && [ -s "$NODES" ] || { echo "run3 $PID: ladder failed (see $LADLOG)"; exit 1; }
fi
if ! grep -q "^COUNT OK" "$ELOG" 2>/dev/null; then
    nice -n 10 "$C3/enum3" "$DAT" "$NODES" > "$RES.tmp" 2> "$ELOG" && mv "$RES.tmp" "$RES"
    grep -q "^COUNT OK" "$ELOG" || { echo "run3 $PID: enumeration failed or count mismatch (see $ELOG)"; exit 1; }
fi
echo "run3 $PID: $(grep -c . "$RES") residual U; $(tail -2 "$ELOG" | head -1 | sed 's/.*complete in tier 1/complete in tier 1/; s/; reasons.*//')"
