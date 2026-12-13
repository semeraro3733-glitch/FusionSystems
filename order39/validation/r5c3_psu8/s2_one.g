# Stage 1b and Stage 2 of a single group of the family p9 (13 December 2026), for the positive control
# S_2 = Syl_3((PSU_3(8) x PSU_3(8))<sigma, t>) in unit 184 (2187#9107), without waiting for the local follow loop
# (scripts/helper_follow.sh p9, one worker).  Exactly as a batch of that loop (scripts/stage1b2_batch.g,
# FS39_RunStage1b2Batch) with one group, except that the group record is taken from the survivor line IDX of
# data/stage1a/p9/u184_codes.txt or work/p9/u184_codes.txt (CODESFILE), instead of data/groups/p9.txt, which the
# follow loop rewrites.  The Stage 1b line goes to PARTFILE (not a part file of the follow loop); Stage 2, if Stage
# 1b keeps the group, writes logs/stage2_p9.<IDX>_result.log as usual, which the follow loop then skips.
#   run: gap -q -b -o 4g -l ";<repo>/gap" scripts/stage1b2_batch.g -c 'IDX := ...; CODESFILE := "..."; PARTFILE := "...";' \
#            validation/r5c3_psu8/s2_one.g
S2line := First( SplitString( StringFile( CODESFILE ), "\n" ), l -> Length( l ) > 0 and Int( SplitString( l, ";" )[1] ) = IDX );
if S2line = fail then Error( "s2_one.g: no survivor line ", IDX, " in ", CODESFILE ); fi;
S2w := SplitString( S2line, ";" );
FS39_FamilyCache.p9 := [];
FS39_FamilyCache.p9[ IDX ] := rec( idx := IDX, porder := Int( S2w[2] ), pid := Int( S2w[3] ), age := Int( S2w[4] ), code := Int( S2w[5] ) );
Print( "# s2_one.g: p9.", IDX, " (2187#", S2w[3], ")\n" );
SetInfoLevel( InfoFusionSystems, 1 );
FS39_RunStage1b2Batch( "p9", 0, [ IDX ], PARTFILE );
Print( "# s2_one.g: done\n" );
QUIT;
