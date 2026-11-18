#!/bin/sh
# The tables of t-closures of GL_n(5) by the permutation method of
# ../order76/scripts/closure_tables.g (n <= 4), resumable.
#   usage: sh scripts/run_closure_tables.sh n ['[ [4], [3,1] ]']
DIR=$(cd "$(dirname "$0")/.." && pwd)
n=${1:-4}; ORDER=${2:-[]}; MEM=${MEM:-3g}
mkdir -p "$DIR/logs" "$DIR/data"
gap -q -b -o $MEM -l ";$DIR/../gap" "$DIR/scripts/common.g" "$DIR/../order76/scripts/closure_tables.g" -c 'FS76_MakeClosureTable( '"$n"', '"$ORDER"' ); QUIT;' > "$DIR/logs/gl${n}_c5_closures.run" 2>&1 < /dev/null
