#############################################################################
##
##  h77.g    dim H^1( L, M ) over GF(7), used in the Lemma in the header of tests77.g:
##           L = L_2(49) and M = O (the orthogonal module of Omega_4^-(7), dimension 4), M = 1;
##           L = L_2(7), SL_2(7) and M = Hom( V_a, V_b ), a+b <= 6, V_d the simple module of dimension d (so this is dim Ext^1_L( V_a, V_b ))
##  usage: gap -q -b -o 2g h77.g < /dev/null > ../logs/h77.out
##
p := 7;; F := GF( p );; K := GF( p^2 );; o := One( F );; z := Z( p^2 );; bas := Basis( K, [ One( K ), z ] );;
# dim H^1( G, M ) = dim Z^1 - dim M + dim M^G; Z^1 from a presentation of G on its generators; mats: the matrices of the generators on M (row vectors)
h1 := function( iso, mats ) local n, rels, k, M, r, x, blk, Zd, fix, one;
  n := Length( mats[1] ); one := IdentityMat( n, F ); rels := RelatorsOfFpGroup( Image( iso ) ); k := Length( mats ); M := [];
  for r in rels do blk := List( [ 1 .. k ], i -> NullMat( n, n, F ) );
    for x in LetterRepAssocWord( r ) do if x > 0 then blk := List( blk, b -> b*mats[x] ); blk[x] := blk[x]+one; else blk := List( blk, b -> b*mats[-x]^-1 ); blk[-x] := blk[-x]-mats[-x]^-1; fi; od;
    if not IsOne( Product( List( LetterRepAssocWord( r ), function( x ) if x > 0 then return mats[x]; else return mats[-x]^-1; fi; end ) ) ) then Error( "not a representation" ); fi;
    Add( M, blk ); od;
  Zd := n*k - RankMat( List( [ 1 .. n*k ], c -> Concatenation( List( M, blk -> blk[ QuoInt( c-1, n )+1 ][ (c-1) mod n+1 ] ) ) ) );
  fix := n - RankMat( TransposedMat( Concatenation( List( mats, m -> TransposedMat( m-one ) ) ) ) ); return Zd - n + fix; end;;
# L_2(49) on the hermitian 2 x 2 matrices X -> g^T X g^(7)
tu := s -> [ [ One( K ), s ], [ 0*z, One( K ) ] ];;
hc := function( X ) local c; c := Coefficients( bas, X[1][2] ); return [ X[1][1], X[2][2], c[1], c[2] ]*o; end;; hb := [ [ [ 1, 0 ], [ 0, 0 ] ], [ [ 0, 0 ], [ 0, 1 ] ], [ [ 0, 1 ], [ 1, 0 ] ], [ [ 0, z ], [ z^p, 0 ] ] ]*z^0;;
hm := g -> ImmutableMatrix( F, List( hb, X -> hc( TransposedMat( g )*X*List( g, r -> List( r, x -> x^p ) ) ) ) );;
gens := [ tu( z^0 ), tu( z ), TransposedMat( tu( z^0 ) ), TransposedMat( tu( z ) ) ];; pts := NormedRowVectors( K^2 );; P := Group( List( gens, m -> Permutation( m, pts, OnLines ) ) );;
iso := IsomorphismFpGroupByGenerators( P, GeneratorsOfGroup( P ) );;
Print( "L_2(49), order ", Size( P ), ": dim H^1( L, O ) = ", h1( iso, List( gens, hm ) ), ", dim H^1( L, 1 ) = ", h1( iso, List( gens, m -> IdentityMat( 1, F ) ) ), "\n" );
# SL_2(7): V_d = homogeneous polynomials of degree d-1; Hom( V_a, V_b ) = V_a^* x V_b
sym := function( g, d ) local n, M, i, j, k, l; n := d-1; M := NullMat( d, d, F );
  for i in [ 0 .. n ] do for k in [ 0 .. n-i ] do for l in [ 0 .. i ] do M[i+1][k+l+1] := M[i+1][k+l+1] + Binomial( n-i, k )*g[1][1]^(n-i-k)*g[1][2]^k*Binomial( i, l )*g[2][1]^(i-l)*g[2][2]^l; od; od; od; return ImmutableMatrix( F, M ); end;;
g2 := [ [ [ 1, 1 ], [ 0, 1 ] ], [ [ 1, 0 ], [ 1, 1 ] ] ]*o;; vec := Filtered( AsList( F^2 ), v -> not IsZero( v ) );; Q := Group( List( g2, m -> Permutation( m, vec ) ) );; isq := IsomorphismFpGroupByGenerators( Q, GeneratorsOfGroup( Q ) );;
Print( "SL_2(7), order ", Size( Q ), ": dim Ext^1( V_a, V_b ) for 1 <= a <= b <= 7:\n" );
for a in [ 1 .. 7 ] do for b in [ a .. 7 ] do m := h1( isq, List( g2, g -> KroneckerProduct( TransposedMat( sym( g, a )^-1 ), sym( g, b ) ) ) ); Print( "  a = ", a, ", b = ", b, ": ", m, "\n" ); od; od; QUIT;
