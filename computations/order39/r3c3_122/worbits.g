# The orbit representatives W (levels 1 and 2 of r3c3_122/enum.g) written to r3c3_122/worbits.txt, one line per W:
#   index;dim A;A-orbit number;W-orbit number;W (5 vectors of length 11 in the basis Nbasis, cubes; digits 0-2)
# so that the units of the Stage 1a run (r3c3_122/unit122.g) can be computed independently (1 December 2026).
SetPrintFormattingStatus( "*stdout*", false ); BreakOnError := false;
Read( "r3c3_122/setup.g" );
Bm := Concatenation( Nbasis, cubes ); Binv := Bm^-1;
Hc := List( Hmats, Xm -> Bm * Xm * Binv ); Hcg := Group( Hc );
z := Zero( F3 ); o := One( F3 );
DM := List( Dvecs, v -> v * Binv );
OnSub := OnSubspacesByCanonicalBasis;
padN := v -> Concatenation( v, [ z, z, z ] );
Dsp := VectorSpace( F3, DM );
As := Concatenation( List( AsList( Subspaces( Dsp, 2 ) ), Sp -> TriangulizedMat( BasisVectors( Basis( Sp ) ) ) ), [ TriangulizedMat( DM ) ] );
Aorbs := Orbits( Hcg, As, OnSub );
OUTS := OutputTextFile( "r3c3_122/worbits.txt", false ); SetPrintFormattingStatus( OUTS, false );
idx := 0;
for ia in [ 1 .. Length( Aorbs ) ] do
    A := Aorbs[ia][1];
    HA := Stabilizer( Hcg, A, OnSub );
    lD := Filtered( DM, v -> RankMat( Concatenation( A, [ v ] ) ) > Length( A ) ){[ 1 .. 3 - Length( A ) ]};
    Nfull := List( IdentityMat( 8, F3 ), padN );
    K := ShallowCopy( lD );
    for v in Nfull do if RankMat( Concatenation( A, K, [ v ] ) ) > Length( A ) + Length( K ) then Add( K, v ); fi; od;
    Ws := [];
    for Xs in AsList( Subspaces( VectorSpace( F3, K ), 5 - Length( A ) ) ) do
        Xb := BasisVectors( Basis( Xs ) );
        if Length( lD ) > 0 and RankMat( Concatenation( Xb, lD ) ) < Length( Xb ) + Length( lD ) then continue; fi;
        Add( Ws, TriangulizedMat( Concatenation( A, Xb ) ) );
    od;
    Worbs := Orbits( HA, Ws, OnSub );
    for iw in [ 1 .. Length( Worbs ) ] do
        idx := idx + 1;
        W := Worbs[iw][1];
        AppendTo( OUTS, idx, ";", Length( A ), ";", ia, ";", iw, ";",
                  JoinStringsWithSeparator( List( W, v -> Concatenation( List( v, x -> String( IntFFE( x ) ) ) ) ), "," ), "\n" );
    od;
od;
CloseStream( OUTS );
Print( "#I  ", idx, " W representatives written\n" );
QUIT;
