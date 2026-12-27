#!/bin/sh
# run3lane.sh LIST [TAG [MEM [K [PORD]]]]: as run3all.sh (the same lock directories lock3<TAG>_<PORD>_<PID>, log
# run3all<TAG>.log and stop files run3all.stop / run3all<LISTNAME>.stop), but the GAP step (cand3.g + ladder3.g) for
# K parents (default 8) in one GAP process, the two files read once per parent (GAP's start with scripts/unit1a.g
# costs about 12 s on the loaded machine, a third of the time of a typical parent), 9 December 2026.  Each parent
# then goes through run3.sh, which skips the GAP step if the batch gave its node file ("mass check ok") and otherwise
# runs it alone, and runs enum3 with the count check.  The log line of a parent has its share of the batch time.
# The output files are those of run3.sh (cand3.g resets the random sources for each parent, so a parent gives the same
# files in a batch as alone).
#   nohup sh validation/c3p3/run3lane.sh validation/c3p3/parents3_all.txt x 3g 8 > /dev/null 2>&1 &
LIST=$1; TAG=${2:-x}; MEM=${3:-3g}; K=${4:-8}; PORD=${5:-6561}
C3=$(cd "$(dirname "$0")" && pwd); DIR=$(cd "$C3/../.." && pwd)
LOG=$C3/run3all$TAG.log
LN=$(basename "$LIST" .txt)
cd "$DIR" || exit 1
take() {
    # the next K parents of LIST that are neither done nor locked, locked here
    n=0; out=""
    while read -r PID; do
        [ -z "$PID" ] && continue
        [ -d "$C3/lock3${TAG}_${PORD}_$PID" ] && continue
        grep -q "^COUNT OK" "$C3/enum3${TAG}_${PORD}_$PID.log" 2>/dev/null && continue
        mkdir "$C3/lock3${TAG}_${PORD}_$PID" 2>/dev/null || continue
        out="$out $PID"; n=$((n + 1))
        [ "$n" -ge "$K" ] && break
    done < "$LIST"
    echo "$out"
}
while :; do
    if [ -e "$C3/run3all.stop" ] || [ -e "$C3/run3all$LN.stop" ]; then echo "# $LN stopped $(date -u +%H:%M)" >> "$LOG"; exit 0; fi
    PIDS=$(take)
    [ -z "$PIDS" ] && break
    t0=$(date +%s)
    todo=""; nt=0
    for PID in $PIDS; do
        if ! grep -q "mass check ok" "$C3/cand3${TAG}_${PORD}_$PID.out" 2>/dev/null || [ ! -s "$C3/nodes3${TAG}_${PORD}_$PID.txt" ]; then
            rm -f "$C3/nodes3${TAG}_${PORD}_$PID.txt"; todo="$todo $PID"; nt=$((nt + 1))
        fi
    done
    if [ "$nt" -gt 0 ]; then
        GL=$(echo $todo | tr ' ' ',')
        timeout $((nt * 3600)) nice -n 10 gap -q -b -o "$MEM" -l ";$DIR/../../gap" scripts/unit1a.g \
            -c "PORD := $PORD; NSAMPLE := 0; NOQUIT := true; NOQUIT2 := true; TAG := \"$TAG\"; $GAPX for PID in [ $GL ] do Unbind( NODEFILE ); Read( \"$C3/cand3.g\" ); Read( \"$C3/ladder3.g\" ); od; QuitGap();" \
            < /dev/null > "$C3/lad3${TAG}_${PORD}_lane$$.log" 2>&1
    fi
    t1=$(date +%s); share=$(( (t1 - t0) / (nt > 0 ? nt : 1) ))
    for PID in $PIDS; do
        t2=$(date +%s)
        out=$(sh "$C3/run3.sh" "$PID" "$TAG" "$MEM" "$PORD" 2>&1 | tail -1)
        t3=$(date +%s)
        case " $todo " in *" $PID "*) s=$((share + t3 - t2)) ;; *) s=$((t3 - t2)) ;; esac
        if grep -q "^COUNT OK" "$C3/enum3${TAG}_${PORD}_$PID.log" 2>/dev/null; then
            exp=$(head -1 "$C3/enum3${TAG}_${PORD}_$PID.log" | sed 's/.*expected \([0-9]*\) orbits.*/\1/')
            echo "$PID $exp ok $(grep -c . "$C3/res3${TAG}_${PORD}_$PID.txt") $s" >> "$LOG"
        else
            echo "$PID FAIL $s $out" >> "$LOG"
        fi
    done
done
echo "# $LN done $(date -u +%H:%M)" >> "$LOG"
