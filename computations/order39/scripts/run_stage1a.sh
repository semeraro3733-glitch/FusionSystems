#!/bin/sh
# Stage 1a for one family of groups of order 3^9 in W parallel GAP processes
# (worker k treats the indices k, k+W, k+2W, ... of data/groups/r<rank>c<pclass>.txt
# and appends to data/stage1a/r<rank>c<pclass>_part<k>of<W>.txt).  Resumable: a
# worker continues after the last index of its part file.  Each GAP process
# treats at most CHUNK indices and is then restarted (bounded memory).
#   usage: sh scripts/run_stage1a.sh rank pclass [W]      (MEM: memory limit of a GAP process, default 2g;
#                                                           CHUNK: default 1500)
DIR=$(cd "$(dirname "$0")/.." && pwd)
R=$1; C=$2; W=${3:-3}; MEM=${MEM:-2g}; CHUNK=${CHUNK:-1500}
FAM="r${R}c${C}"
N=$(wc -l < "$DIR/data/groups/$FAM.txt")
mkdir -p "$DIR/data/stage1a" "$DIR/logs"
worker() {
  k=$1
  OUT="$DIR/data/stage1a/${FAM}_part${k}of${W}.txt"
  while :; do
    done_lines=0; [ -f "$OUT" ] && done_lines=$(wc -l < "$OUT")
    a=$((k + W * done_lines))
    [ "$a" -gt "$N" ] && break
    b=$((a + W * (CHUNK - 1)))
    gap -q -b -o $MEM -l ";$DIR/../../gap" "$DIR/scripts/stage1a.g" \
        -c 'FS39_RunStage1a( '"$R"', '"$C"', '"$a"', '"$W"', '"$b"', "'"$OUT"'" ); QUIT;' >> "$DIR/logs/stage1a_${FAM}_part${k}of${W}.run" 2>&1 < /dev/null
    new_lines=0; [ -f "$OUT" ] && new_lines=$(wc -l < "$OUT")
    # no progress (an error at the start of a chunk): stop instead of looping
    [ "$new_lines" -le "$done_lines" ] && { echo "worker $k of $FAM: no progress at index $a" >> "$DIR/logs/stage1a_${FAM}.err"; break; }
  done
}
for k in $(seq 1 "$W"); do worker "$k" & done
wait
cat "$DIR"/data/stage1a/${FAM}_part*of${W}.txt | sort -t';' -k1,1n > "$DIR/data/stage1a/$FAM.txt"
echo "$FAM: $(wc -l < "$DIR/data/stage1a/$FAM.txt") of $N groups" >> "$DIR/logs/stage1a_done.txt"
