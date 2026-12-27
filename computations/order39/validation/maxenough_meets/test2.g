# test2.g (14 December 2026, 12:59 UTC): scripts/maxenough_meets.g (FS_MaxenoughClosureCandidates without the closures
# K whose N_K(T) has no W-conjugate in Aut_B(P)) on five more groups with systems (test.g never called it): Stage 2, seed 1, must
# give the recorded results (logs/stage2_<label>_result.log): r2c8.3 (7), r3c4.124374 (1), r3c4.116444 (3), known.3 (2),
# r4c5.23638 (4).
# Codes: data/groups/r2c8.txt, known.txt, r4c5.txt and the headers of data/systems/r3c4.*.g.
#   run: gap -q -b -o 3g validation/maxenough_meets/test2.g > validation/maxenough_meets/test2.out
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/maxenough_meets.g" ) );
FS39_ME_DBG := true;
CODES := [ [ "r2c8.3", 59495143631109732420191909427774566669542327833709658968065867646 ],
           [ "r3c4.124374", 26786984046675549817127557133730070943631723090530747057866296000047078268601253657 ],
           [ "r3c4.116444", 26786983954486368319606936568217225296624744899284110052760252910017800918311780121 ],
           [ "known.3", 1981659270494882747045198593995360383660639263744 ],
           [ "r4c5.23638", 118993309928180482235313307562496738361194636074345094070221040466 ] ];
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
