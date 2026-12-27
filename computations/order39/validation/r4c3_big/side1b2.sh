#!/bin/sh
# Side worker K of N for Stage 1b and Stage 2 of a family (13 December 2026, for the q453 backlog: 4308 Stage 1a
# survivors without a Stage 1b line, about 10-20 s of CPU each, while the single worker of scripts/helper_follow.sh got
# about a tenth of a core).  As a worker of the follow loop: the survivors of data/stage1a/<fam>.txt without a Stage 1b
# line, every N-th one (the K-th class), in chunks of CHUNK groups, each chunk in one GAP process of
# scripts/stage1b2_batch.g (time limit TB, memory limit MEM); the Stage 1b lines go to the part file
# data/stage1b/<fam>_part<K>of<N>.txt, which the follow loop merges into data/stage1b/<fam>.txt when it starts its next
# pass, and the Stage 2 results to logs/stage2_<fam>.<idx>_result.log as usual.  A group counts as done when it has a
# line in data/stage1b/<fam>.txt or in any part file of the family.  Run it while the follow loop of the family is
# stopped (it does not see these part files), and start the loop again when the workers have finished: its first pass
# merges the part files and does what is left (new survivors, errors, Stage 2 of survivors without a result).
# A file work/<fam>/side1b2.stop stops the workers before their next chunk.
# (13 December 2026, 17:40 UTC) SKIP=<file>: the groups listed in that file (one number per line) count as done, so
# that a block given to a helper session is left out (q453: the units 13-21, IDs 30059-39352, to helper C).
#   usage: nohup setsid sh validation/r4c3_big/side1b2.sh FAM K N > /dev/null 2>&1 &
DIR=$(cd "$(dirname "$0")/../.." && pwd)
FAM=$1; K=$2; N=$3
CHUNK=${CHUNK:-20}; TB=${TB:-3600}; MEM=${MEM:-4g}
case "$FAM" in
  r[0-9]*c[0-9]*) R=$(echo "$FAM" | sed 's/r\([0-9]*\)c.*/\1/'); C=$(echo "$FAM" | sed 's/.*c\([0-9]*\)/\1/') ;;
  *) R="\"$FAM\""; C=0 ;;
esac
S1A="$DIR/data/stage1a/$FAM.txt"; S1B="$DIR/data/stage1b/$FAM.txt"
PART="$DIR/data/stage1b/${FAM}_part${K}of${N}.txt"; LOG="$DIR/logs/side1b2_$FAM.log"
mkdir -p "$DIR/work/$FAM"; touch "$PART" "$S1B"
cd "$DIR" || exit 1
echo "side worker $K of $N: start $(date -u)" >> "$LOG"
while :; do
  [ -f "$DIR/work/$FAM/side1b2.stop" ] && { echo "side worker $K of $N: stop file $(date -u)" >> "$LOG"; break; }
  IDS=$(cat "$S1B" "$DIR"/data/stage1b/${FAM}_part*of*.txt ${SKIP:+"$SKIP"} 2>/dev/null | awk -F';' -v k="$K" -v w="$N" \
          'FILENAME == "-" { done[$1] = 1; next } $2 == "survive" { n++; if ((n % w) + 1 == k && !($1 in done)) print $1 }' - "$S1A" \
        | head -n "$CHUNK" | paste -sd, -)
  [ -z "$IDS" ] && { echo "side worker $K of $N: nothing left $(date -u)" >> "$LOG"; break; }
  before=$(wc -l < "$PART")
  timeout "$TB" gap -q -b -o "$MEM" -l ";$DIR/../../gap" "$DIR/scripts/stage1b2_batch.g" \
      -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage1b2Batch( '"$R"', '"$C"', [ '"$IDS"' ], "'"$PART"'" ); QUIT;' \
      > "$DIR/work/$FAM/side1b2_part$K.run" 2>&1 < /dev/null
  after=$(wc -l < "$PART")
  echo "side worker $K of $N: $((after - before)) lines, $(date -u)" >> "$LOG"
  if [ "$after" -le "$before" ]; then
    # no line: the first group in Stage 1b alone (no time limit), as in scripts/helper_follow.sh
    first=${IDS%%,*}
    gap -q -b -o "$MEM" -l ";$DIR/../../gap" "$DIR/scripts/stage1b.g" \
        -c 'FS39_RunStage1b( '"$R"', '"$C"', [ '"$first"' ], "'"$PART"'" ); QUIT;' >> "$DIR/logs/stage1b_${FAM}_side$K.run" 2>&1 < /dev/null
    grep -q "^$first;" "$PART" || echo "$first;error;the GAP process ended without a result (memory limit $MEM?)" >> "$PART"
  fi
done
