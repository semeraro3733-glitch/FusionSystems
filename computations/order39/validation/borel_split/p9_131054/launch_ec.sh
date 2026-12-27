#!/bin/sh
# launch_ec.sh (25 December 2026): as launch_e.sh, and GAP also reads scripts/small_complements.g (helper B; the
# complements of FS_ComplementsThroughPPrimeCore through a faithful action of N on a few orbits, which keeps the setup
# at about 2 GB instead of 5.5 GB; validation/small_complements/notes.md).  Parts e1-e8 of the Borel loop of p9.131054 with the automizer candidates of the
# elementary abelian class E = 3^7 from scripts/e7gen.g (e7hook.g; validation/p9_131054_e7/notes.md).  The earlier
# parts w1-w8 (launch_w.sh) and helper C's Borel subgroups 1-38 ran without candidates for E (INCOMPLETE) and are not
# used.  Part ej takes the Borel subgroups j, j + 8, j + 16, ... up to NB (default 1816, the number of the earlier
# runs; set NB if the header of the first part shows another number).  All parts and the final run must read the same
# cache validation/p9_131054_e7/cands_cache.g (sha256 checked here against cands_cache.sha).
#   usage (in order39): nohup sh validation/borel_split/p9_131054/launch_ec.sh e5 > /dev/null 2>&1 &
cd "$(dirname "$0")/../../.." || exit 1
case "$1" in
e[1-8]) j=${1#e} ;;
*) echo "launch_e.sh: unknown part $1"; exit 1 ;;
esac
N=${NB:-1816}
b=$((j + 8 * ((N - j) / 8)))
L="[ $j, $((j + 8)) .. $b ]"
M=${MEM:-3500m}
D=validation/borel_split/p9_131054
C=validation/p9_131054_e7/cands_cache.g
if [ "$(sha256sum < $C | cut -c1-64)" != "$(cut -c1-64 validation/p9_131054_e7/cands_cache.sha)" ]; then
    echo "$(date -u +%T) launch_ec.sh $1: the cache $C does not match cands_cache.sha" >> $D/run_$1.out; exit 1
fi
echo "$(date -u +%T) launch_ec.sh $1: start, Borel subgroups $L, -o $M, cache sha256 $(cut -c1-16 validation/p9_131054_e7/cands_cache.sha)" >> $D/run_$1.out
timeout 604800 gap -q -b -o $M -l ";$PWD/../../gap" validation/borel_split/run_part.g $D/e7hook.g scripts/small_complements.g \
    -c "FS39_PartRun( \"p9\", 131054, 51980740647770179884340358332023552, $L, \"$1\", \"$D\" ); QUIT;" \
    < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py $D/run_$1.out
echo "$(date -u +%T) launch_ec.sh $1: GAP ended" >> $D/run_$1.out
