# rerun.g (14 December 2026): p9.118929 (parent 2187#9107, Stage 2 of the local p9 loop resumed here,
# from 14:46 UTC 14 December with the checkpoint of the batch run (Borels 1-5): logs/stage2_p9.118929_result.log, seed 1).
# The group is rebuilt from validation/c3gen/res9x_2187_9107.txt (line = index - 118473, units9s_manifest.txt), its
# code compared with the line of data/stage1a/p9/u184_codes.txt (the code of the local run), and Stage 2 is run with
# the random seed 2 (systems in systems_118929_seed2.g, log and checkpoint stage2_118929_seed2*); the descriptions are
# compared, as multisets, with those of data/systems/p9.118929.g (seed 1).
# As validation/p9_9107_sys/rerun.g.  run (in order39): gap -q -b -o 4g validation/p9_118929_sys/rerun.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
PORD := 2187; PID := 9107;
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
Check9B( FS39_Path( "validation/c3gen/nodes9x_2187_9107.txt" ) );
LINES9 := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_9107.txt" ) ), "\n" );
ID9 := 118929;
W9 := SplitString( LINES9[ID9 - 118473], " " );
if W9[1] <> "R" or Length( W9[2] ) <> 2 * m then Error( "bad line ", ID9 - 118473 ); fi;
P9 := List( [ 1 .. m ], i -> [ IntChar( W9[2][2*i-1] ) - 48, IntChar( W9[2][2*i] ) - 48 ] ) * one;
CODE := CodePcGroup( MakeS9( P9 ) );
Print( "#CODE p9.", ID9, " ", CODE, "\n" );
UCODE := fail;
for l in SplitString( StringFile( FS39_Path( "data/stage1a/p9/u184_codes.txt" ) ), "\n" ) do
    if StartsWith( l, Concatenation( String( ID9 ), ";" ) ) then UCODE := Int( SplitString( l, ";" )[5] ); fi;
od;
Print( "#CODE p9.", ID9, " equal to the line of u184_codes.txt: ", CODE = UCODE, "\n" );
S := PcGroupCode( CODE, 3^9 );
Print( "#S p9.", ID9, ": |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", nilpotency class ",
       NilpotencyClassOfGroup( S ), ", rank ", RankPGroup( S ), ", abelian invariants ", AbelianInvariants( S ), "\n" );
FS39_SEED := 2;
t := Runtime();
res := FS39_Stage2( S, "p9.118929 (seed 2)", FS39_Path( "validation/p9_118929_sys/stage2_118929_seed2.log" ),
                    FS39_Path( "validation/p9_118929_sys/stage2_118929_seed2_ckpt.txt" ) );
Print( "#P p9.", ID9, " seed 2: ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
o := OutputTextFile( FS39_Path( "validation/p9_118929_sys/systems_118929_seed2.g" ), false );
SetPrintFormattingStatus( o, false );
AppendTo( o, "# the systems of p9.118929, Stage 2 with the random seed 2 (validation/p9_118929_sys/rerun.g)\n" );
AppendTo( o, "P9_CODE := ", CODE, ";\nP9_SYSTEMS := [\n" );
for i in [ 1 .. Length( res.data ) ] do
    AppendTo( o, "rec( desc := \"", res.descriptions[i], "\",\n     data := ", res.data[i], " ),\n" );
od;
AppendTo( o, "];\n" );
CloseStream( o );
# the descriptions as multisets of (|Out_F(S)| part, sorted essential parts), seed 2 against seed 1
Key := function( line )
    local pos;
    pos := PositionSublist( line, "; essentials: " );
    if pos = fail then return [ line, [] ]; fi;
    return [ line{ [ 1 .. pos - 1 ] }, SortedList( List( SplitString( line{ [ pos + 14 .. Length( line ) ] }, ";" ), NormalizedWhitespace ) ) ];
end;
Read( FS39_Path( "data/systems/p9.118929.g" ) );
k1 := SortedList( List( FS39_SYSTEMS, r -> Key( r.desc ) ) );
k2 := SortedList( List( res.descriptions, Key ) );
Print( "#P seed 1 (data/systems/p9.118929.g): ", Length( k1 ), " systems; seed 2: ", Length( k2 ), "; same multiset of descriptions: ", k1 = k2, "\n" );
for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
Print( "#P DONE\n" );
QUIT;
