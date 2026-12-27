#!/bin/sh
# Stage 2 for one pc2fibre group with extra GAP files read after scripts/stage2.g (e.g.
# scripts/outdata_smaller.g), under the lock protocol of the workers of pclass2/run_pc2fibre.sh
# (logs/locks/stage2_pc2fibre.<index>, with the pid of this script, whose name contains
# run_pc2fibre).  The result is written by FS39_RunStage2 as for the workers.
#   usage: sh pclass2/run_pc2fibre_one.sh index [gap files ...]     (MEM default 6g, TLIMIT 14400)
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
MEM=${MEM:-6g}; TLIMIT=${TLIMIT:-14400}
i=$1; shift
L="pc2fibre.$i"; LK="logs/locks/stage2_$L"
[ -s "logs/stage2_${L}_result.log" ] && { echo "$L has a result"; exit 0; }
if [ -d "$LK" ]; then
  p=$(cat "$LK/pid" 2>/dev/null)
  if [ -n "$p" ] && tr '\0' ' ' < "/proc/$p/cmdline" 2>/dev/null | grep -q run_pc2fibre; then echo "$L is locked by $p"; exit 1; fi
  rm -rf "$LK"
fi
mkdir -p logs/locks; mkdir "$LK" || exit 1
echo $$ > "$LK/pid"
timeout "$TLIMIT" gap -q -b -o "$MEM" -l ";$DIR/../../gap" scripts/stage2.g "$@" \
    -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2( "pc2fibre", 0, '"$i"' ); QUIT;' > "logs/stage2_${L}_one.run" 2>&1 < /dev/null
rc=$?
rm -rf "$LK"
echo "$L rc=$rc $(cat logs/stage2_${L}_result.log 2>/dev/null | cut -c1-100) $(date -u)"
