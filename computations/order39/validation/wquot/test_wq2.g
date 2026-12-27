# test_wq2.g (14 December 2026, 16:37 UTC): as test.g, with validation/q425_trivial_borel/wquot2.g read as well (the exact
# W-conjugacy test also in FS_BorelCompatibleCandidates, for the candidates of proto-essentials that are not maxenough).
# Logs and checkpoints in validation/wquot/wq2/.  test.g (15:57 UTC): validation of wquot.g, the exact W-conjugacy test
# (Lemma 4 of validation/q425_trivial_borel/notes.md) inside the package (FS_SameLayerInvariant, FS_ClosureMeetsAutB).
# Stage 2 from scratch with the random seed 1 for nine groups with systems, with every application of the exact test
# compared with RepresentativeAction( W, Y1, Y2 ) (FS39_WQ_CHECK large: an Error on a difference).  Each result must be
# the recorded one (logs/stage2_<label>_result.log): the number of systems and the descriptions joined by " | ".
# The groups: those of validation/maxenough_meets/test.g and test2.g, and p9.118932 = S_27 (22 systems).
#   run: gap -q -b -o 4g validation/wquot/test_wq2.g > validation/wquot/test_wq2.out
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
FS39_WQ_CHECK := 10^9;
Read( FS39_Path( "validation/q425_trivial_borel/wquot.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot2.g" ) );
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
    s0 := ShallowCopy( FS39_WQ_STATS ); s2 := ShallowCopy( FS39_WQ2_STATS );
    t := Runtime();
    res := FS39_Stage2( S, c[1], FS39_Path( Concatenation( "validation/wquot/wq2/stage2_", c[1], ".log" ) ),
                        FS39_Path( Concatenation( "validation/wquot/wq2/stage2_", c[1], "_ckpt.txt" ) ) );
    Print( "#P ", c[1], ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
    Print( "#W ", c[1], ": applied ", FS39_WQ_STATS.applied - s0.applied, " (conjugate ", FS39_WQ_STATS.conj - s0.conj,
           ", not conjugate ", FS39_WQ_STATS.notconj - s0.notconj, "), checked ", FS39_WQ_STATS.checked - s0.checked,
           ", not applicable ", FS39_WQ_STATS.notapplicable - s0.notapplicable, ", ", FS39_WQ_STATS.ms - s0.ms, " ms in the test\n" );
    Print( "#W2 ", c[1], ": wquot2.g calls ", FS39_WQ2_STATS.calls - s2.calls, " (T not normal ", FS39_WQ2_STATS.notnormal - s2.notnormal,
           ", exact test ", FS39_WQ2_STATS.exact - s2.exact, ", not applicable ", FS39_WQ2_STATS.notapplicable - s2.notapplicable, ")\n" );
    l := Chomp( StringFile( FS39_Path( Concatenation( "logs/stage2_", c[1], "_result.log" ) ) ) );
    pos := Positions( l, ';' );
    Print( "#T ", c[1], ": recorded ", l{[ pos[1] + 1 .. pos[2] - 1 ]}, " systems; same number ",
           String( Length( res.descriptions ) ) = l{[ pos[1] + 1 .. pos[2] - 1 ]}, "; same descriptions ",
           JoinStringsWithSeparator( res.descriptions, " | " ) = l{[ pos[3] + 1 .. Length( l ) ]}, "\n" );
od;
Print( "#W total: ", FS39_WQ_STATS, "\n" );
Print( "#W2 total: ", FS39_WQ2_STATS, "\n" );
Print( "#DONE\n" );
QUIT;
