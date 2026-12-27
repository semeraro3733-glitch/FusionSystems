#!/bin/sh
# Re-run of Stage 2 of the classification for the order 3^8 (../order38) on
# the groups which carry fusion systems, with the present version of the
# package, i.e. with the complete saturation test (the classification was
# computed with the test which looks only at the automizer-invariant
# subgroups of the essential subgroups).  Nothing in ../order38 is changed:
# logs, checkpoints and result lines go to validation/3_8_recheck.  The
# result line of a group is
#   id;number of systems;ms;descriptions;systems rejected only by the complete test
#   usage: sh scripts/recheck_38.sh id1 [id2 ...]      (MEM from the environment, default 6g;
#          OUT38: the output directory, default validation/3_8_recheck)
DIR=$(cd "$(dirname "$0")/.." && pwd)
OUT=${OUT38:-$DIR/validation/3_8_recheck}
MEM=${MEM:-6g}
mkdir -p "$OUT"
for id in "$@"; do
  [ -s "$OUT/stage2_${id}_result.log" ] && continue
  gap -q -b -o $MEM -l ";$DIR/../../gap" -c 'LoadPackage("sglppow"); Read("'"$DIR"'/../order38/scripts/stage2_ckpt.g"); FS_Diagnostics.rejectedByCompleteTest := 0; r := FS38_Stage2Ckpt( SmallGroup( 6561, '"$id"' ), "SmallGroup(6561,'"$id"')", "'"$OUT"'/stage2_'"$id"'.log", "'"$OUT"'/stage2_'"$id"'_ckpt.txt" ); res := OutputTextFile( "'"$OUT"'/stage2_'"$id"'_result.log", false ); SetPrintFormattingStatus( res, false ); AppendTo( res, '"$id"', ";", Length( r.descriptions ), ";", r.time, ";", JoinStringsWithSeparator( r.descriptions, " | " ), ";", FS_Diagnostics.rejectedByCompleteTest, "\n" ); CloseStream( res ); QUIT;' > "$OUT/stage2_${id}.run" 2>&1 < /dev/null
done
