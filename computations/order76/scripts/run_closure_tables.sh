#!/bin/sh
# The tables of t-closures of GL_n(p) (resumable: complete rows of an existing
# table are kept, and each row is written when it is complete).
#   usage: sh scripts/run_closure_tables.sh p n ['[ [5], [4,1] ]']    (third argument: Jordan types to treat first)
DIR=$(cd "$(dirname "$0")/.." && pwd)
P=${1:-7}; n=${2:-5}; ORDER=${3:-[]}; MEM=${MEM:-3500m}
mkdir -p "$DIR/logs" "$DIR/data"
gap -q -b -o $MEM -l ";$DIR/../../gap" -c 'FS76_P := '"$P"';' "$DIR/scripts/closure_tables.g" -c 'FS76_MakeClosureTable( '"$n"', '"$ORDER"' ); QUIT;' > "$DIR/logs/gl${n}_c${P}_closures.run" 2>&1 < /dev/null
