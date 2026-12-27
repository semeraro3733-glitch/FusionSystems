#!/bin/sh
# Production spot check of the pre-filter (7 December 2026, 18:35 UTC): 10 random r3c3 groups that the follow loop
# rejected before Stage 1b (FS39_PreFilter1b, from 18:11 UTC), run through Stage 1b and Stage 2 of the driver
# ../phase2.g (the driver of the r4c3 cost estimate) in two ways (prod_A.g, prod_B.g):
#   A: pre-filter off (FS39_PREFILTER_E34 := false), the filters of e34.g in Stage 2 on;
#   B: everything off (pre-filter, FS39_USE_E34, FS39_USE_EAB, FS39_USE_TABLEFILTER): the path before 7 December.
# Expected: every group is rejected by Stage 1b or gets k = 0 in Stage 2, in both runs.
cd /home/user/fusionsystems/order39
D=validation/stage1b_fast/prod_check
SC=/tmp/claude-0/-home-user-fusionsystems/cda788a2-df33-54cd-8757-e1680b93e5e1/scratchpad/prod_check
mkdir -p $SC/logs_A $SC/logs_B
echo "start $(date -u)" > $D/run.log
s=$(date +%s)
timeout 5400 gap -q -b -o 5g -l ";/home/user/fusionsystems/gap" $D/prod_A.g -c 'FS39_S2Phase2( "'$D'/prod_in.txt", "'$D'/out_A.txt", "'$SC'/logs_A" ); QUIT;' < /dev/null > $SC/A.run 2>&1
e=$(date +%s); echo "A: $((e-s)) s $(date -u)" >> $D/run.log
s=$(date +%s)
timeout 9000 gap -q -b -o 5g -l ";/home/user/fusionsystems/gap" $D/prod_B.g -c 'FS39_S2Phase2( "'$D'/prod_in.txt", "'$D'/out_B.txt", "'$SC'/logs_B" ); QUIT;' < /dev/null > $SC/B.run 2>&1
e=$(date +%s); echo "B: $((e-s)) s $(date -u)" >> $D/run.log
echo DONE >> $D/run.log
