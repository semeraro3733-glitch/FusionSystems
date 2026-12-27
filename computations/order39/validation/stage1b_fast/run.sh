D=/tmp/claude-0/-home-user-fusionsystems/cda788a2-df33-54cd-8757-e1680b93e5e1/scratchpad/s1bfast
SP=/tmp/claude-0/-home-user-fusionsystems/cda788a2-df33-54cd-8757-e1680b93e5e1/scratchpad
cd /home/user/fusionsystems/order39
echo "start $(date -u)" > $D/run.log
for set in r4c3:$SP/r4c3_s2/surv.txt r4c4:$SP/e34/r4c4_in.txt r3c3:$D/r3c3_in.txt; do
  n=${set%%:*}; f=${set#*:}; mkdir -p $D/logs_$n
  s=$(date +%s)
  timeout 7200 gap -q -b -o 5g -l ";/home/user/fusionsystems/gap" $D/val_fast.g -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_S2Phase2( "'$f'", "'$D'/'$n'_fast.txt", "'$D'/logs_'$n'" ); QUIT;' < /dev/null > $D/$n.run 2>&1
  e=$(date +%s); echo "$n: $((e-s)) s $(date -u)" >> $D/run.log
done
echo DONE >> $D/run.log
