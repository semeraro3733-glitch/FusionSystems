#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../.." && pwd)   # the top directory of the repository
# Run the closure check (scripts/closure_check.g) on the groups in
# data/closure_ids_all.txt, in 4 processes (process r takes the ids at
# positions = r mod 4); resumes after the last id written.
DIR=$REPO/computations/order38
for r in 0 1 2 3; do
  out=$DIR/data/closure/part_$r.txt
  touch $out
  done_ids=$(cut -d';' -f1 $out | tr '\n' ',' | sed 's/,$//')
  ids=$(awk -v r=$r 'NR % 4 == r {print $1}' $DIR/data/closure_ids_all.txt | tr '\n' ',' | sed 's/,$//')
  nohup nice -n 5 gap -q -b -o 3500m -l ";$DIR/../../gap" -c "Read(\"$DIR/scripts/closure_check.g\"); done := [ $done_ids ]; FS38_RunClosure( Filtered( [ $ids ], i -> not i in done ), \"$out\" ); QUIT;" > $DIR/logs/closure_$r.log 2>&1 &
done
