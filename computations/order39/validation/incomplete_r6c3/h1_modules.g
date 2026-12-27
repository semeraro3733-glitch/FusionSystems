# H^1(G, M) by Fox calculus for a matrix group G <= GL(d, q) on row vectors, and the data of the
# candidate modules M of the sharper bound (validation/incomplete_r6c3/README.md, part 2; 29 November 2026).
#   gap -q -b h1_modules.g        (output: h1_modules.txt)
SetPrintFormattingStatus( "*stdout*", false );
# H^1(G, M) for a matrix group G <= GL(d, q) acting on row vectors (right action), by Fox calculus
H1Dim := function( G )
    local F, gens, d, hom, fp, rels, k, one, big, r, w, n, j, R, i, s, blocks, rank, dimZ, dimB, Cfix;
    gens := GeneratorsOfGroup( G ); k := Length( gens );
    d := Length( gens[1] ); F := FieldOfMatrixGroup( G ); one := One( gens[1] );
    hom := IsomorphismFpGroupByGenerators( G, gens );
    fp := Range( hom );
    rels := RelatorsOfFpGroup( fp );
    big := [];
    for r in rels do
        w := LetterRepAssocWord( r ); n := Length( w );
        blocks := List( [ 1 .. k ], i -> NullMat( d, d, F ) );
        R := one;
        for j in [ n, n - 1 .. 1 ] do
            i := AbsInt( w[j] );
            if w[j] > 0 then
                blocks[i] := blocks[i] + R;
                R := gens[i] * R;
            else
                blocks[i] := blocks[i] - gens[i]^-1 * R;
                R := gens[i]^-1 * R;
            fi;
        od;
        Add( big, Concatenation( blocks ) );   # kd x d
    od;
    big := TransposedMat( Concatenation( List( big, TransposedMat ) ) );   # kd x (d * #rels)
    rank := RankMat( big );
    dimZ := k * d - rank;
    Cfix := NullspaceMat( TransposedMat( Concatenation( List( gens, g -> TransposedMat( g - one ) ) ) ) );
    dimB := d - Length( Cfix );
    return dimZ - dimB;
end;
Report := function( name, G )
    local T, cl, ranks, CT, F, d;
    F := FieldOfMatrixGroup( G ); d := DimensionOfMatrixGroup( G );
    T := SylowSubgroup( G, 3 );
    ranks := Collected( List( Filtered( AsList( T ), t -> not IsOne( t ) ), t -> RankMat( t - One( t ) ) ) );
    CT := Length( NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( T ), g -> TransposedMat( g - One( g ) ) ) ) ) ) );
    Print( "#", name, ": |G| = ", Size( G ), ", dim ", d, ", |T| = ", Size( T ), ", ranks of t-1 on T#: ", ranks, ", dim C_M(T) = ", CT,
           ", dim H^1(G, M) = ", H1Dim( G ), ", dim H^1(G, M^*) = ", H1Dim( Group( List( GeneratorsOfGroup( G ), g -> TransposedMat( g^-1 ) ) ) ), "\n" );
