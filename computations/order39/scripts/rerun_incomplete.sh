#!/bin/sh
# Stage 2 again for the groups whose result is INCOMPLETE because the enumeration of the
# automizer candidates of some candidate was beyond the bounds of the package ("too large for
# the enumeration of automizer candidates"), with the present scripts (scripts/pattern32.g
# settles some of these candidates).  The old files go to logs/superseded/; a group is redone
# only once (logs/superseded/stage2_<label>_result.log exists afterwards), and a rerun which
# was interrupted (old files moved, no new result) is started again.  Sequential.
#   usage: sh scripts/rerun_incomplete.sh [family ...]       (default: all families)
DIR=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$DIR/logs/superseded"
FAMS="$*"
[ -z "$FAMS" ] && FAMS=$( { ls "$DIR"/logs/stage2_r*c*.*_result.log "$DIR"/logs/superseded/stage2_r*c*.*_result.log; } 2>/dev/null | sed 's|.*/stage2_\(r[0-9]*c[0-9]*\)\..*|\1|' | sort -u)
rerun() {
  FAM=$1; L=$2
  R=$(echo "$FAM" | sed 's/r\([0-9]*\)c.*/\1/'); C=$(echo "$FAM" | sed 's/.*c\([0-9]*\)/\1/'); i=${L#$FAM.}
  sh "$DIR/scripts/run_stage2.sh" "$R" "$C" "$i"
  echo "$L: $(cat "$DIR/logs/stage2_${L}_result.log" 2>/dev/null) (was: $(cut -d';' -f1,2,5 "$DIR/logs/superseded/stage2_${L}_result.log")) $(date -u)" >> "$DIR/logs/rerun_incomplete.txt"
}
for FAM in $FAMS; do
  # interrupted reruns
  for f in "$DIR"/logs/superseded/stage2_$FAM.*_result.log; do
    [ -e "$f" ] || continue
    L=$(basename "$f" _result.log); L=${L#stage2_}
    [ -s "$DIR/logs/stage2_${L}_result.log" ] || rerun "$FAM" "$L"
  done
  # new ones
  for f in $(grep -l 'INCOMPLETE' "$DIR"/logs/stage2_$FAM.*_result.log 2>/dev/null); do
    L=$(basename "$f" _result.log); L=${L#stage2_}
    [ -e "$DIR/logs/superseded/stage2_${L}_result.log" ] && continue
    grep -q 'too large for the enumeration of automizer candidates' "$DIR/logs/stage2_$L.log" 2>/dev/null || continue
    for g in "$DIR/logs/stage2_$L.log" "$DIR/logs/stage2_${L}_result.log" "$DIR/logs/stage2_${L}_ckpt.txt" "$DIR/logs/stage2_$L.run"; do
      [ -e "$g" ] && mv "$g" "$DIR/logs/superseded/"
    done
    rerun "$FAM" "$L"
  done
done
