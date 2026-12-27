#!/bin/sh
# Aut(S) by r6c3_9302/aut_ladder.g for the Stage 1a survivors of q9302 that are not yet in
# data/aut/q9302.txt, in W GAP processes on contiguous ranges (the stabilisers of the ladder
# prefixes are cached per process, and the indices are ordered by the level-3 representative);
# the part files are merged into data/aut/q9302.txt (resumable; 29 November 2026).
#   usage: sh r6c3_9302/run_aut_ladder.sh [W]
DIR=$(cd "$(dirname "$0")/.." && pwd)
W=${1:-2}; MEM=${MEM:-4g}
OUT="$DIR/data/aut/q9302.txt"
mkdir -p "$DIR/data/aut" "$DIR/logs"
touch "$OUT"
merge() {
  for f in "$DIR"/data/aut/q9302_part*.txt; do [ -e "$f" ] && cat "$f" >> "$OUT"; done
  sort -s -t';' -k1,1n -u -o "$OUT" "$OUT"
  rm -f "$DIR"/data/aut/q9302_part*.txt
}
merge
TODO=$(awk -F';' 'FILENAME==ARGV[1] { done[$1]=1; next } $2=="survive" && !($1 in done) { print $1 }' "$OUT" "$DIR/data/stage1a/q9302.txt")
N=$(echo "$TODO" | grep -c .)
[ "$N" -eq 0 ] && { echo "q9302: all Aut(S) records present"; exit 0; }
PER=$(( (N + W - 1) / W ))
k=1
for start in $(seq 1 "$PER" "$N"); do
  IDS=$(echo "$TODO" | sed -n "${start},$((start + PER - 1))p" | paste -sd, -)
  PART="$DIR/data/aut/q9302_part$k.txt"
  ( cd "$DIR" && gap -q -b -o $MEM -l ";$DIR/../../gap" r6c3_9302/aut_ladder.g \
      -c 'QL_Run( [ '"$IDS"' ], "'"$PART"'" ); QUIT;' > "$DIR/logs/aut_ladder_q9302_part$k.run" 2>&1 < /dev/null ) &
  k=$((k + 1))
done
wait
merge
echo "q9302: $(wc -l < "$OUT") Aut(S) records of $(grep -c ';survive;' "$DIR/data/stage1a/q9302.txt") survivors $(date -u)"
