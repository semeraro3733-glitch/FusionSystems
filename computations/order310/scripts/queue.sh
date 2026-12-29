#!/bin/sh
# queue.sh DIR NPROC [LIST]: runs all chunks named in LIST (default DIR/chunks.txt) whose log does not contain CHUNKEND, NPROC at a time.
# Start it in computations/order310/scripts.  It can be stopped and started again: an interrupted chunk is repeated from its beginning
# (every chunk starts with an empty output file).  FSGAP: the root path for GAP, if the scripts are used from another directory.
D=$1; N=$2; L=${3:-$1/chunks.txt}
while read c; do grep -q CHUNKEND "$D/$c.log" 2>/dev/null || echo "$c"; done < "$L" | xargs -P "$N" -I{} sh -c '(ulimit -v 12000000; exec gap -q -b -o 3g -l "${FSGAP:-;../../../gap}" "$1/$2.g" < /dev/null > "$1/$2.log" 2>&1); grep -q CHUNKEND "$1/$2.log" || echo "FAILED $2 $(date -u)" >> "$1/failed.txt"' sh "$D" {}
echo "QUEUE END $(date -u)" >> "$D/queue.log"
