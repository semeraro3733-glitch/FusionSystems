#!/bin/sh
# Stage 1a of the family p3 (9 December 2026, as ../c3gen/run9s.sh for p9): the groups of 3-class 3 with |P_2(S)| = 3 left over by the tier-1
# filter of this directory, in the units of units3s_manifest.txt (mkunits3s.py), by stage3.g (FS39_Run3Unit with the index offset).
# W workers (default 1) take the units of the manifest in order.  Results: data/stage1a/p3/u<i>.txt.gz (lines
# idx;<Stage 1a line>;ms) and data/stage1a/p3/u<i>_codes.txt (the survivors: idx;6561;PID;ord3p;code), the layout of
# the units of the families, so that scripts/helper_follow.sh p3 does Stage 1b and Stage 2.  A unit whose residual
# file changed since the manifest is not run (logged).  A unit whose GAP process stops keeps its lock and its partial
# file work/p3/u<i>.txt; remove the locks of units without a result before a new run, which then resumes.  A file
# run3s.stop in this directory stops the workers before their next unit.
#   usage: nohup sh validation/c3p3/run3s.sh [W] > /dev/null 2>&1 &
#          nohup sh validation/c3p3/run3s.sh W UNITLIST > /dev/null 2>&1 &   (from 9 December 2026: only the units in
#          the file UNITLIST, one number per line, in that order; e.g. for a helper session)
DIR=$(cd "$(dirname "$0")/../.." && pwd); C3="$DIR/validation/c3p3"; W=${1:-1}; LIST=${2:-}
FAM=p3; WORK="$DIR/work/$FAM"; OUTD="$DIR/data/stage1a/$FAM"; LOG="$DIR/logs/units_$FAM.log"; MAN="$C3/units3s_manifest.txt"
mkdir -p "$WORK/locks" "$OUTD" "$DIR/logs"
if [ -n "$LIST" ]; then
  # the manifest lines of the listed units, in the order of the list
  [ -s "$LIST" ] || { echo "run3s.sh: unit list $LIST is empty or missing" >&2; exit 1; }
  awk -F';' 'NR == FNR { if ($1 ~ /^[0-9]+$/ && !($1 in k)) k[$1] = ++n; next } ($1 in k) { print k[$1] ";" $0 }' "$LIST" "$MAN" \
    | sort -t';' -k1,1n | cut -d';' -f2- > "$WORK/manifest_list.txt"
  MAN="$WORK/manifest_list.txt"
fi
worker() {
  while IFS=';' read -r i pid first last off sha; do
    case "$i" in ''|\#*) continue ;; esac
    [ -e "$C3/run3s.stop" ] && break
    [ -f "$OUTD/u$i.txt.gz" ] && continue
    mkdir "$WORK/locks/u$i" 2>/dev/null || continue
    R="$C3/res3x_6561_$pid.txt"
    h=$(sha256sum < "$R" | cut -c1-64)
    if [ "$h" != "$sha" ]; then echo "u$i: res3x_6561_$pid.txt changed since the manifest $(date -u)" >> "$LOG"; continue; fi
    cd "$DIR"
    nice -n 10 gap -q -b -o 2g -l ";$DIR/../../gap" "$DIR/scripts/stage1a.g" -c "PORD := 6561; PID := $pid;" "$C3/stage3.g" \
        -c "FS39_Run3Unit( \"$R\", $first, $last, \"$WORK/u$i.txt\", \"$WORK/u${i}_codes.txt\", $off ); QUIT;" \
        >> "$WORK/u$i.run" 2>&1 < /dev/null
    if grep -q "^Error" "$WORK/u$i.run"; then echo "u$i: GAP error, see $WORK/u$i.run $(date -u)" >> "$LOG"; continue; fi
    nin=$((last - first + 1)); n=$(cut -d';' -f1 "$WORK/u$i.txt" 2>/dev/null | sort -u | wc -l)
    if [ "$n" -lt "$nin" ]; then echo "u$i: $n of $nin lines only, see $WORK/u$i.run $(date -u)" >> "$LOG"; continue; fi
    s=$(grep -c ';survive;' "$WORK/u$i.txt"); e=$(grep -c ';error;' "$WORK/u$i.txt")
    sort -t';' -k1,1n -u "$WORK/u$i.txt" | gzip -9 -c > "$OUTD/u$i.txt.gz.tmp" && mv "$OUTD/u$i.txt.gz.tmp" "$OUTD/u$i.txt.gz"
    # the survivors once each (a resumed unit can append a group twice; helper A, 9 December 2026)
    if [ -f "$WORK/u${i}_codes.txt" ]; then
      sort -t';' -k1,1n -u "$WORK/u${i}_codes.txt" > "$OUTD/u${i}_codes.txt.tmp" && \
        mv "$OUTD/u${i}_codes.txt.tmp" "$OUTD/u${i}_codes.txt" && rm -f "$WORK/u${i}_codes.txt"
    fi
    rm -f "$WORK/u$i.txt" "$WORK/u$i.run"
    echo "u$i: done (6561#$pid lines $first-$last, $n groups, $s survive, $e errors) $(date -u)" >> "$LOG"
  done < "$MAN"
}
k=1
while [ "$k" -le "$W" ]; do worker & sleep 3; k=$((k + 1)); done
wait
echo "$FAM: workers finished $(date -u)" >> "$LOG"
