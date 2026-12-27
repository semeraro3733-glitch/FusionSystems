#############################################################################
##
##  h12.g    dim H^1 and H^2 over GF(5) for L_2(25) on the modules O (orthogonal, dimension 4), Ad (adjoint, dimension 6) and the trivial
##           module, and for A_5 on the 3-dimensional module (used in ../THEORY.md, Lemma 2 and Proposition 3)
##  usage: gap -q -b -o 2g h12.g < /dev/null > ../logs/h12.out
##
F5 := GF( 5 );; F25 := GF( 25 );; o5 := One( F5 );; bas := Basis( F25, [ One( F25 ), Z( 25 ) ] );;
blow := function( m ) local n, i, j, k, r, c; n := Length( m ); r := NullMat( 2*n, 2*n, F5 ); for i in [ 1 .. n ] do for k in [ 1, 2 ] do for j in [ 1 .. n ] do c := Coefficients( bas, bas[k]*m[i][j] ); r[2*i-2+k][2*j-1] := c[1]; r[2*i-2+k][2*j] := c[2]; od; od; od; return ImmutableMatrix( F5, r ); end;;
sq := function( m ) local a, b, c, d; a := m[1][1]; b := m[1][2]; c := m[2][1]; d := m[2][2]; return [ [ a^2, 2*a*b, b^2 ], [ a*c, a*d+b*c, b*d ], [ c^2, 2*c*d, d^2 ] ]; end;;
z := Z( 25 );; tu := function( s ) return [ [ One( F25 ), s ], [ 0*z, One( F25 ) ] ]; end;;
hb := [ [ [ 1, 0 ], [ 0, 0 ] ], [ [ 0, 0 ], [ 0, 1 ] ], [ [ 0, 1 ], [ 1, 0 ] ], [ [ 0, z ], [ z^5, 0 ] ] ]*z^0;;
hc := function( X ) local c; c := Coefficients( bas, X[1][2] ); return [ X[1][1], X[2][2], c[1], c[2] ]*o5; end;;
hm := g -> ImmutableMatrix( F5, List( hb, X -> hc( TransposedMat( g )*X*List( g, r -> List( r, x -> x^5 ) ) ) ) );;
# dim H^1( G, M ) = dim Z^1 - dim M + dim M^G; Z^1 from a presentation on the generators of G
h1 := function( G, mats ) local n, iso, F, rels, gens, k, M, r, row, w, i, j, x, blk, Z, fix, acc, one, img;
  n := Length( mats[1] ); one := IdentityMat( n, F5 ); iso := IsomorphismFpGroupByGenerators( G, GeneratorsOfGroup( G ) ); rels := RelatorsOfFpGroup( Image( iso ) ); k := Length( mats ); M := [];
  # a cocycle is given by the values d(g_i); for a relator w the value d(w) is a linear combination: columns = coordinates of d(w)
  for r in rels do acc := one; blk := List( [ 1 .. k ], i -> NullMat( n, n, F5 ) );
    for x in LetterRepAssocWord( r ) do if x > 0 then blk := List( blk, b -> b*mats[x] ); blk[x] := blk[x]+one; else blk := List( blk, b -> b*mats[-x]^-1 ); blk[-x] := blk[-x]-mats[-x]^-1; fi; od;
    Add( M, blk ); od;
  Z := n*k - RankMat( List( [ 1 .. n*k ], c -> Concatenation( List( M, blk -> blk[ QuoInt( c-1, n )+1 ][ (c-1) mod n+1 ] ) ) ) );
  fix := n - RankMat( TransposedMat( Concatenation( List( mats, m -> TransposedMat( m-one ) ) ) ) ); return Z - n + fix; end;;
gens := [ tu( z^0 ), tu( z ), TransposedMat( tu( z^0 ) ), TransposedMat( tu( z ) ) ];; pts := NormedRowVectors( F25^2 );; P := Group( List( gens, m -> Permutation( m, pts, OnLines ) ) );;
for typ in [ [ "O", List( gens, hm ) ], [ "Ad", List( gens, m -> blow( sq( m ) ) ) ], [ "trivial", List( gens, m -> IdentityMat( 1, F5 ) ) ] ] do
  Print( "L_2(25), |L| = ", Size( P ), ", module ", typ[1], ": dim H^1 = ", h1( P, typ[2] ), ", dim H^2 = ", Length( TwoCohomologyGeneric( P, GModuleByMats( typ[2], F5 ) ).cohomology ), "\n" ); od;
gens := [ [ [ 1, 1 ], [ 0, 1 ] ], [ [ 1, 0 ], [ 1, 1 ] ] ]*o5;; pts := NormedRowVectors( F5^2 );; P := Group( List( gens, m -> Permutation( m, pts, OnLines ) ) );; m3 := List( gens, m -> ImmutableMatrix( F5, sq( m ) ) );;
Print( "A_5, |L| = ", Size( P ), ", module of dimension 3: dim H^1 = ", h1( P, m3 ), ", dim H^2 = ", Length( TwoCohomologyGeneric( P, GModuleByMats( m3, F5 ) ).cohomology ), "\n" ); QUIT;
