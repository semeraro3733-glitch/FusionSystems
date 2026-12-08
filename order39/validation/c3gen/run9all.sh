#!/bin/sh
# run9all.sh LIST [TAG [MEM]]: run9.sh for every parent id in the file LIST (one per line, in that order), one parent
# at a time (one GAP process), 8 December 2026.  Parents already done (COUNT OK in enum9<TAG>_2187_<PID>.log) are
# skipped, and so are parents locked by another run9all (directory lock9<TAG>_<PID>, made with mkdir before the
# parent starts and kept afterwards), so that two loops over different lists can share the parents.  One line per
# parent goes to run9all<TAG>.log:
#   "<PID> <expected> ok <residual U> <seconds>" or "<PID> FAIL <seconds> <message>".
# A file run9all.stop (or run9all<LISTNAME>.stop, LISTNAME the base name of LIST) in this directory stops the loop
# before the next parent (to free the GAP slot).
#   nohup sh validation/c3gen/run9all.sh validation/c3gen/parents9_order.txt x > /dev/null 2>&1 &
LIST=$1; TAG=${2:-x}; MEM=${3:-3g}
C3=$(cd "$(dirname "$0")" && pwd)
LOG=$C3/run9all$TAG.log
LN=$(basename "$LIST" .txt)
while read -r PID; do
    [ -z "$PID" ] && continue
    if [ -e "$C3/run9all.stop" ] || [ -e "$C3/run9all$LN.stop" ]; then echo "# $LN stopped before $PID $(date -u +%H:%M)" >> "$LOG"; exit 0; fi
    grep -q "^COUNT OK" "$C3/enum9${TAG}_2187_$PID.log" 2>/dev/null && continue
    mkdir "$C3/lock9${TAG}_$PID" 2>/dev/null || continue
    t0=$(date +%s)
    out=$(sh "$C3/run9.sh" "$PID" "$TAG" "$MEM" 2>&1 | tail -1)
    t1=$(date +%s)
    if grep -q "^COUNT OK" "$C3/enum9${TAG}_2187_$PID.log" 2>/dev/null; then
        exp=$(head -1 "$C3/enum9${TAG}_2187_$PID.log" | sed 's/.*expected \([0-9]*\) orbits.*/\1/')
        echo "$PID $exp ok $(grep -c . "$C3/res9${TAG}_2187_$PID.txt") $((t1 - t0))" >> "$LOG"
    else
        echo "$PID FAIL $((t1 - t0)) $out" >> "$LOG"
    fi
done < "$LIST"
echo "# $LN done $(date -u +%H:%M)" >> "$LOG"
