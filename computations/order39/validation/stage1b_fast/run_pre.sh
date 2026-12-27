D=/tmp/claude-0/-home-user-fusionsystems/cda788a2-df33-54cd-8757-e1680b93e5e1/scratchpad/s1bfast
SP=/tmp/claude-0/-home-user-fusionsystems/cda788a2-df33-54cd-8757-e1680b93e5e1/scratchpad
cd /home/user/fusionsystems/order39
echo "start $(date -u)" > $D/run_pre.log
s=$(date +%s)
timeout 3600 gap -q -b -o 5g -l ";/home/user/fusionsystems/gap" $D/val_pre.g $D/check_pre_sys.g -c 'QUIT;' < /dev/null > $D/pre_sys.out 2>&1
e=$(date +%s); echo "systems: $((e-s)) s $(date -u)" >> $D/run_pre.log
for set in r4c3:$SP/r4c3_s2/surv.txt r4c4:$SP/e34/r4c4_in.txt r3c3:$D/r3c3_in.txt; do
  n=${set%%:*}; f=${set#*:}; mkdir -p $D/logsp_$n
  s=$(date +%s)
  timeout 7200 gap -q -b -o 5g -l ";/home/user/fusionsystems/gap" $D/val_pre.g -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_S2Phase2( "'$f'", "'$D'/'$n'_pre.txt", "'$D'/logsp_'$n'" ); QUIT;' < /dev/null > $D/${n}_pre.run 2>&1
  e=$(date +%s); echo "$n: $((e-s)) s $(date -u)" >> $D/run_pre.log
done
echo DONE >> $D/run_pre.log
