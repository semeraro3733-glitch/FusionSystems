#!/bin/sh
# Stage 1a with the watchdog of run_stage1a_wd.sh for a family given by its name (group file
# data/groups/<name>.txt, e.g. q9302): W processes, each taking every W-th group in chunks.
#   usage: sh scripts/run_stage1a_named.sh name [W]       (MEM default 2g, CHUNK 1500, STALL 1200)
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=$1; W=${2:-3}; MEM=${MEM:-2g}; CHUNK=${CHUNK:-1500}; STALL=${STALL:-1200}
N=$(wc -l < "$DIR/data/groups/$FAM.txt")
mkdir -p "$DIR/data/stage1a" "$DIR/logs"
lines() { if [ -f "$1" ]; then wc -l < "$1"; else echo 0; fi; }
worker() {
  k=$1
  OUT="$DIR/data/stage1a/${FAM}_part${k}of${W}.txt"
  while :; do
    done_lines=$(lines "$OUT")
    a=$((k + W * done_lines))
    [ "$a" -gt "$N" ] && break
    b=$((a + W * (CHUNK - 1)))
    gap -q -b -o $MEM -l ";$DIR/../../gap" "$DIR/scripts/stage1a.g" \
        -c 'FS39_RunStage1a( "'"$FAM"'", 0, '"$a"', '"$W"', '"$b"', "'"$OUT"'" ); QUIT;' >> "$DIR/logs/stage1a_${FAM}_part${k}of${W}.run" 2>&1 < /dev/null &
    pid=$!
    last=$done_lines; idle=0
    while kill -0 $pid 2>/dev/null; do
      sleep 20
      cur=$(lines "$OUT")
      if [ "$cur" -gt "$last" ]; then last=$cur; idle=0; else idle=$((idle + 20)); fi
      if [ "$idle" -ge "$STALL" ]; then
        kill $pid 2>/dev/null; sleep 2; kill -9 $pid 2>/dev/null
        echo "$((k + W * cur));error;timeout after $STALL s" >> "$OUT"
        break
      fi
    done
    wait $pid 2>/dev/null
    new_lines=$(lines "$OUT")
    if [ "$new_lines" -le "$done_lines" ]; then
      # the process ended without a result for its first index (memory limit?)
      echo "$a;error;the GAP process ended without a result" >> "$OUT"
    fi
  done
}
for k in $(seq 1 "$W"); do worker "$k" & done
wait
cat "$DIR"/data/stage1a/${FAM}_part*of${W}.txt | sort -t';' -k1,1n > "$DIR/data/stage1a/$FAM.txt"
echo "$FAM: $(wc -l < "$DIR/data/stage1a/$FAM.txt") of $N groups" >> "$DIR/logs/stage1a_done.txt"
