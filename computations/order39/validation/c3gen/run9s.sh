#!/bin/sh
# Stage 1a of the family p9 (8 December 2026): the groups of 3-class 3 with |P_2(S)| = 9 left over by the tier-1
# filter, in the units of units9s_manifest.txt (mkunits9s.py), by stage9.g (FS39_Run9Unit with the index offset).
# W workers (default 1) take the units of the manifest in order.  Results: data/stage1a/p9/u<i>.txt.gz (lines
# idx;<Stage 1a line>;ms) and data/stage1a/p9/u<i>_codes.txt (the survivors: idx;2187;PID;ord3p;code), the layout of
# the units of the families, so that scripts/helper_follow.sh p9 does Stage 1b and Stage 2.  A unit whose residual
# file changed since the manifest is not run (logged).  A unit whose GAP process stops keeps its lock and its partial
# file work/p9/u<i>.txt; remove the locks of units without a result before a new run, which then resumes.  A file
# run9s.stop in this directory stops the workers before their next unit.
#   usage: nohup sh validation/c3gen/run9s.sh [W] > /dev/null 2>&1 &
#          nohup sh validation/c3gen/run9s.sh W UNITLIST > /dev/null 2>&1 &   (from 9 December 2026: only the units in
#          the file UNITLIST, one number per line, in that order; e.g. for a helper session)
# From 9 December 2026 (about 07:00 UTC), with PRE1B=1 (the default): stage9b.g (FS39_Run9UnitB) instead of
# FS39_Run9Unit, i.e. Stage 1a and, for each survivor, the prefilter of Stage 1b (scripts/stage1b.g) in the same
# process, as validation/r4c3_425/run425.sh does for q425 (validation/c3gen/stage9b_check/README.md); its rejections
# (work/p9/u<i>_pre1b.txt, lines of Stage 1b) become data/stage1b/p9_partu<i>of1.txt when the unit is done, which
# scripts/helper_follow.sh p9 merges into data/stage1b/p9.txt as a part file of its own.  PRE1B=0: as before.
DIR=$(cd "$(dirname "$0")/../.." && pwd); C3="$DIR/validation/c3gen"; W=${1:-1}; LIST=${2:-}; PRE1B=${PRE1B:-1}
FAM=p9; WORK="$DIR/work/$FAM"; OUTD="$DIR/data/stage1a/$FAM"; LOG="$DIR/logs/units_$FAM.log"; MAN="$C3/units9s_manifest.txt"
mkdir -p "$WORK/locks" "$OUTD" "$DIR/logs" "$DIR/data/stage1b"
if [ -n "$LIST" ]; then
  # the manifest lines of the listed units, in the order of the list (in a file of this run only: from 9 December
  # 2026, 05:46 UTC; a second run with a list used to overwrite the file that the workers of the first were reading)
  [ -s "$LIST" ] || { echo "run9s.sh: unit list $LIST is empty or missing" >&2; exit 1; }
  ML="$WORK/manifest_list.$$.txt"
  awk -F';' 'NR == FNR { if ($1 ~ /^[0-9]+$/ && !($1 in k)) k[$1] = ++n; next } ($1 in k) { print k[$1] ";" $0 }' "$LIST" "$MAN" \
    | sort -t';' -k1,1n | cut -d';' -f2- > "$ML"
  MAN="$ML"
