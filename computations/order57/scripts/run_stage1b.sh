#!/bin/sh
# Stage 1b over the survivors of Stage 1a (data/stage1a.txt), NPROC groups at
# a time, one GAP process per group (resumable: the ids with a result in
# data/stage1b/<id>.txt are skipped).  Output: data/stage1b.txt.
#   usage: sh scripts/run_stage1b.sh [NPROC] [id ...]      (P, N, FSDIR, MEM from the environment)
DIR=$(cd "$(dirname "$0")/.." && pwd)
NPROC=${1:-4}; [ $# -gt 0 ] && shift
P=${P:-5}; N=${N:-7}; FSDIR=${FSDIR:-$DIR}; MEM=${MEM:-3g}
export P N FSDIR MEM DIR
mkdir -p "$FSDIR/data/stage1b" "$FSDIR/logs"
if [ $# -gt 0 ]; then ids="$*"; else ids=$(awk -F';' '$2=="survive"{print $1}' "$FSDIR/data/stage1a.txt"); fi
echo $ids | tr ' ' '\n' | xargs -P "$NPROC" -I{} sh -c '
  id={}
  [ -s "$FSDIR/data/stage1b/$id.txt" ] && exit 0
  gap -q -b -o $MEM -l ";$DIR/../../gap" -c "FS76_P := $P; FS76_N := $N; FS76_DIR := \"$FSDIR\";" "$DIR/scripts/stage1b.g" \
      -c "FS76_Stage1bOne( $id, FS76_Path( \"data/stage1b/$id.txt\" ) ); QUIT;" > "$FSDIR/logs/stage1b_$id.log" 2>&1 < /dev/null
  [ -s "$FSDIR/data/stage1b/$id.txt" ] || echo "$id;error;see logs/stage1b_$id.log" > "$FSDIR/data/stage1b/$id.err"
'
cat "$FSDIR"/data/stage1b/[0-9]*.txt | sort -t';' -k1 -n > "$FSDIR/data/stage1b.txt"
