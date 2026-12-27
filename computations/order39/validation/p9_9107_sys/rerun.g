# Helper B's two groups with systems in unit 184 (parent 2187#9107), from B's progress message of 13:35 UTC,
# 14 December 2026: p9.119950 (k 4) and p9.119975 (k 4).  Each group from validation/c3gen/res9x_2187_9107.txt
# (line = index - 118473, units9s_manifest.txt), its code compared with the survivor line of
# data/stage1a/p9/u184_codes.txt (the file B was given), and Stage 2 with the random seeds 1 and 2; the systems
# (descriptions and data) go to validation/p9_9107_sys/systems_<index>_seed<s>.g.
# As validation/p9_6576_sys/rerun5.g (13:37 UTC).  run: gap -q -b -o 4g validation/p9_9107_sys/rerun.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
PORD := 2187; PID := 9107;
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
Check9B( FS39_Path( "validation/c3gen/nodes9x_2187_9107.txt" ) );
LINES9 := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_9107.txt" ) ), "\n" );
CODES := rec();
for ID9 in [ 119950, 119975 ] do
    W9 := SplitString( LINES9[ID9 - 118473], " " );
    if W9[1] <> "R" or Length( W9[2] ) <> 2 * m then Error( "bad line ", ID9 - 118473 ); fi;
    P9 := List( [ 1 .. m ], i -> [ IntChar( W9[2][2*i-1] ) - 48, IntChar( W9[2][2*i] ) - 48 ] ) * one;
    CODES.(String( ID9 )) := CodePcGroup( MakeS9( P9 ) );
    Print( "#CODE p9.", ID9, " ", CODES.(String( ID9 )), "\n" );
od;
UCODES := rec();
for l in SplitString( StringFile( FS39_Path( "data/stage1a/p9/u184_codes.txt" ) ), "\n" ) do
    if Length( l ) > 0 then
        w := SplitString( l, ";" );
        if Int( w[1] ) in [ 119950, 119975 ] then UCODES.(w[1]) := Int( w[5] ); fi;
    fi;
od;
for ID9 in [ 119950, 119975 ] do
    Print( "#CODE p9.", ID9, " equal to the line of u184_codes.txt: ", CODES.(String( ID9 )) = UCODES.(String( ID9 )), "\n" );
od;
for ID9 in [ 119950, 119975 ] do
    S := PcGroupCode( CODES.(String( ID9 )), 3^9 );
    Print( "#S p9.", ID9, ": |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", nilpotency class ",
           NilpotencyClassOfGroup( S ), ", rank ", RankPGroup( S ), ", abelian invariants ", AbelianInvariants( S ), "\n" );
    for seed in [ 1, 2 ] do
        FS39_SEED := seed;
        t := Runtime();
        res := FS39_Stage2( S, Concatenation( "p9.", String( ID9 ), " (seed ", String( seed ), ")" ),
                            FS39_Path( Concatenation( "validation/p9_9107_sys/stage2_", String( ID9 ), "_seed", String( seed ), ".log" ) ),
                            FS39_Path( Concatenation( "validation/p9_9107_sys/stage2_", String( ID9 ), "_seed", String( seed ), "_ckpt.txt" ) ) );
        Print( "#P p9.", ID9, " seed ", seed, ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
        for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
        o := OutputTextFile( FS39_Path( Concatenation( "validation/p9_9107_sys/systems_", String( ID9 ), "_seed", String( seed ), ".g" ) ), false );
        SetPrintFormattingStatus( o, false );
        AppendTo( o, "# the systems of p9.", ID9, ", Stage 2 with the random seed ", seed, " (validation/p9_9107_sys/rerun.g)\n" );
        AppendTo( o, "P9_CODE := ", CODES.(String( ID9 )), ";\nP9_SYSTEMS := [\n" );
        for i in [ 1 .. Length( res.data ) ] do
            AppendTo( o, "rec( desc := \"", res.descriptions[i], "\",\n     data := ", res.data[i], " ),\n" );
        od;
        AppendTo( o, "];\n" );
        CloseStream( o );
    od;
od;
Print( "#P DONE\n" );
QUIT;
