#!/bin/sh
# Stage 2 for single groups outside the pipeline queue (the groups listed in
# data/stage2_skip.txt, e.g. those with a candidate 3^7 of rank 6 and
# |Aut(E)| = 5.6e15, which take hours).  For each id in turn: log
# logs/stage2_<id>_separate.log, result line logs/stage2_<id>_result.log in
# the format of data/stage2.txt (to be appended there, the log copied to
# logs/stage2_<id>.log and the id removed from the skip list).  Ids with a
# result line already are skipped, so the script can be rerun after a reboot,
# and so are ids another process is working on, so several copies can share
# one list (e.g. one going forwards, one backwards).  The result line is
# written with print formatting off (PrintTo would wrap a long line of
# descriptions with backslash-newlines and break data/stage2.txt).
#   usage: nohup sh scripts/run_stage2_separate.sh id1 [id2 ...] > /dev/null 2>&1 &
DIR=$(cd "$(dirname "$0")/.." && pwd)
for id in "$@"; do
  [ -s "$DIR/logs/stage2_${id}_result.log" ] && continue
  pgrep -f "SmallGroup\( 6561, $id \)" > /dev/null && continue
  gap -q -b -o 10g -l ";$DIR/../gap" -c 'LoadPackage("sglppow"); Read("'"$DIR"'/scripts/stage2.g"); t := Runtime(); r := FS38_Stage2( SmallGroup( 6561, '"$id"' ), "SmallGroup(6561,'"$id"')", "'"$DIR"'/logs/stage2_'"$id"'_separate.log", rec() ); res := OutputTextFile( "'"$DIR"'/logs/stage2_'"$id"'_result.log", false ); SetPrintFormattingStatus( res, false ); AppendTo( res, '"$id"', ";", Length( r.systems ), ";", Runtime() - t, ";", JoinStringsWithSeparator( List( r.descriptions, FS38_DescLine ), " | " ), function() if r.incomplete then return ";INCOMPLETE"; else return ""; fi; end(), "\n" ); CloseStream( res ); QUIT;' > "$DIR/logs/stage2_${id}_separate.run" 2>&1 < /dev/null
done
