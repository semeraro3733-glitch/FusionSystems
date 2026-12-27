# test_wq5.g (15 December 2026, 01:52 UTC): validation of validation/q425_trivial_borel/wquot5.g (FS_BorelCompatibleCandidates
# takes the conjugating elements of its three calls RepresentativeAction( W, X, Y ) from W/O_p(W) and a Schur-Zassenhaus
# step in a pc group, FS39_WQ5_Conjugator).  As test_wq4.g: Stage 2 from scratch with the random seed 1 for the nine
# groups, now with wquot.g, wquot2.g, wquot3.g, wquot4.g and wquot5.g read (no hyperfocal bound, so that every Borel
# subgroup is computed), with FS39_WQ4_CHECK and FS39_WQ5_CHECK large: every conjugate also computes Normalizer( X, T ),
# and every call of FS39_WQ5_Conjugator also runs RepresentativeAction( W, X, Y ) and compares whether an element
# exists (an Error on a difference; the element of FS39_WQ5_Conjugator is always checked).  Each result must be the
# recorded one (logs/stage2_<label>_result.log): the number of systems and the descriptions joined by " | " (where only
# the names differ, compare_desc.py on the logs in validation/wquot/wq5/).
#   run (in order39): gap -q -b -o 4g validation/wquot/test_wq5.g > validation/wquot/test_wq5.out
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot2.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot3.g" ) );
FS39_WQ4_CHECK := 10^9;
Read( FS39_Path( "validation/q425_trivial_borel/wquot4.g" ) );
FS39_WQ5_CHECK := 10^9;
Read( FS39_Path( "validation/q425_trivial_borel/wquot5.g" ) );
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
    S := PcGroupCode( c[2], 3^9 );
    FS39_SEED := 1;
    s4 := ShallowCopy( FS39_WQ4_STATS );
    s5 := ShallowCopy( FS39_WQ5_STATS );
    t := Runtime();
    res := FS39_Stage2( S, c[1], FS39_Path( Concatenation( "validation/wquot/wq5/stage2_", c[1], ".log" ) ),
                        FS39_Path( Concatenation( "validation/wquot/wq5/stage2_", c[1], "_ckpt.txt" ) ) );
    Print( "#P ", c[1], ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
    Print( "#W4 ", c[1], ": N_X(T) set for ", FS39_WQ4_STATS.set - s4.set, " conjugates (already known for ",
           FS39_WQ4_STATS.had - s4.had, "), checked against Normalizer( X, T ): ", FS39_WQ4_STATS.checked - s4.checked, "\n" );
    Print( "#W5 ", c[1], ": ", FS39_WQ5_STATS.calls - s5.calls, " calls of FS39_WQ5_Conjugator (", FS39_WQ5_STATS.pc - s5.pc,
           " elements from W/O_p(W), ", FS39_WQ5_STATS.notconj - s5.notconj, " not conjugate, ", FS39_WQ5_STATS.fallback - s5.fallback,
           " by RepresentativeAction), checked against RepresentativeAction: ", FS39_WQ5_STATS.checked - s5.checked, "\n" );
    l := Chomp( StringFile( FS39_Path( Concatenation( "logs/stage2_", c[1], "_result.log" ) ) ) );
    pos := Positions( l, ';' );
    Print( "#T ", c[1], ": recorded ", l{[ pos[1] + 1 .. pos[2] - 1 ]}, " systems; same number ",
           String( Length( res.descriptions ) ) = l{[ pos[1] + 1 .. pos[2] - 1 ]}, "; same descriptions ",
           JoinStringsWithSeparator( res.descriptions, " | " ) = l{[ pos[3] + 1 .. Length( l ) ]}, "\n" );
od;
Print( "#W4 total: ", FS39_WQ4_STATS, "\n" );
Print( "#W5 total: ", FS39_WQ5_STATS, "\n" );
Print( "#DONE\n" );
QUIT;
