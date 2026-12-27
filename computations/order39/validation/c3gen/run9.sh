#!/bin/sh
# run9.sh PID [TAG [MEM]]: the tier-1 filter on all descendants S of order 3^9 with |P_2(S)| = 9 of SmallGroup(2187, PID)
# (8 December 2026).  Step 1 (GAP): cand9.g (candidate data, cand9<TAG>_2187_<PID>.dat) and ladder9.g (orbit ladder
# up to the top level, nodes9<TAG>_2187_<PID>.txt); step 2 (C): enum9 over all nodes, with the orbit count checked
# against GRPS39 ("COUNT OK" in enum9<TAG>_2187_<PID>.log); the U left over ("R" lines) go to res9<TAG>_2187_<PID>.txt
# for Stage 1a (stage9.g).  Steps already done (non-empty output with its end marker) are skipped.
# Extra GAP assignments can be passed in the environment variable GAPX (e.g. GAPX='LEV0MIN := 6;').
#   sh validation/c3gen/run9.sh 6577 p
PID=$1; TAG=${2:-p}; MEM=${3:-3g}
DIR=$(cd "$(dirname "$0")/../.." && pwd)
C3=$DIR/validation/c3gen
cd "$DIR" || exit 1
[ -x "$C3/enum9" ] || gcc -O2 -march=native -o "$C3/enum9" "$C3/enum9.c" || exit 1
[ -x "$C3/lev0" ] || gcc -O2 -march=native -o "$C3/lev0" "$C3/lev0.c" || exit 1
NODES=$C3/nodes9${TAG}_2187_$PID.txt; DAT=$C3/cand9${TAG}_2187_$PID.dat
LADLOG=$C3/lad9${TAG}_2187_$PID.log; ELOG=$C3/enum9${TAG}_2187_$PID.log; RES=$C3/res9${TAG}_2187_$PID.txt
if ! grep -q "mass check ok" "$C3/cand9${TAG}_2187_$PID.out" 2>/dev/null || [ ! -s "$NODES" ]; then
    rm -f "$NODES"
    timeout 14400 nice -n 10 gap -q -b -o "$MEM" -l ";$DIR/../../gap" scripts/unit1a.g \
        -c "PORD := 2187; PID := $PID; NSAMPLE := 0; NOQUIT := true; TAG := \"$TAG\"; $GAPX" \
        "$C3/cand9.g" "$C3/ladder9.g" < /dev/null > "$LADLOG" 2>&1
    grep -q "mass check ok" "$C3/cand9${TAG}_2187_$PID.out" 2>/dev/null && [ -s "$NODES" ] || { echo "run9 $PID: ladder failed (see $LADLOG)"; exit 1; }
fi
if ! grep -q "^COUNT OK" "$ELOG" 2>/dev/null; then
    nice -n 10 "$C3/enum9" "$DAT" "$NODES" > "$RES.tmp" 2> "$ELOG" && mv "$RES.tmp" "$RES"
    grep -q "^COUNT OK" "$ELOG" || { echo "run9 $PID: enumeration failed or count mismatch (see $ELOG)"; exit 1; }
fi
echo "run9 $PID: $(grep -c . "$RES") residual U; $(tail -2 "$ELOG" | head -1 | sed 's/.*complete in tier 1/complete in tier 1/; s/; reasons.*//')"
