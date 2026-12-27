# test.g (14 December 2026, 12:49 UTC): scripts/maxenough_meets.g (FS_MaxenoughClosureCandidates without the closures
# K whose N_K(T) has no W-conjugate in Aut_B(P)) on three groups with systems: Stage 2 with the random seed 1 must
# give the recorded results (logs/stage2_<label>_result.log): p9.86644 (2), p9.86660 (1), p9.89817 (3).
# Codes: rerun5.g of validation/p9_6576_sys (86644, 86660, equal to helper B's) and data/systems/p9.89817.g.
#   run: gap -q -b -o 3g validation/maxenough_meets/test.g > validation/maxenough_meets/test.out
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/maxenough_meets.g" ) );
FS39_ME_DBG := true;
CODES := [ [ "p9.86644", 453686015299114477544340014728458390284517183417193976704680596782746915715840 ],
           [ "p9.86660", 878729132038869802882240153381379881045894328438228520106195300460151256264348687809286 ],
           [ "p9.89817", 7802426674112859066156343481581682579584707974531840 ] ];
for c in CODES do
    S := PcGroupCode( c[2], 3^9 );
    FS39_SEED := 1;
    t := Runtime();
    res := FS39_Stage2( S, c[1], FS39_Path( Concatenation( "validation/maxenough_meets/stage2_", c[1], ".log" ) ),
                        FS39_Path( Concatenation( "validation/maxenough_meets/stage2_", c[1], "_ckpt.txt" ) ) );
    Print( "#P ", c[1], ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
    l := Chomp( StringFile( FS39_Path( Concatenation( "logs/stage2_", c[1], "_result.log" ) ) ) );
    pos := Positions( l, ';' );
    Print( "#T ", c[1], ": recorded ", l{[ pos[1] + 1 .. pos[2] - 1 ]}, " systems; same number ",
           String( Length( res.descriptions ) ) = l{[ pos[1] + 1 .. pos[2] - 1 ]}, "; same descriptions ",
           JoinStringsWithSeparator( res.descriptions, " | " ) = l{[ pos[3] + 1 .. Length( l ) ]}, "\n" );
od;
Print( "#DONE\n" );
QUIT;
