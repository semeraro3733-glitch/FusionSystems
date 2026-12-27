# The G6-classes of T6 (as t6u145.g) for helper B's u142 groups of the same kind (14 December 2026, 10:20 UTC): B
# reported p9.86594, 86604 and 86614 (unit 142, parent 2187#6576) INCOMPLETE with |G| = 951132948480 = 2|GL_5(3)|; B's
# Stage 1a has two more u142 survivors with the same candidate of order 2187 and rank 6 (86581, 86626).  Unit 142 is
# lines 12001-14185 of validation/c3gen/res9x_2187_6576.txt with offset 72483, so p9.<i> is line i - 72483.  The codes
# are built here from the residual lines and compared with the first group of each known class: p9.29515 (class 1),
# p9.89873 (class 2) and p9.89887 (class 3), by FS39_C9E5ConjugateT.
#   run: gap -q -b validation/p9_29515/t6u142.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
FS39_USE_C9E5 := true;
GRPS := [ [ "p9.29515", 2377963077522874334691445475461536319768586224392 ],
          [ "p9.89873", 2377962969086889204806777125372517982186933715720 ],
          [ "p9.89887", 1981679441633247326265780308551231849810865292040 ] ];
PORD := 2187; PID := 6576;
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
Check9B( FS39_Path( "validation/c3gen/nodes9x_2187_6576.txt" ) );
LINES9 := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_6576.txt" ) ), "\n" );
for ID9 in [ 86594, 86604, 86614, 86581, 86626 ] do
    W9 := SplitString( LINES9[ID9 - 72483], " " );
    if W9[1] <> "R" or Length( W9[2] ) <> 2 * m then Error( "bad line ", ID9 - 72483 ); fi;
    P9 := List( [ 1 .. m ], i -> [ IntChar( W9[2][2*i-1] ) - 48, IntChar( W9[2][2*i] ) - 48 ] ) * one;
    Add( GRPS, [ Concatenation( "p9.", String( ID9 ) ), CodePcGroup( MakeS9( P9 ) ) ] );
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
