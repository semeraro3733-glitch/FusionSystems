SetPrintFormattingStatus( "*stdout*", false );
G := Omega( -1, 6, 3 );
Print( "#L |Omega^-(6,3)| = ", Size( G ), "\n" );
vecs := Orbit( G, ImmutableVector( GF(3), [ 1, 0, 0, 0, 0, 0 ] * Z(3)^0 ), OnRight );
Print( "#L orbit of a vector: ", Length( vecs ), "\n" );
hom := ActionHomomorphism( G, vecs, OnRight );
P := Image( hom );
t := Runtime();
mx := MaximalSubgroupClassReps( P );
Print( "#L maximal subgroup orders: ", List( mx, Size ), " (", Runtime() - t, " ms)\n" );
for H in Filtered( mx, H -> Size( H ) = 40320 ) do
    K := PreImage( hom, H );
    Print( "#L subgroup of order ", Size( K ), ", perfect ", IsPerfectGroup( K ), ", centre ", Size( Centre( K ) ), ", irreducible ", MTX.IsIrreducible( GModuleByMats( GeneratorsOfGroup( K ), GF(3) ) ), "\n" );
    T := SylowSubgroup( K, 3 );
    Print( "#L   Sylow 3: ", StructureDescription( T ), ", dim C_V(T) = ", 6 - RankMat( Concatenation( List( GeneratorsOfGroup( T ), g -> TransposedMat( g - One( g ) ) ) ) ),
           ", (rank t-1, rank (t-1)^2) over T#: ", Collected( List( Filtered( AsList( T ), g -> not IsOne( g ) ), g -> [ RankMat( g - One( g ) ), RankMat( ( g - One( g ) )^2 ) ] ) ), "\n" );
od;
