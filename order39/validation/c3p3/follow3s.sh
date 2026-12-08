#!/bin/sh
# follow3s.sh [W [PERIOD]]: Stage 1a of the family p3 while the lanes of run3lane.sh run, 9 December 2026.  Every
# PERIOD seconds (default 1800): mkunits3s.py appends the finished parents with residual to units3s_manifest.txt, and
# run3s.sh W (default 1 worker) runs the units without a result (run3s.sh reads the manifest once, so it is started
# again in each round).  Stage 1b and Stage 2 are done by scripts/helper_follow.sh p3.  The loop ends when the file
# follow3s.stop exists in this directory, or after the first round in which all parents of parents3_all.txt are done.
#   nohup sh validation/c3p3/follow3s.sh 1 > /dev/null 2>&1 &
DIR=$(cd "$(dirname "$0")/../.." && pwd); C3="$DIR/validation/c3p3"; W=${1:-1}; PERIOD=${2:-1800}
LOG="$DIR/logs/units_p3.log"; LIST="$C3/parents3_all.txt"
cd "$DIR" || exit 1
mkdir -p "$DIR/logs"
while [ ! -e "$C3/follow3s.stop" ]; do
    nall=$(grep -c . "$LIST"); ndone=0
    while read -r p; do
        grep -q "^COUNT OK" "$C3/enum3x_6561_$p.log" 2>/dev/null && ndone=$((ndone + 1))
    done < "$LIST"
    echo "# round $(date -u +%d.%H:%M): $ndone of $nall parents done; $(python3 -I "$C3/mkunits3s.py" | tail -1)" >> "$LOG"
    sh "$C3/run3s.sh" "$W"
    [ "$ndone" -ge "$nall" ] && break
    sleep "$PERIOD"
done
echo "# follow3s ended $(date -u)" >> "$LOG"
