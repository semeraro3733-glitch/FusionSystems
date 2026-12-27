#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../.." && pwd)   # the top directory of the repository
cd $REPO/computations/order39
s=$(date +%s)
gap -q -b -o 4g -l ";$REPO/gap" <VAL>/setup.g scripts/stage1b.g -c 'FS39_RunStage1b( 3, 4, [ 2670477,116444,2670495,124374,1629681,2670513,1629702 ], "<VAL>/ref1b_r3c4.txt" ); QUIT;' > <VAL>/ref_r3c4.run 2>&1 < /dev/null
e=$(date +%s); echo "r3c4 reference Stage 1b: $((e - s)) s" > <VAL>/times.txt
s=$(date +%s)
gap -q -b -o 4g -l ";$REPO/gap" <VAL>/setup.g scripts/stage1b2_batch.g -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage1b2Batch( 3, 4, [ 2670477,116444,2670495,124374,1629681,2670513,1629702 ], "<VAL>/new1b_r3c4.txt" ); QUIT;' > <VAL>/batch_r3c4.run 2>&1 < /dev/null
e=$(date +%s); echo "r3c4 combined: $((e - s)) s" >> <VAL>/times.txt
s=$(date +%s)
gap -q -b -o 4g -l ";$REPO/gap" <VAL>/setup.g scripts/stage1b2_batch.g -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage1b2Batch( 3, 3, [ 5,10,15,20,25,30,35,85,90,95,100,105,110,115,120,125,130,216,230,235,258,263,286,309,592,622,725,743,766,940,954,977,1000,1235,1258,1281,1295,1534,1557,1571,1585,1626,1667,1951,3937,3977,4020,4032,4070,4540,4553,4625,4760,4795,4827,4866,5205,5216,5227,5247,5288,5305,5322,5420,5434,5439,5453,5467,5472,5495,5518,5523,6905,6922,6927,6944,6961,6984,6989,7012,7017,7274,7291,7308,7325,7348,7371,7376,7624,7653,7670,7693,7698,7721,7978,8001,8060,8497,8592 ], "<VAL>/new1b_r3c3.txt" ); QUIT;' > <VAL>/batch_r3c3.run 2>&1 < /dev/null
e=$(date +%s); echo "r3c3 combined: $((e - s)) s" >> <VAL>/times.txt
echo DONE >> <VAL>/times.txt