end;
# checks against known values
# known values: C3 on the trivial module GF(3): H^1 = Hom(C3, GF(3)) = 1-dim
Print( "#C3 trivial: ", H1Dim( Group( [ [ [ Z(3)^0 ] ] ] ) ), " (expected 1; trivial action: the group is trivial as a matrix group, so use C3 on GF(3)^2 by a Jordan block instead)\n" );
# C3 = <J2> on GF(3)^2 (Jordan block): H^1(C3, M) for the indecomposable 2-dim module = 1? (H^1(C_p, M) = ker(N)/im(g-1), N = 1+g+g^2)
J := [ [ 1, 1 ], [ 0, 1 ] ] * Z(3)^0;
Print( "#C3 on J2: ", H1Dim( Group( J ) ), " (expected: ker N = all (N = 1+J+J^2 = 0 for J2 in char 3 since (J-1)^2 = 0 and 1+J+J^2 = (J-1)^2), im(J-1) = 1-dim, so 2 - 1 = 1)\n" );
# C3 on the regular module J3 (free): H^1 = 0
J3 := [ [ 1, 1, 0 ], [ 0, 1, 1 ], [ 0, 0, 1 ] ] * Z(3)^0;
Print( "#C3 on J3 (free): ", H1Dim( Group( J3 ) ), " (expected 0)\n" );
# SL(2,4) = A5 on GF(4)^2 over GF(2): H^1 = GF(4), dim 2 over GF(2)
B4 := Basis( GF( 4 ) );
Print( "#SL(2,4) natural over GF(2): ", H1Dim( Group( List( GeneratorsOfGroup( SL( 2, 4 ) ), m -> BlownUpMat( B4, m ) ) ) ), " (expected 2)\n" );
# SL(2,8) on GF(8)^2 over GF(2): H^1 = GF(8), dim 3
B8 := Basis( GF( 8 ) );
Print( "#SL(2,8) natural over GF(2): ", H1Dim( Group( List( GeneratorsOfGroup( SL( 2, 8 ) ), m -> BlownUpMat( B8, m ) ) ) ), " (expected 3)\n" );
# SL(2,5) natural over GF(5): H^1 = 0
Print( "#SL(2,5) natural: ", H1Dim( SL( 2, 5 ) ), " (expected 0)\n" );
# A different generating set for SL(2,9) on GF(9)^2 and for Omega-(4,3): the values must not change
B := Basis( GF( 9 ) );
G2 := Group( List( GeneratorsOfGroup( SL( 2, 9 ) ), m -> BlownUpMat( B, m ) ) );
G2b := Group( List( [ 1 .. 3 ], i -> PseudoRandom( G2 ) ) );
Print( "#SL(2,9) other generators: |G| = ", Size( G2b ), ", H^1 = ", H1Dim( G2b ), "\n" );
O4 := Omega( -1, 4, 3 );
O4b := Group( List( [ 1 .. 3 ], i -> PseudoRandom( O4 ) ) );
Print( "#Omega-(4,3) other generators: |G| = ", Size( O4b ), ", H^1 = ", H1Dim( O4b ), "\n" );
# the candidate modules
Report := function( name, G )
    local T, ranks, CT, d;
    d := DimensionOfMatrixGroup( G );
    T := SylowSubgroup( G, 3 );
    ranks := Collected( List( Filtered( AsList( T ), t -> not IsOne( t ) ), t -> RankMat( t - One( t ) ) ) );
    CT := Length( NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( T ), g -> TransposedMat( g - One( g ) ) ) ) ) ) );
    Print( "#", name, ": |G| = ", Size( G ), ", dim ", d, ", |T| = ", Size( T ), ", ranks of t-1 on T#: ", ranks, ", dim C_M(T) = ", CT,
           ", dim H^1(G, M) = ", H1Dim( G ), ", dim H^1(G, M^*) = ", H1Dim( Group( List( GeneratorsOfGroup( G ), g -> TransposedMat( g^-1 ) ) ) ), "\n" );
end;
Report( "A6 = Omega-(4,3)", Omega( -1, 4, 3 ) );
Report( "SL(2,9) on GF(9)^2", G2 );
for M in Filtered( IrreducibleModules( MathieuGroup( 11 ), GF( 3 ), 0 )[2], M -> M.dimension <= 7 and M.dimension > 1 ) do
    Report( Concatenation( "M11 dimension ", String( M.dimension ) ), Group( M.generators ) );
od;
for M in Filtered( IrreducibleModules( AlternatingGroup( 6 ), GF( 3 ), 0 )[2], M -> M.dimension <= 7 and M.dimension > 1 ) do
    Report( Concatenation( "A6 dimension ", String( M.dimension ), " (MeatAxe)" ), Group( M.generators ) );
od;
for M in Filtered( IrreducibleModules( SL( 2, 9 ), GF( 3 ), 0 )[2], M -> M.dimension <= 7 and M.dimension > 1 ) do
    Report( Concatenation( "SL(2,9) dimension ", String( M.dimension ), " (MeatAxe)" ), Group( M.generators ) );
od;
QUIT;
