#!/bin/sh
# Helper for the r3c4 family: Stage 1b and Stage 2 for the survivors of the units finished on this
# machine (scripts/run_units_helper.sh), on one core, so that they do not all fall to the first
# machine after the Stage 1a of the family.  In a loop:
#   * data/stage1a/<family>.txt from the finished units (the non-reject lines, as by
#     scripts/finish_units.sh, but only for the units here);
#   * Stage 1b (scripts/run_stage1b_par.sh with one worker) for the survivors of Stage 1a without
#     a line in data/stage1b/<family>.txt;
#   * Stage 2 for the survivors of Stage 1b without logs/stage2_<label>_result.log, each group in
#     its own GAP process exactly as in scripts/run_stage2_par.sh (MEM 3g, TLIMIT 7200 s); a group
#     without a result is recorded in logs/stage2_unfinished.txt, as there, and not tried again.
# The family file data/groups/<family>.txt is written before each step with just the groups that
# step needs (reading a family file of all survivors in every GAP process of Stage 2 would cost
# more than many of the groups); it is a working file and is not committed (scripts/finish_units.sh
# of the first machine writes the real one).
#   usage: nohup sh scripts/helper_follow.sh [family] >> logs/helper_follow.log 2>&1 &
# W1B (default 1): the number of Stage 1b workers; W2 (default 1): the number of Stage 2 groups computed
# at the same time (24 November 2026, for regions of r4c4 with many survivors; with the defaults the
# loop works as before).
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r3c4}
R=$(echo "$FAM" | sed 's/r\([0-9]*\)c.*/\1/'); C=$(echo "$FAM" | sed 's/.*c\([0-9]*\)/\1/')
OUTD="$DIR/data/stage1a/$FAM"; S1A="$DIR/data/stage1a/$FAM.txt"; S1B="$DIR/data/stage1b/$FAM.txt"
GRP="$DIR/data/groups/$FAM.txt"; UNF="$DIR/logs/stage2_unfinished.txt"
MEM2=${MEM2:-3g}; TLIMIT=${TLIMIT:-7200}; W1B=${W1B:-1}; W2=${W2:-1}
mkdir -p "$DIR/data/stage1b" "$DIR/data/systems" "$DIR/logs"; touch "$S1B" "$UNF"
cd "$DIR"
while :; do
  ls "$OUTD"/u*.txt.gz > /dev/null 2>&1 || { sleep 300; continue; }
  # Stage 1a lines and survivor codes of the finished units
  zcat "$OUTD"/u*.txt.gz | awk -F';' '$2 != "reject"' | sort -t';' -k1,1n > "$S1A.tmp" && mv "$S1A.tmp" "$S1A"
  cat "$OUTD"/u*_codes.txt | sort -t';' -k1,1n > "$DIR/work/$FAM/codes_all.txt"
  # Stage 1b
  awk -F';' 'FILENAME == ARGV[1] { done[$1] = 1; next } !($1 in done)' "$S1B" "$DIR/work/$FAM/codes_all.txt" > "$GRP"
  n1=$(wc -l < "$GRP")
  if [ "$n1" -gt 0 ]; then
    echo "1b: $n1 groups $(date -u)"
    MEM=4g CHUNK=40 sh scripts/run_stage1b_par.sh "$R" "$C" "$W1B"
  fi
  # Stage 2
  awk -F';' '$2 == "survive" { print $1 }' "$S1B" | while read -r i; do
    L="$FAM.$i"
    [ -s "logs/stage2_${L}_result.log" ] && continue
    grep -q "^$L;" "$UNF" && continue
    echo "$i"
  done > "$DIR/work/$FAM/stage2_todo.txt"
  n2=$(wc -l < "$DIR/work/$FAM/stage2_todo.txt")
  if [ "$n2" -gt 0 ]; then
    echo "2: $n2 groups $(date -u)"
    awk -F';' 'FILENAME == ARGV[1] { want[$1] = 1; next } ($1 in want)' "$DIR/work/$FAM/stage2_todo.txt" "$DIR/work/$FAM/codes_all.txt" > "$GRP"
    # W2 workers, each taking every W2-th group of the list (as in scripts/run_stage2_par.sh)
    k=1
    while [ "$k" -le "$W2" ]; do
      awk -v k="$k" -v w="$W2" '(NR % w) + 1 == k' "$DIR/work/$FAM/stage2_todo.txt" | while read -r i; do
        L="$FAM.$i"
        timeout "$TLIMIT" gap -q -b -o "$MEM2" -l ";$DIR/../gap" "$DIR/scripts/stage2.g" \
            -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2( '"$R"', '"$C"', '"$i"' ); QUIT;' > "$DIR/logs/stage2_${L}.run" 2>&1 < /dev/null
        rc=$?
        if [ -s "logs/stage2_${L}_result.log" ]; then
          rm -f "$DIR/logs/stage2_${L}.run"
        else
          echo "$L;rc=$rc;$(tail -n 1 "$DIR/logs/stage2_${L}.log" 2>/dev/null | cut -c1-120)" >> "$UNF"
        fi
      done &
      k=$((k + 1))
    done
    wait
  fi
  [ "$n1" -eq 0 ] && [ "$n2" -eq 0 ] && sleep 600
done
