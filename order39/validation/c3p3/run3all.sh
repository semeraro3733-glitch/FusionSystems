#!/bin/sh
# run3all.sh LIST [TAG [MEM [PORD]]]: run3.sh for every parent id in the file LIST (one per line, in that order), one
# parent at a time (one GAP process), 8 December 2026 (as ../c3gen/run9all.sh).  Parents already done (COUNT OK in
# enum3<TAG>_<PORD>_<PID>.log) are skipped, and so are parents locked by another run3all (directory
# lock3<TAG>_<PORD>_<PID>, made with mkdir before the parent starts and kept afterwards).  One line per parent goes to
# run3all<TAG>.log: "<PID> <expected> ok <residual U> <seconds>" or "<PID> FAIL <seconds> <message>".
# A file run3all.stop (or run3all<LISTNAME>.stop) in this directory stops the loop before the next parent.
#   nohup sh validation/c3p3/run3all.sh validation/c3p3/parents3_a.txt x > /dev/null 2>&1 &
LIST=$1; TAG=${2:-x}; MEM=${3:-3g}; PORD=${4:-6561}
C3=$(cd "$(dirname "$0")" && pwd)
LOG=$C3/run3all$TAG.log
LN=$(basename "$LIST" .txt)
while read -r PID; do
    [ -z "$PID" ] && continue
    if [ -e "$C3/run3all.stop" ] || [ -e "$C3/run3all$LN.stop" ]; then echo "# $LN stopped before $PID $(date -u +%H:%M)" >> "$LOG"; exit 0; fi
    grep -q "^COUNT OK" "$C3/enum3${TAG}_${PORD}_$PID.log" 2>/dev/null && continue
    mkdir "$C3/lock3${TAG}_${PORD}_$PID" 2>/dev/null || continue
    t0=$(date +%s)
    out=$(sh "$C3/run3.sh" "$PID" "$TAG" "$MEM" "$PORD" 2>&1 | tail -1)
    t1=$(date +%s)
    if grep -q "^COUNT OK" "$C3/enum3${TAG}_${PORD}_$PID.log" 2>/dev/null; then
        exp=$(head -1 "$C3/enum3${TAG}_${PORD}_$PID.log" | sed 's/.*expected \([0-9]*\) orbits.*/\1/')
        echo "$PID $exp ok $(grep -c . "$C3/res3${TAG}_${PORD}_$PID.txt") $((t1 - t0))" >> "$LOG"
    else
        echo "$PID FAIL $((t1 - t0)) $out" >> "$LOG"
    fi
done < "$LIST"
echo "# $LN done $(date -u +%H:%M)" >> "$LOG"
