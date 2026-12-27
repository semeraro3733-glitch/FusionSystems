# p9.89817 (unit 145, parent 2187#9109): helper A found 3 systems (14 December 2026, 07:44 UTC report:
# "p9.89817;3;4507;").  Here: the group from validation/c3gen/res9x_2187_9109.txt (line 89817 - 88572 = 1245, as in
# validation/p9_29515/t6u145.g), its code, and Stage 2 with the random seeds 1 and 2; the systems (descriptions and
# data) go to validation/p9_89817/systems_seed<s>.g.  Also the code of p9.89815 (line 1243), checked against the
# code helper A sent.
#   run: gap -q -b -o 4g validation/p9_89817/rerun.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
PORD := 2187; PID := 9109;
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
Check9B( FS39_Path( "validation/c3gen/nodes9x_2187_9109.txt" ) );
LINES9 := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_9109.txt" ) ), "\n" );
CODES := rec();
for ID9 in [ 89815, 89817 ] do
    W9 := SplitString( LINES9[ID9 - 88572], " " );
    if W9[1] <> "R" or Length( W9[2] ) <> 2 * m then Error( "bad line ", ID9 - 88572 ); fi;
    P9 := List( [ 1 .. m ], i -> [ IntChar( W9[2][2*i-1] ) - 48, IntChar( W9[2][2*i] ) - 48 ] ) * one;
    CODES.(String( ID9 )) := CodePcGroup( MakeS9( P9 ) );
    Print( "#CODE p9.", ID9, " ", CODES.(String( ID9 )), "\n" );
od;
Print( "#CHECK p9.89815 code equals helper A's: ", CODES.89815 = 161085750692920207159391182270607384053940992, "\n" );
S := PcGroupCode( CODES.89817, 3^9 );
Print( "#S p9.89817: |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", nilpotency class ",
       NilpotencyClassOfGroup( S ), ", rank ", RankPGroup( S ), ", abelian invariants ", AbelianInvariants( S ), "\n" );
for seed in [ 1, 2 ] do
    FS39_SEED := seed;
    t := Runtime();
    res := FS39_Stage2( S, Concatenation( "p9.89817 (seed ", String( seed ), ")" ),
                        FS39_Path( Concatenation( "validation/p9_89817/stage2_seed", String( seed ), ".log" ) ),
                        FS39_Path( Concatenation( "validation/p9_89817/stage2_seed", String( seed ), "_ckpt.txt" ) ) );
    Print( "#P seed ", seed, ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
    for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
    o := OutputTextFile( FS39_Path( Concatenation( "validation/p9_89817/systems_seed", String( seed ), ".g" ) ), false );
    SetPrintFormattingStatus( o, false );
    AppendTo( o, "# the systems of p9.89817, Stage 2 with the random seed ", seed, " (validation/p9_89817/rerun.g)\n" );
    AppendTo( o, "P9_89817_CODE := ", CODES.89817, ";\nP9_89817_SYSTEMS_SEED", seed, " := [\n" );
    for i in [ 1 .. Length( res.data ) ] do
        AppendTo( o, "rec( desc := \"", res.descriptions[i], "\",\n     data := ", res.data[i], " ),\n" );
    od;
    AppendTo( o, "];\n" );
    CloseStream( o );
od;
Print( "#P DONE\n" );
QUIT;
