#!/bin/sh
# rerun9e.sh LIST [MEM]: after Lemma X2e was installed (8 December 2026), redo the ladder and enum9 for parents that
# were finished with the old code (node files without the A tokens, so X2e was off).  For each PID in LIST:
# a lock directory lock9x_<PID> is made if missing (so that the run9all lanes skip the parent), the old node file,
# enum9 log and residual list are moved to $OLD, and run9.sh runs again.  One line per parent goes to rerun9e.log:
#   "<PID> <old residual> -> <new residual> <seconds>" or "<PID> FAIL ...".
# A file rerun9e.stop in this directory stops the loop before the next parent.
LIST=$1; MEM=${2:-3g}
C3=$(cd "$(dirname "$0")" && pwd)
OLD=/tmp/claude-0/-home-user-fusionsystems/cda788a2-df33-54cd-8757-e1680b93e5e1/scratchpad/old9x
mkdir -p "$OLD"
LOG=$C3/rerun9e.log
while read -r PID; do
    [ -z "$PID" ] && continue
    [ -e "$C3/rerun9e.stop" ] && { echo "# stopped before $PID $(date -u +%H:%M)" >> "$LOG"; exit 0; }
    N=$C3/nodes9x_2187_$PID.txt; E=$C3/enum9x_2187_$PID.log; R=$C3/res9x_2187_$PID.txt
    grep -q "^COUNT OK" "$E" 2>/dev/null || { echo "$PID skipped (not finished)" >> "$LOG"; continue; }
    grep -q "^N .* a[0-9]*r[0-9]*$" "$N" 2>/dev/null && continue   # already in the new format
    mkdir -p "$C3/lock9x_$PID"
    old=$(grep -c . "$R")
    mv "$N" "$OLD/"; mv "$E" "$OLD/"; mv "$R" "$OLD/"
    t0=$(date +%s)
    sh "$C3/run9.sh" "$PID" x "$MEM" > /dev/null 2>&1
    t1=$(date +%s)
    if grep -q "^COUNT OK" "$E" 2>/dev/null && grep -q "^N .* a[0-9]*r[0-9]*$" "$N"; then
        echo "$PID $old -> $(grep -c . "$R") $((t1 - t0))" >> "$LOG"
    else
        echo "$PID FAIL $((t1 - t0))" >> "$LOG"
    fi
done < "$LIST"
echo "# done $(date -u +%H:%M)" >> "$LOG"
