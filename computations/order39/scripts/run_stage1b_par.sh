#!/bin/sh
# Stage 1b for the survivors of Stage 1a of one family in W parallel GAP processes
# (run_stage1b.sh is sequential): the survivors not yet in data/stage1b/<family>.txt
# are dealt out to W workers, which write part files; these are appended to the
# output at the end.
#   usage: sh scripts/run_stage1b_par.sh rank pclass [W]      (MEM default 4g, CHUNK default 40)
#          sh scripts/run_stage1b_par.sh name 0 [W]           (a family given by its name, e.g. q9302)
DIR=$(cd "$(dirname "$0")/.." && pwd)
R=$1; C=$2; W=${3:-3}; MEM=${MEM:-4g}; CHUNK=${CHUNK:-40}
case "$R" in *[!0-9]*) FAM="$R"; RG="\"$R\""; C=0 ;; *) FAM="r${R}c${C}"; RG="$R" ;; esac
IN="$DIR/data/stage1a/$FAM.txt"; OUT="$DIR/data/stage1b/$FAM.txt"
mkdir -p "$DIR/data/stage1b" "$DIR/logs"
touch "$OUT"
# part files left by an interrupted run, with any number of workers, are merged first (one line per
# index; 24 November 2026), so that a run with another number of workers neither computes their
# groups again nor merges them a second time later
if ls "$DIR"/data/stage1b/${FAM}_part*of*.txt > /dev/null 2>&1; then
  cat "$DIR"/data/stage1b/${FAM}_part*of*.txt >> "$OUT"
  sort -s -t';' -k1,1n -u -o "$OUT" "$OUT"
  rm -f "$DIR"/data/stage1b/${FAM}_part*of*.txt
fi
worker() {
  k=$1
  PART="$DIR/data/stage1b/${FAM}_part${k}of${W}.txt"
  touch "$PART"
  while :; do
    IDS=$(awk -F';' -v k="$k" -v w="$W" 'FILENAME==ARGV[1] || FILENAME==ARGV[2] { done[$1]=1; next }
            $2=="survive" { n++; if ((n % w) + 1 == k && !($1 in done)) print $1 }' "$OUT" "$PART" "$IN" | head -n "$CHUNK" | paste -sd, -)
    [ -z "$IDS" ] && break
    before=$(wc -l < "$PART")
    gap -q -b -o $MEM -l ";$DIR/../../gap" "$DIR/scripts/stage1b.g" \
        -c 'FS39_RunStage1b( '"$RG"', '"$C"', [ '"$IDS"' ], "'"$PART"'" ); QUIT;' >> "$DIR/logs/stage1b_${FAM}_part${k}.run" 2>&1 < /dev/null
    after=$(wc -l < "$PART")
    if [ "$after" -le "$before" ]; then
      first=${IDS%%,*}
      echo "$first;error;the GAP process ended without a result (memory limit $MEM?)" >> "$PART"
    fi
  done
}
for k in $(seq 1 "$W"); do worker "$k" & done
wait
cat "$DIR"/data/stage1b/${FAM}_part*of${W}.txt >> "$OUT"
sort -s -t';' -k1,1n -u -o "$OUT" "$OUT"
rm -f "$DIR"/data/stage1b/${FAM}_part*of${W}.txt
echo "$FAM: Stage 1b done, $(grep -c ';survive;' "$OUT") survivors of $(grep -c ';survive;' "$IN")" >> "$DIR/logs/stage1b_done.txt"
