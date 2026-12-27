#!/bin/sh
# Stage 1b for the survivors of Stage 1a of one family (data/stage1a/r<rank>c<pclass>.txt),
# in chunks of CHUNK groups per GAP process; output data/stage1b/r<rank>c<pclass>.txt.
# Resumable: indices already in the output are skipped.
#   usage: sh scripts/run_stage1b.sh rank pclass       (MEM default 4g, CHUNK default 40)
DIR=$(cd "$(dirname "$0")/.." && pwd)
R=$1; C=$2; MEM=${MEM:-4g}; CHUNK=${CHUNK:-40}
FAM="r${R}c${C}"
IN="$DIR/data/stage1a/$FAM.txt"; OUT="$DIR/data/stage1b/$FAM.txt"
mkdir -p "$DIR/data/stage1b" "$DIR/logs"
touch "$OUT"
while :; do
  IDS=$(awk -F';' 'FILENAME==ARGV[1] { done[$1]=1; next } $2=="survive" && !($1 in done) { print $1 }' "$OUT" "$IN" | head -n "$CHUNK" | paste -sd, -)
  [ -z "$IDS" ] && break
  before=$(wc -l < "$OUT")
  gap -q -b -o $MEM -l ";$DIR/../../gap" "$DIR/scripts/stage1b.g" \
      -c 'FS39_RunStage1b( '"$R"', '"$C"', [ '"$IDS"' ], "'"$OUT"'" ); QUIT;' >> "$DIR/logs/stage1b_${FAM}.run" 2>&1 < /dev/null
  after=$(wc -l < "$OUT")
  if [ "$after" -le "$before" ]; then
    # the first group of the chunk killed the process (memory): record it and go on
    first=${IDS%%,*}
    echo "$first;error;the GAP process ended without a result (memory limit $MEM?)" >> "$OUT"
  fi
done
echo "$FAM: Stage 1b done, $(grep -c ';survive;' "$OUT") survivors of $(grep -c ';survive;' "$IN")" >> "$DIR/logs/stage1b_done.txt"
