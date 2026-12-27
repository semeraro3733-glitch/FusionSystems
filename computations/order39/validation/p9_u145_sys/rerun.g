# Unit 145 (parent 2187#9109): helper A's further groups with systems, p9.89816 (k 4), p9.90082 (k 3) and
# p9.90184 (k 1) (D records of A's report p9 seq=8 of 15:09 UTC 14 December 2026; 89817 is in validation/p9_89817).
# Here: each group from validation/c3gen/res9x_2187_9109.txt (line = index - 88572, units9s_manifest.txt), its code,
# and Stage 2 with the random seeds 1 and 2; the systems (descriptions and data) go to
# validation/p9_u145_sys/systems_<index>_seed<s>.g.
#   run: gap -q -b -o 4g validation/p9_u145_sys/rerun.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
PORD := 2187; PID := 9109;
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
Check9B( FS39_Path( "validation/c3gen/nodes9x_2187_9109.txt" ) );
LINES9 := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_9109.txt" ) ), "\n" );
for ID9 in [ 89816, 90082, 90184 ] do
    W9 := SplitString( LINES9[ID9 - 88572], " " );
    if W9[1] <> "R" or Length( W9[2] ) <> 2 * m then Error( "bad line ", ID9 - 88572 ); fi;
    P9 := List( [ 1 .. m ], i -> [ IntChar( W9[2][2*i-1] ) - 48, IntChar( W9[2][2*i] ) - 48 ] ) * one;
    CODE9 := CodePcGroup( MakeS9( P9 ) );
    Print( "#CODE p9.", ID9, " ", CODE9, "\n" );
    S := PcGroupCode( CODE9, 3^9 );
    Print( "#S p9.", ID9, ": |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", nilpotency class ",
           NilpotencyClassOfGroup( S ), ", rank ", RankPGroup( S ), ", abelian invariants ", AbelianInvariants( S ), "\n" );
    for seed in [ 1, 2 ] do
        FS39_SEED := seed;
        t := Runtime();
        res := FS39_Stage2( S, Concatenation( "p9.", String( ID9 ), " (seed ", String( seed ), ")" ),
                   FS39_Path( Concatenation( "validation/p9_u145_sys/stage2_", String( ID9 ), "_seed", String( seed ), ".log" ) ),
                   FS39_Path( Concatenation( "validation/p9_u145_sys/stage2_", String( ID9 ), "_seed", String( seed ), "_ckpt.txt" ) ) );
        Print( "#P p9.", ID9, " seed ", seed, ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ",
               Runtime() - t, " ms\n" );
        for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
        o := OutputTextFile( FS39_Path( Concatenation( "validation/p9_u145_sys/systems_", String( ID9 ), "_seed", String( seed ), ".g" ) ), false );
        SetPrintFormattingStatus( o, false );
        AppendTo( o, "# the systems of p9.", ID9, ", Stage 2 with the random seed ", seed, " (validation/p9_u145_sys/rerun.g)\n" );
        AppendTo( o, "P9_CODE := ", CODE9, ";\nP9_SYSTEMS := [\n" );
        for i in [ 1 .. Length( res.data ) ] do
            AppendTo( o, "rec( desc := \"", res.descriptions[i], "\",\n     data := ", res.data[i], " ),\n" );
        od;
        AppendTo( o, "];\n" );
        CloseStream( o );
    od;
od;
Print( "#P DONE\n" );
QUIT;
