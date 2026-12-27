#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../.." && pwd)   # the top directory of the repository
# validation/known4_ident/run_ref4.sh  (13 December 2026)
# Runs ref4.g for the reference groups one at a time (one GAP process per group, so that the memory of a large
# permutation group is released before the next one).  The full output of each run goes to
# validation/known4_ident/logs/<n>.log; the part from the line "known.4: ..." on is appended to
# validation/known4_ident/ref4.out.  Groups already matched in ref4.out are skipped.
# usage: sh validation/known4_ident/run_ref4.sh [MEM]   (MEM: GAP -o limit, default 5g)
cd $REPO/computations/order39 || exit 1
MEM=${1:-5g}
GAP=/opt/gapenv/lib/python3.11/site-packages/gap/gap
ROOT="/opt/gapenv/lib/python3.11/site-packages/gap;$REPO/gap"
OUT=validation/known4_ident/ref4.out
mkdir -p validation/known4_ident/logs
n=0
for G in "PSU8(2)" "PSU8(2).2 (field)" "POmega14-(2)" "PSp14(2)" "Alt(22)" "Alt(23)" "Sym(23)" \
         "O14-(2)" "PSL14(2)" "PSL14(2).2 (graph)" "PSL8(4)" "PSL8(4).2 (field)" "PSL8(4).2 (graph)" \
         "PSL8(4).2 (graph.field)" "PSL8(4).2^2" "POmega16-(2)" "O16-(2)" "PSL15(2)" "PSL15(2).2 (graph)"; do
    n=$((n + 1))
    if grep -A4 -F "$G: degree" $OUT 2>/dev/null | grep -q '= stored'; then continue; fi
    LOG=validation/known4_ident/logs/$n.log
    echo "# $(date -u '+%d %b %H:%M:%S') start $G (log $LOG)" >> $OUT
    $GAP -q -b -o $MEM -l "$ROOT" -c "REF4 := [ \"$G\" ];" validation/known4_ident/ref4.g < /dev/null > $LOG 2>&1
    rc=$?
    sed -n '/^known.4: /,$p' $LOG | grep -v '^known.4: ' >> $OUT
    echo "# $(date -u '+%d %b %H:%M:%S') end $G (exit $rc)" >> $OUT
done
echo "# $(date -u '+%d %b %H:%M:%S') all groups done" >> $OUT
