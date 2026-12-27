#!/bin/sh
# The rows of the table of t-closures of GL_6(5) for the Jordan types listed
# in data/gl6_types.txt (a GAP list, e.g. [ [ 5, 1 ], [ 4, 1, 1 ] ]); only the
# types which occur for an elementary abelian proto-essential subgroup of
# order 5^6 of a survivor of Stage 1b are needed.  Resumable (complete rows
# are kept).  All subgroups up to the order 10^8 are treated directly
# (closures5.g), without the descent through maximal subgroups.
DIR=$(cd "$(dirname "$0")/.." && pwd)
MEM=${MEM:-4g}
TYPES=$(cat "$DIR/data/gl6_types.txt")
gap -q -b -o $MEM -l ";$DIR/../../gap" "$DIR/scripts/closures5.g" -c 'CC.latticeBound := 100000000; FS76_MakeClosureRows( 6, '"$TYPES"' ); QUIT;' > "$DIR/logs/gl6_c5_closures.run" 2>&1 < /dev/null
echo "done $(date -u +%FT%TZ) $TYPES" >> "$DIR/logs/gl6_done.txt"
