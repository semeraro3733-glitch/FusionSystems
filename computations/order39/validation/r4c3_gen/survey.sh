#!/bin/sh
# usage: sh validation/r4c3_gen/survey.sh ATT LISTF OUTF TIMEOUT UNIT1A   (absolute paths for the files)
# The generation of the descendants of the parents in LISTF (lines k;order;id;descendants) by FS39_PqDescendantsSeeded
# of UNIT1A (a version of scripts/unit1a.g) with FS39_GenAttempt = ATT, one GAP process for many parents (survey.g);
# when OUTF does not grow for TIMEOUT seconds, the process is stopped, the parent gets the line "k;hang;;;;TIMEOUT"
# and a new process continues with the next parent (2 December 2026).
ATT=$1; LISTF=$2; OUTF=$3; TO=$4; U1A=$5; CURF="$OUTF.cur"
DIR=$(cd "$(dirname "$0")/../.." && pwd); cd "$DIR"
while ! grep -q '^END' "$OUTF" 2>/dev/null; do
  nice -n 5 gap -q -b -o 3g -l ";$DIR/../../gap" scripts/unit1a.g -c "ATT := $ATT; LISTF := \"$LISTF\"; OUTF := \"$OUTF\"; CURF := \"$CURF\"; UNIT1A := \"$U1A\";" "$DIR/validation/r4c3_gen/survey.g" < /dev/null > "$OUTF.log" 2>&1 &
  pid=$!
  last=$(wc -l < "$OUTF" 2>/dev/null || echo 0); idle=0
  while kill -0 $pid 2>/dev/null; do
    sleep 5
    cur=$(wc -l < "$OUTF" 2>/dev/null || echo 0)
    if [ "$cur" -gt "$last" ]; then last=$cur; idle=0; else idle=$((idle + 5)); fi
    if [ "$idle" -ge "$TO" ]; then
      kill $pid; sleep 1; kill -9 $pid 2>/dev/null
      k=$(cat "$CURF"); echo "$k;hang;;;;$TO" >> "$OUTF"; break
    fi
  done
  wait $pid 2>/dev/null
  if ! grep -q '^END' "$OUTF" && [ "$idle" -lt "$TO" ]; then k=$(cat "$CURF"); echo "$k;error;;;;" >> "$OUTF"; fi
done
