#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../.." && pwd)   # the top directory of the repository
cd $REPO/computations/order39
s=$(date +%s)
gap -q -b -o 3g -l ";$REPO/gap" <VAL>/setup.g scripts/stage2_batch.g -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2Batch( 3, 4, [ 2670477,116444,2670495,124374,2670513,1629681,2670882,1629702,2670900 ] ); QUIT;' > <VAL>/batch_r3c4.run 2>&1 < /dev/null
e=$(date +%s); echo "r3c4 batch: $((e - s)) s" > <VAL>/times.txt
s=$(date +%s)
gap -q -b -o 3g -l ";$REPO/gap" <VAL>/setup.g scripts/stage2_batch.g -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2Batch( 3, 3, [ 1,2,8,16,24,32,82,85,93,101,109,117,125,151,231,248,283,309,608,726,765,942,977,1233,1259,1294,1545,1571,1612,1875,3932,3983,4032,4078,4585,4759,4800,4866,5208,5228 ] ); QUIT;' > <VAL>/batch_r3c3.run 2>&1 < /dev/null
e=$(date +%s); echo "r3c3 batch: $((e - s)) s" >> <VAL>/times.txt
echo DONE >> <VAL>/times.txt
