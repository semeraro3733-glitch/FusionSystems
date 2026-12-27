#!/bin/sh
# Stage 2 for the known groups 5 and 6 (UT_3(3) x UT_3(9) and UT_3(3)^3, the conjectured
# p-class 2 cases, pclass2/notes.md), on the fourth core once Stage 2 of r6c4.8 has finished.
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
while [ ! -s logs/stage2_r6c4.8_result.log ]; do sleep 120; done
for i in 5 6; do
  [ -s "logs/stage2_known.${i}_result.log" ] && continue
  timeout 172800 gap -q -b -o 10g -l ";$DIR/../../gap" scripts/stage2.g \
      -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2( "known", 0, '"$i"' ); QUIT;' > "logs/stage2_known.$i.run" 2>&1 < /dev/null
done
