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
# BATCH (default 1, from 2 December 2026; validation/stage2_batch/): Stage 1b and Stage 2 of a survivor
# of Stage 1a in the same GAP process (scripts/stage1b2_batch.g: the candidates of Stage 1a are computed
# once for both, and GAP is started once for CHUNK groups), with W1B workers and part files as in
# scripts/run_stage1b_par.sh, each process stopped after TB seconds (default 3600); a process which writes
# no line gives its first group to Stage 1b alone, as before.  Then Stage 2 of the survivors of Stage 1b
# still without a result in processes of B2 groups (scripts/stage2_batch.g, default 20, the same time
# limit), and only then one by one as before (the groups whose batch stopped, and those that fail).
# The results are those of the separate runs; the time per survivor of r3c3 falls from about 13 s to
# about 6 s.  BATCH=0: the loop as before.
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r3c4}
# (a family given by a name, e.g. q425 (validation/r4c3_425/run425.sh, from 8 December 2026), is passed to GAP as the
# string "<name>" with c = 0, as FS39_FamilyName expects)
case "$FAM" in
  r[0-9]*c[0-9]*) R=$(echo "$FAM" | sed 's/r\([0-9]*\)c.*/\1/'); C=$(echo "$FAM" | sed 's/.*c\([0-9]*\)/\1/') ;;
  *) R="\"$FAM\""; C=0 ;;
