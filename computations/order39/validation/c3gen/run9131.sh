#!/bin/sh
# 2187#9131 (328 132 998 descendants, |P_2(S)| = 9): tier 1 of validation/c3gen (enum9) on one chunk of the
# orbit ladder, for this session or a helper session.  The inputs are in validation/c3gen/data9131/ (the data file
# of cand9.g and the node file of ladder9.g, both compressed; chunks.txt gives the node range and the orbit count of
# each of the 8 chunks, pernode.txt the orbit count of each node).
#
# usage (from the order39 directory):  sh validation/c3gen/run9131.sh <chunk 1..8>
#
# Output in work/c9131/:
#   res_c<k>.txt   the U left by tier 1 ("R" lines, see the head of enum9.c), to be sent in the report
#   log_c<k>.txt   the statistics of enum9 (stderr)
#   done_c<k>.txt  one line when the chunk is finished:
#                  "c9131 chunk <k> nodes <a>..<b> orbits <n> expected <m> OK|MISMATCH residual <r> md5 <md5 of res>"
# The orbit count of the chunk must be the one in chunks.txt (OK).  enum9 is compiled from the current enum9.c into
# work/c9131/ (not validation/c3gen/enum9, which may be older).  About 6 CPU-hours per chunk at 542 us per U.
set -e
k=$1
case "$k" in [1-8]) ;; *) echo "usage: sh validation/c3gen/run9131.sh <chunk 1..8>" >&2; exit 1;; esac
C3=validation/c3gen
D=$C3/data9131
W=work/c9131
[ -f "$D/chunks.txt" ] || { echo "run from the order39 directory" >&2; exit 1; }
mkdir -p "$W"
set -- $(awk -v k="$k" '$1 == k { print $2, $3, $4 }' "$D/chunks.txt")
first=$1; last=$2; expect=$3
[ -x "$W/enum9" ] && [ "$W/enum9" -nt "$C3/enum9.c" ] && [ "$W/enum9" -nt "$C3/filt9.h" ] || \
    gcc -O2 -march=native -I "$C3" -o "$W/enum9" "$C3/enum9.c"
[ -s "$W/cand9x_2187_9131.dat" ] || gunzip -c "$D/cand9x_2187_9131.dat.gz" > "$W/cand9x_2187_9131.dat"
[ -s "$W/nodes9x_2187_9131.txt" ] || gunzip -c "$D/nodes9x_2187_9131.txt.gz" > "$W/nodes9x_2187_9131.txt"
( cd "$W" && md5sum -c "../../$D/md5.txt" ) > /dev/null || { echo "input files do not match data9131/md5.txt" >&2; exit 1; }
nice -n 10 "$W/enum9" "$W/cand9x_2187_9131.dat" "$W/nodes9x_2187_9131.txt" "$first" "$last" \
    > "$W/res_c$k.txt.tmp" 2> "$W/log_c$k.txt"
mv "$W/res_c$k.txt.tmp" "$W/res_c$k.txt"
n=$(sed -n "s/^2187#9131 nodes $first\.\.$last: orbits \([0-9]*\),.*/\1/p" "$W/log_c$k.txt")
ok=MISMATCH; [ "$n" = "$expect" ] && ok=OK
r=$(grep -c '^R ' "$W/res_c$k.txt" || true)
m=$(md5sum < "$W/res_c$k.txt" | cut -c1-32)
echo "c9131 chunk $k nodes $first..$last orbits $n expected $expect $ok residual $r md5 $m" > "$W/done_c$k.txt"
cat "$W/done_c$k.txt"
