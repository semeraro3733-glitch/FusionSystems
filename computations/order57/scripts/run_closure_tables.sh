#!/bin/sh
# The tables of t-closures of GL_n(5) by the permutation method of
# ../order76/scripts/closure_tables.g (n <= 4), resumable.
# LATBOUND (default 300000): groups above this order are not treated by their
# subgroup lattice but by recursion (extension fields) or by descent through
# maximal subgroups; with the value 1200000 of order38 the lattice of
# GammaL_2(25) (order 748800) by cyclic extension was not finished after 20
# minutes.
#   usage: sh scripts/run_closure_tables.sh n ['[ [4], [3,1] ]']
DIR=$(cd "$(dirname "$0")/.." && pwd)
n=${1:-4}; ORDER=${2:-[]}; MEM=${MEM:-3g}; LATBOUND=${LATBOUND:-300000}
mkdir -p "$DIR/logs" "$DIR/data"
gap -q -b -o $MEM -l ";$DIR/../../gap" "$DIR/scripts/common.g" "$DIR/../order76/scripts/closure_tables.g" -c 'CC.latticeBound := '"$LATBOUND"'; FS76_MakeClosureTable( '"$n"', '"$ORDER"' ); QUIT;' > "$DIR/logs/gl${n}_c5_closures.run" 2>&1 < /dev/null
