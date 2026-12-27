#!/bin/sh
# A pass of the U-test alone (with the reflection refinement of scripts/utest.g) over pc2fibre groups
# which survive Stage 1b and have no Stage 2 result: for each group, FS39_RunStage2 with the Borel
# subgroups switched off (pclass2/utest_only.g).  A group decided by the U-test gets its result file
# (0 systems) as from the workers; the others are left to the workers of pclass2/run_pc2fibre.sh,
# whose lock protocol is used (logs/locks/stage2_pc2fibre.<index>, with the pid of this script, whose
# name contains run_pc2fibre).  The outcome of each group goes to logs/stage2_utest_only.txt.
#   usage: sh pclass2/run_pc2fibre_utest.sh index ...
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
MEM=${MEM:-4g}
mkdir -p logs/locks
for i in "$@"; do
  L="pc2fibre.$i"
  [ -s "logs/stage2_${L}_result.log" ] && continue
  grep -q "^$L;" logs/stage2_utest_only.txt 2>/dev/null && continue
  LK="logs/locks/stage2_$L"
  if [ -d "$LK" ]; then
    p=$(cat "$LK/pid" 2>/dev/null)
    if [ -n "$p" ] && tr '\0' ' ' < "/proc/$p/cmdline" 2>/dev/null | grep -q run_pc2fibre; then continue; fi
    rm -rf "$LK"
  fi
  mkdir "$LK" 2>/dev/null || continue
  echo $$ > "$LK/pid"
  t0=$(date +%s)
  timeout 3600 gap -q -b -o "$MEM" -l ";$DIR/../../gap" scripts/stage2.g pclass2/utest_only.g \
      -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2( "pc2fibre", 0, '"$i"' ); QUIT;' > "logs/stage2_${L}_utest.run" 2>&1 < /dev/null
  rc=$?
  if [ -s "logs/stage2_${L}_result.log" ]; then
    echo "$L;decided;$(grep -m1 'U-test' logs/stage2_${L}.log | cut -c1-160);$(( $(date +%s) - t0 )) s" >> logs/stage2_utest_only.txt
  elif grep -q "FS39_UTEST_ONLY" "logs/stage2_${L}_utest.run"; then
    echo "$L;not decided;$(( $(date +%s) - t0 )) s" >> logs/stage2_utest_only.txt
  else
    echo "$L;error rc=$rc;$(grep -m1 'Error' logs/stage2_${L}_utest.run | cut -c1-120);$(( $(date +%s) - t0 )) s" >> logs/stage2_utest_only.txt
  fi
  rm -rf "$LK"
done