esac
case "$FAM" in r[0-9]*c[0-9]*) R1B="$R" ;; *) R1B="$FAM" ;; esac
OUTD="$DIR/data/stage1a/$FAM"; S1A="$DIR/data/stage1a/$FAM.txt"; S1B="$DIR/data/stage1b/$FAM.txt"
GRP="$DIR/data/groups/$FAM.txt"; UNF="$DIR/logs/stage2_unfinished.txt"
MEM2=${MEM2:-3g}; TLIMIT=${TLIMIT:-7200}; W1B=${W1B:-1}; W2=${W2:-1}
BATCH=${BATCH:-1}; CHUNK=${CHUNK:-40}; B2=${B2:-20}; TB=${TB:-3600}; MEM1B2=${MEM1B2:-4g}
mkdir -p "$DIR/data/stage1b" "$DIR/data/systems" "$DIR/logs" "$DIR/work/$FAM"; touch "$S1B" "$UNF"
cd "$DIR"
# Stage 1b and Stage 2 together (BATCH=1) for the survivors of Stage 1a without a line of Stage 1b
run_1b2() {
  # part files left by an interrupted run, with any number of workers, are merged first
  if ls "$DIR"/data/stage1b/${FAM}_part*of*.txt > /dev/null 2>&1; then
    cat "$DIR"/data/stage1b/${FAM}_part*of*.txt >> "$S1B"
    sort -s -t';' -k1,1n -u -o "$S1B" "$S1B"
    rm -f "$DIR"/data/stage1b/${FAM}_part*of*.txt
  fi
  k=1
  while [ "$k" -le "$W1B" ]; do
    (
      PART="$DIR/data/stage1b/${FAM}_part${k}of${W1B}.txt"; touch "$PART"
      while :; do
        IDS=$(awk -F';' -v k="$k" -v w="$W1B" 'FILENAME==ARGV[1] || FILENAME==ARGV[2] { done[$1]=1; next }
                $2=="survive" { n++; if ((n % w) + 1 == k && !($1 in done)) print $1 }' "$S1B" "$PART" "$S1A" | head -n "$CHUNK" | paste -sd, -)
        [ -z "$IDS" ] && break
        before=$(wc -l < "$PART")
        timeout "$TB" gap -q -b -o "$MEM1B2" -l ";$DIR/../../gap" "$DIR/scripts/stage1b2_batch.g" \
            -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage1b2Batch( '"$R"', '"$C"', [ '"$IDS"' ], "'"$PART"'" ); QUIT;' \
            > "$DIR/work/$FAM/stage1b2_part$k.run" 2>&1 < /dev/null
        after=$(wc -l < "$PART")
        if [ "$after" -le "$before" ]; then
          # no line: the first group in Stage 1b alone (scripts/stage1b.g, no time limit), as in run_stage1b_par.sh
          first=${IDS%%,*}
          gap -q -b -o "$MEM1B2" -l ";$DIR/../../gap" "$DIR/scripts/stage1b.g" \
              -c 'FS39_RunStage1b( '"$R"', '"$C"', [ '"$first"' ], "'"$PART"'" ); QUIT;' >> "$DIR/logs/stage1b_${FAM}_part$k.run" 2>&1 < /dev/null
          grep -q "^$first;" "$PART" || echo "$first;error;the GAP process ended without a result (memory limit $MEM1B2?)" >> "$PART"
        fi
      done
    ) &
    k=$((k + 1))
  done
  wait
  cat "$DIR"/data/stage1b/${FAM}_part*of${W1B}.txt >> "$S1B"
  sort -s -t';' -k1,1n -u -o "$S1B" "$S1B"
  rm -f "$DIR"/data/stage1b/${FAM}_part*of${W1B}.txt
}
while :; do
  ls "$OUTD"/u*.txt.gz > /dev/null 2>&1 || { sleep 300; continue; }
  # Stage 1a lines and survivor codes of the finished units
  zcat "$OUTD"/u*.txt.gz | awk -F';' '$2 != "reject"' | sort -t';' -k1,1n > "$S1A.tmp" && mv "$S1A.tmp" "$S1A"
  cat "$OUTD"/u*_codes.txt | sort -t';' -k1,1n > "$DIR/work/$FAM/codes_all.txt"
  # Stage 1b (with BATCH=1 together with Stage 2)
  awk -F';' 'FILENAME == ARGV[1] { done[$1] = 1; next } !($1 in done)' "$S1B" "$DIR/work/$FAM/codes_all.txt" > "$GRP"
  n1=$(wc -l < "$GRP")
  if [ "$n1" -gt 0 ]; then
    if [ "$BATCH" = 1 ]; then
      echo "1b+2: $n1 groups $(date -u)"
      run_1b2
    else
      echo "1b: $n1 groups $(date -u)"
      # (run_stage1b_par.sh takes the bare name of a named family and quotes it itself: R holds the quoted name
      # for the GAP calls; fixed 14 December 2026 after helper B found that BATCH=0 never wrote a line for p9)
      MEM=4g CHUNK=40 sh scripts/run_stage1b_par.sh "$R1B" "$C" "$W1B"
    fi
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
    if [ "$BATCH" = 1 ]; then
      # first B2 groups per GAP process (scripts/stage2_batch.g skips the groups with a result)
      k=1
      while [ "$k" -le "$W2" ]; do
        awk -v k="$k" -v w="$W2" '(NR % w) + 1 == k' "$DIR/work/$FAM/stage2_todo.txt" | paste -d, $(yes - | head -n "$B2") | while read -r ids; do
          ids=$(echo "$ids" | sed 's/,*$//')
          [ -z "$ids" ] && continue
          timeout "$TB" gap -q -b -o "$MEM2" -l ";$DIR/../../gap" "$DIR/scripts/stage2_batch.g" \
              -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2Batch( '"$R"', '"$C"', [ '"$ids"' ] ); QUIT;' \
              > "$DIR/work/$FAM/stage2_batch_$k.run" 2>&1 < /dev/null
        done &
        k=$((k + 1))
      done
      wait
    fi
    # W2 workers, each taking every W2-th group of the list (as in scripts/run_stage2_par.sh)
    k=1
    while [ "$k" -le "$W2" ]; do
      awk -v k="$k" -v w="$W2" '(NR % w) + 1 == k' "$DIR/work/$FAM/stage2_todo.txt" | while read -r i; do
        L="$FAM.$i"
        [ -s "logs/stage2_${L}_result.log" ] && continue
        timeout "$TLIMIT" gap -q -b -o "$MEM2" -l ";$DIR/../../gap" "$DIR/scripts/stage2.g" \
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
