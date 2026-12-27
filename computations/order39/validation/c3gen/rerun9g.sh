#!/bin/sh
# rerun9g.sh LIST [MEM]: after the tests A5 and GLT (notes.md 2.6) were installed (8 December 2026), redo the
# parents that were finished with older code and still have residual U.  For each PID in LIST (first field):
# * data file already in the new format (the first C line with 20 or more fields has 29: "C" and 28 numbers, ngt
#   included): skipped;
# * node file in the current format (A tokens of X2e): cand9.g alone with TAG xq, then enum9 on cand9xq and the
#   existing nodes9x.  When the count is OK, the old cand9x .dat/.out, enum9 log and residual list go to $OLD and the
#   new files take their names.  The ladder part of the old .out (from the first "#L" line on) is appended to the
#   new .out, so that run9.sh still finds "mass check ok";
# * otherwise: the old node file, enum9 log and residual list go to $OLD and run9.sh runs again (as in rerun9e.sh).
# A lock directory lock9x_<PID> is made if missing, so that the run9all lanes skip the parent.  One line per parent
# goes to rerun9g.log: "<PID> <old residual> -> <new residual> <seconds> q|full" or "<PID> FAIL ...".
# A file rerun9g.stop in this directory stops the loop before the next parent.
LIST=$1; MEM=${2:-3g}
C3=$(cd "$(dirname "$0")" && pwd)
DIR=$(cd "$C3/../.." && pwd)
OLD=/tmp/claude-0/-home-user-fusionsystems/cda788a2-df33-54cd-8757-e1680b93e5e1/scratchpad/old9g
mkdir -p "$OLD"
LOG=$C3/rerun9g.log
cd "$DIR" || exit 1
while read -r PID rest; do
    [ -z "$PID" ] && continue
    [ -e "$C3/rerun9g.stop" ] && { echo "# stopped before $PID $(date -u +%H:%M)" >> "$LOG"; exit 0; }
    N=$C3/nodes9x_2187_$PID.txt; E=$C3/enum9x_2187_$PID.log; R=$C3/res9x_2187_$PID.txt
    D=$C3/cand9x_2187_$PID.dat; O=$C3/cand9x_2187_$PID.out
    grep -q "^COUNT OK" "$E" 2>/dev/null || { echo "$PID skipped (not finished)" >> "$LOG"; continue; }
    [ "$(awk '/^C / && NF >= 20 {print NF; exit}' "$D")" = 29 ] && continue   # already in the new format
    mkdir -p "$C3/lock9x_$PID"
    old=$(grep -c . "$R")
    t0=$(date +%s)
    if grep -q "^N .* a[0-9]*r[0-9]*$" "$N" 2>/dev/null; then
        DQ=$C3/cand9xq_2187_$PID.dat; OQ=$C3/cand9xq_2187_$PID.out; EQ=$C3/enum9xq_2187_$PID.log; RQ=$C3/res9xq_2187_$PID.txt
        rm -f "$DQ" "$OQ" "$EQ" "$RQ"
        timeout 14400 nice -n 10 gap -q -b -o "$MEM" -l ";$DIR/../gap" scripts/unit1a.g \
            -c "PORD := 2187; PID := $PID; NSAMPLE := 0; TAG := \"xq\";" "$C3/cand9.g" < /dev/null > "$C3/lad9xq_2187_$PID.log" 2>&1
        [ -s "$DQ" ] && nice -n 10 "$C3/enum9" "$DQ" "$N" > "$RQ" 2> "$EQ"
        t1=$(date +%s)
        if grep -q "^COUNT OK" "$EQ" 2>/dev/null; then
            mv "$D" "$O" "$E" "$R" "$OLD/"
            { cat "$OQ"; sed -n '/^#L/,$p' "$OLD/cand9x_2187_$PID.out"; } > "$O"
            mv "$DQ" "$D"; mv "$EQ" "$E"; mv "$RQ" "$R"; mv "$OQ" "$C3/lad9xq_2187_$PID.log" "$OLD/"
            rm -f "$C3/cand9xq_2187_$PID.smp"
            echo "$PID $old -> $(grep -c . "$R") $((t1 - t0)) q" >> "$LOG"
        else
            echo "$PID FAIL $((t1 - t0)) q" >> "$LOG"
        fi
    else
        mv "$N" "$E" "$R" "$OLD/"
        sh "$C3/run9.sh" "$PID" x "$MEM" > /dev/null 2>&1
        t1=$(date +%s)
        if grep -q "^COUNT OK" "$E" 2>/dev/null && [ "$(awk '/^C / && NF >= 20 {print NF; exit}' "$D")" = 29 ]; then
            echo "$PID $old -> $(grep -c . "$R") $((t1 - t0)) full" >> "$LOG"
        else
            echo "$PID FAIL $((t1 - t0)) full" >> "$LOG"
        fi
    fi
done < "$LIST"
echo "# done $(date -u +%H:%M)" >> "$LOG"
