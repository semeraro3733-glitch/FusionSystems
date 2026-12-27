# dim H^1(G, M) over GF(3) via complement classes in the affine group M : G
H1dim := function( mats )
    local F3, n, G, vecs, aff, gens, A, Mg, cc, one;
    F3 := GF(3); n := Length( mats[1] ); one := One( F3 );
    # affine matrices [[g,0],[0..0,1]] and translations, acting on row vectors (x,1)
    gens := List( mats, g -> Concatenation( List( g, r -> Concatenation( r, [ 0*one ] ) ), [ Concatenation( ListWithIdenticalEntries( n, 0*one ), [ one ] ) ] ) );
    Mg := List( [ 1 .. n ], i -> Concatenation( List( IdentityMat( n, F3 ), r -> Concatenation( r, [ 0*one ] ) ), [ Concatenation( IdentityMat( n, F3 )[i], [ one ] ) ] ) );
    A := Group( Concatenation( gens, Mg ) );
    vecs := Filtered( Elements( F3^(n+1) ), v -> v[n+1] = one );
    A := Action( A, vecs, OnRight );
    Mg := Subgroup( A, List( Mg, m -> Permutation( m, vecs, OnRight ) ) );
    cc := ComplementClassesRepresentatives( A, Mg );
    return [ Size( Mg ), Length( cc ), LogInt( Length( cc ), 3 ) ];
end;
F3 := GF(3);
A6 := AlternatingGroup( 6 );
pm := PermutationGModule( A6, F3 );
subs := MTX.BasesSubmodules( pm );
one := First( subs, b -> Length( b ) = 1 );
aug := First( subs, b -> Length( b ) = 5 );
N5 := MTX.InducedActionSubmodule( pm, aug );
H4 := MTX.InducedActionFactorModule( N5, First( MTX.BasesSubmodules( N5 ), b -> Length( b ) = 1 ) );
Print( "A6 heart 4: ", H1dim( H4.generators ), " abs.irr ", MTX.IsAbsolutelyIrreducible( H4 ), "\n" );
Print( "A6 N5 (1|4): ", H1dim( N5.generators ), "\n" );
Q5 := MTX.InducedActionFactorModule( pm, one );
Print( "A6 Q5 (4|1)/: ", H1dim( Q5.generators ), "\n" );
# M11 5-dim modules
M11 := MathieuGroup( 11 );
irr := IrreducibleModules( M11, F3, 5 );
for m in irr[2] do
  if m.dimension = 5 then Print( "M11 dim 5: ", H1dim( m.generators ), "\n" ); fi;
od;
QUIT;
