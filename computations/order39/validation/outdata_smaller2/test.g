# test.g (25 December 2026): validation of FS39_OUTDATA_SMALLER2 in scripts/outdata_smaller.g and, in the same runs,
# of the lift through the class of t (scripts/flaglift_class.g, helper B; validation/flag_closures/classroute_notes.md).
#
# FS39_OUTDATA_SMALLER2 moves Out(P) = Mbar to a permutation representation of smaller degree: Mbar is replaced by its
# image M2 under iso := SmallerDegreePermutationRepresentation( Mbar ), and q: model -> Mbar by the composite of q and iso,
# with the kernel Inn(P) set.  This is the construction of the first step of outdata_smaller.g (on by default since
# 23 November 2026), applied to Mbar.  It had not been run against the old route before helper B used it for p3.21840.
#
# The runs: Stage 2 from scratch with the random seed 1 for the nine groups with systems of validation/wquot/test.g, with
# the stack of validation/wquot/test_wq5.g (scripts/stage2.g and wquot.g, ..., wquot5.g, without their check modes and
# without a hyperfocal bound, so that every Borel subgroup is computed), then scripts/flaglift_class.g, with thresholds
# lowered so that both new steps are taken wherever they apply:
# - FS39_OUTDATA_DEGREE := 1 and FS39_OUTDATA_DEGREE2 := 1: every permutation model of Aut(P) and every Out(P) is offered
#   to SmallerDegreePermutationRepresentation.  The second step only runs after the first one lowered the degree, and it
#   changes something only where the degree of Out(P) drops; then it prints "outdata_smaller.g: Out(P) moved from degree"
#   (InfoFusionSystems at level 1).
# - FS39_FLAG_CONJ_MAXC := 0 and FS39_FLAG_CONJ_MINCOSETS := 0: every flag lift whose class of t under R has at most
#   maxorb elements goes through that class ("#FLAG lift by the class" lines, FS39_FLAG_DEBUG on).
# Each result must be the recorded one (logs/stage2_<label>_result.log): the number of systems, and the descriptions
# joined by " | " (r4c5.23638 and p9.118932 print theirs in another of two equivalent forms, validation/wquot/notes.md).
#   run (in order39): gap -q -b -o 3g -l ";<gap root>" validation/outdata_smaller2/test.g < /dev/null > validation/outdata_smaller2/test.out
SetPrintFormattingStatus( "*stdout*", false );
FS39_OUTDATA_SMALLER2 := true;
FS39_OUTDATA_DEGREE := 1;
FS39_OUTDATA_DEGREE2 := 1;
FS39_FLAG_CONJ_MAXC := 0;
FS39_FLAG_CONJ_MINCOSETS := 0;
FS39_FLAG_DEBUG := true;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot2.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot3.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot4.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot5.g" ) );
Read( FS39_Path( "scripts/flaglift_class.g" ) );
SetInfoLevel( InfoFusionSystems, 1 );
Print( "#S FS39_OUTDATA_SMALLER2 = ", FS39_OUTDATA_SMALLER2, ", FS39_OUTDATA_DEGREE = ", FS39_OUTDATA_DEGREE,
       ", FS39_OUTDATA_DEGREE2 = ", FS39_OUTDATA_DEGREE2, ", FS39_FLAG_CONJ_MAXC = ", FS39_FLAG_CONJ_MAXC,
       ", FS39_FLAG_CONJ_MINCOSETS = ", FS39_FLAG_CONJ_MINCOSETS, ", FS39_FLAG_CLASSROUTE = ", FS39_FLAG_CLASSROUTE, "\n" );
CODES := [ [ "p9.86644", 453686015299114477544340014728458390284517183417193976704680596782746915715840 ],
           [ "p9.86660", 878729132038869802882240153381379881045894328438228520106195300460151256264348687809286 ],
           [ "p9.89817", 7802426674112859066156343481581682579584707974531840 ],
           [ "r2c8.3", 59495143631109732420191909427774566669542327833709658968065867646 ],
           [ "r3c4.124374", 26786984046675549817127557133730070943631723090530747057866296000047078268601253657 ],
           [ "r3c4.116444", 26786983954486368319606936568217225296624744899284110052760252910017800918311780121 ],
           [ "known.3", 1981659270494882747045198593995360383660639263744 ],
           [ "r4c5.23638", 118993309928180482235313307562496738361194636074345094070221040466 ],
           [ "p9.118932", 103953562634430567056415357686907649 ] ];
for c in CODES do
    Print( "#G ", c[1], " start\n" );
    S := PcGroupCode( c[2], 3^9 );
    FS39_SEED := 1;
    t := Runtime();
    res := FS39_Stage2( S, c[1], FS39_Path( Concatenation( "validation/outdata_smaller2/stage2_", c[1], ".log" ) ),
                        FS39_Path( Concatenation( "validation/outdata_smaller2/stage2_", c[1], "_ckpt.txt" ) ) );
    Print( "#P ", c[1], ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
    l := Chomp( StringFile( FS39_Path( Concatenation( "logs/stage2_", c[1], "_result.log" ) ) ) );
    pos := Positions( l, ';' );
    Print( "#T ", c[1], ": recorded ", l{[ pos[1] + 1 .. pos[2] - 1 ]}, " systems; same number ",
           String( Length( res.descriptions ) ) = l{[ pos[1] + 1 .. pos[2] - 1 ]}, "; same descriptions ",
           JoinStringsWithSeparator( res.descriptions, " | " ) = l{[ pos[3] + 1 .. Length( l ) ]}, "\n" );
od;
Print( "#DONE\n" );
QUIT;