fi
worker() {
  while IFS=';' read -r i pid first last off sha; do
    case "$i" in ''|\#*) continue ;; esac
    [ -e "$C3/run9s.stop" ] && break
    [ -f "$OUTD/u$i.txt.gz" ] && continue
    # (from 9 December 2026) units recorded from the reports of the helper sessions, and units listed in
    # work/p9/skip.txt (local to this machine, not in git; scripts/restart.sh writes it from the unit lists given to
    # helper sessions), are not computed here
    grep -q "^A $i " "$DIR/data/helpers/p9.txt" 2>/dev/null && continue
    grep -qx "$i" "$WORK/skip.txt" 2>/dev/null && continue
    mkdir "$WORK/locks/u$i" 2>/dev/null || continue
    R="$C3/res9x_2187_$pid.txt"
    h=$(sha256sum < "$R" | cut -c1-64)
    if [ "$h" != "$sha" ]; then echo "u$i: res9x_2187_$pid.txt changed since the manifest $(date -u)" >> "$LOG"; continue; fi
    cd "$DIR"
    if [ "$PRE1B" = 1 ]; then
      nice -n 10 gap -q -b -o 3g -l ";$DIR/../../gap" "$DIR/scripts/stage1b2_batch.g" -c "PORD := 2187; PID := $pid;" "$C3/stage9.g" \
          "$C3/stage9b.g" -c "FS39_Run9UnitB( \"$R\", $first, $last, \"$WORK/u$i.txt\", \"$WORK/u${i}_codes.txt\", \"$WORK/u${i}_pre1b.txt\", $off ); QUIT;" \
          >> "$WORK/u$i.run" 2>&1 < /dev/null
    else
      nice -n 10 gap -q -b -o 2g -l ";$DIR/../../gap" "$DIR/scripts/stage1a.g" -c "PORD := 2187; PID := $pid;" "$C3/stage9.g" \
          -c "FS39_Run9Unit( \"$R\", $first, $last, \"$WORK/u$i.txt\", \"$WORK/u${i}_codes.txt\", $off ); QUIT;" \
          >> "$WORK/u$i.run" 2>&1 < /dev/null
    fi
    if grep -q "^Error" "$WORK/u$i.run"; then echo "u$i: GAP error, see $WORK/u$i.run $(date -u)" >> "$LOG"; continue; fi
    nin=$((last - first + 1)); n=$(cut -d';' -f1 "$WORK/u$i.txt" 2>/dev/null | sort -u | wc -l)
    if [ "$n" -lt "$nin" ]; then echo "u$i: $n of $nin lines only, see $WORK/u$i.run $(date -u)" >> "$LOG"; continue; fi
    s=$(grep -c ';survive;' "$WORK/u$i.txt"); e=$(grep -c ';error;' "$WORK/u$i.txt"); p=0
    # the rejections of the prefilter of Stage 1b first, so that they are there when the survivors become visible
    if [ -s "$WORK/u${i}_pre1b.txt" ]; then
      p=$(cut -d';' -f1 "$WORK/u${i}_pre1b.txt" | sort -u | wc -l)
      sort -t';' -k1,1n -u "$WORK/u${i}_pre1b.txt" > "$DIR/data/stage1b/p9_partu${i}of1.txt.tmp" && \
        mv "$DIR/data/stage1b/p9_partu${i}of1.txt.tmp" "$DIR/data/stage1b/p9_partu${i}of1.txt"
    fi
    sort -t';' -k1,1n -u "$WORK/u$i.txt" | gzip -9 -c > "$OUTD/u$i.txt.gz.tmp" && mv "$OUTD/u$i.txt.gz.tmp" "$OUTD/u$i.txt.gz"
    # the survivors once each (a resumed unit can append a group twice; helper A, 9 December 2026)
    if [ -f "$WORK/u${i}_codes.txt" ]; then
      sort -t';' -k1,1n -u "$WORK/u${i}_codes.txt" > "$OUTD/u${i}_codes.txt.tmp" && \
        mv "$OUTD/u${i}_codes.txt.tmp" "$OUTD/u${i}_codes.txt" && rm -f "$WORK/u${i}_codes.txt"
    fi
    rm -f "$WORK/u$i.txt" "$WORK/u$i.run" "$WORK/u${i}_pre1b.txt"
    echo "u$i: done (2187#$pid lines $first-$last, $n groups, $s survive, $p of them rejected by the prefilter of Stage 1b, $e errors) $(date -u)" >> "$LOG"
  done < "$MAN"
}
k=1
while [ "$k" -le "$W" ]; do worker & sleep 3; k=$((k + 1)); done
wait
[ -n "$LIST" ] && rm -f "$ML"
echo "$FAM: workers finished $(date -u)" >> "$LOG"
