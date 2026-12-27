# The G6-classes of T6 = rho(Aut_S(P)) (scripts/c9e5.g, FS39_C9E5Setup) for the groups whose Stage 2 is INCOMPLETE at
# the candidate P = C9 x 3^5: p9.29515 and p9.29516 (2187#5994, unit 24, helper A) and p9.106293-106298 (2187#6581,
# lines 1-6 of validation/c3gen/res9x_2187_6581.txt, unit 167, helper C; codes built as in validation/c3gen/stage9.g).
# The candidates in G6 of scripts/c9e5.g depend only on this class (the cache of c9e5.g, 14 December 2026).
#   run: gap -q -b validation/p9_29515/t6classes.g  (optional C9E5FILE: the c9e5.g to read after stage2.g)
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
if IsBound( C9E5FILE ) then Read( C9E5FILE ); fi;
FS39_USE_C9E5 := true;
GRPS := [ [ "p9.29515", 2377963077522874334691445475461536319768586224392 ],
          [ "p9.29516", 3170650941370695550985649019224330606983255032584 ] ];
PORD := 2187; PID := 6581;
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
Check9B( FS39_Path( "validation/c3gen/nodes9x_2187_6581.txt" ) );
LINES9 := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_6581.txt" ) ), "\n" );
for IDX9 in [ 1 .. 6 ] do
    W9 := SplitString( LINES9[IDX9], " " );
    if W9[1] <> "R" or Length( W9[2] ) <> 2 * m then Error( "bad line ", IDX9 ); fi;
    P9 := List( [ 1 .. m ], i -> [ IntChar( W9[2][2*i-1] ) - 48, IntChar( W9[2][2*i] ) - 48 ] ) * one;
    Add( GRPS, [ Concatenation( "p9.", String( 106292 + IDX9 ) ), CodePcGroup( MakeS9( P9 ) ) ] );
od;
for G9 in GRPS do Print( "#CODE ", G9[1], " ", G9[2], "\n" ); od;
T6S := [];
for G9 in GRPS do
    t9 := Runtime();
    S9 := PcGroupCode( G9[2], 3^9 );
    cheap9 := FS38_Cheap( S9 );
    for c9 in cheap9.cands do
        E9 := SubgroupNC( S9, GeneratorsOfGroup( c9.E ) );
        if Size( E9 ) <> 3^7 or not IsAbelian( E9 ) then continue; fi;
        su9 := FS39_C9E5Setup( S9, E9 );
        if su9 = fail then Print( "#T6 ", G9[1], " ", AbelianInvariants( E9 ), ": not of this kind\n" ); continue; fi;
        if su9 = [] then Print( "#T6 ", G9[1], ": Aut_S(P) meets R, no candidate\n" ); continue; fi;
        T69 := su9.T6;
        CU9 := NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( T69 ), t -> TransposedMat( t - t^0 ) ) ) ) );
        UT9 := Filtered( Concatenation( List( GeneratorsOfGroup( T69 ), t -> List( [ 2 .. 6 ], i -> IdentityMat( 6, GF(3) )[i] * ( t - t^0 ) ) ) ), x -> not IsZero( x ) );
        k9 := First( [ 1 .. Length( T6S ) ], j -> FS39_C9E5ConjugateT( T6S[j][2], T69 ) <> fail );
        if k9 = fail then Add( T6S, [ G9[1], T69 ] ); k9 := Length( T6S ); fi;
        Print( "#T6 ", G9[1], ": class ", k9, " (first ", T6S[k9][1], "), dim C_{L+U}(T6) ", Length( CU9 ), ", dim [U, T6] ",
               RankMat( UT9 ), ", |Out(P)| = ", Size( su9.outd.Mbar ), ", |R| = ", Size( su9.R ), " (", Runtime() - t9, " ms)\n" );
    od;
od;
Print( "#T6 classes: ", Length( T6S ), ": ", List( T6S, x -> x[1] ), "\n" );
Print( "#T6 DONE\n" );
QUIT;
