# S_1 is isomorphic to C_P(Z_2(P)), P a Sylow 5-subgroup of the Monster.
# P is a Sylow 5-subgroup of the maximal subgroup 5^{1+6}_+ : 2.J_2 : 4 of the Monster (ATLAS); it is constructed as 5^{1+6} : T with
# T a Sylow 5-subgroup of 2.J_2 < Sp_6(5), as matrices of degree 8 over GF(5):
#     [ 1 v c ]
#     [ 0 A * ]      (A in T, v in GF(5)^6, c in GF(5); * is determined by v and A)
#     [ 0 0 1 ]
# usage: gap -q -b -o 2g -l ";../../../gap" monster.g < /dev/null
LoadPackage( "anupq", false );; LoadPackage( "autpgrp", false );;
Read( "lib.g" );
f := GF( 5 );; on := One( f );;
# standard generators of 2.J_2 in GL_6(5): files 2J2G1-f5r6B0.m1 and .m2 of the ATLAS of Group Representations
# (http://atlas.math.rwth-aachen.de/Atlas/spor/J2/mtx/), checksums as listed in the package AtlasRep
AG := [ [ "010000", "400000", "000100", "004000", "000001", "000040" ], [ "001000", "044000", "121000", "000010", "204441", "323001" ] ];;
G := Group( List( AG, m -> List( m, r -> List( r, c -> Int( [ c ] )*on ) ) ) );;
Print( "|2.J_2| = ", Size( G ), " (2*|J_2| = ", 2*604800, "), centre of order ", Size( Center( G ) ), ", simple quotient: ", IsSimpleGroup( Image( IsomorphismPermGroup( G ) )/Center( Image( IsomorphismPermGroup( G ) ) ) ), "\n" );
# the invariant symplectic form: g J g^T = J
eq := Concatenation( List( GeneratorsOfGroup( G ), g -> TransposedMat( List( [ 1 .. 36 ], function( k )
        local e; e := NullMat( 6, 6, f ); e[ QuoInt( k-1, 6 )+1 ][ RemInt( k-1, 6 )+1 ] := on; return Flat( g*e*TransposedMat( g ) - e ); end ) ) ) );;
ns := TriangulizedNullspaceMat( TransposedMat( eq ) );; J := List( [ 1 .. 6 ], i -> ns[1]{ [ 6*i-5 .. 6*i ] } );;
Print( "invariant forms: dimension ", Length( ns ), ", alternating: ", TransposedMat( J ) = -J, ", rank ", RankMat( J ), "\n" );
T := SylowSubgroup( G, 5 );;
emb := function( v, A ) local m, i, j; m := IdentityMat( 8, f );
  for i in [ 1 .. 6 ] do m[1][i+1] := v[i]; for j in [ 1 .. 6 ] do m[i+1][j+1] := A[i][j]; od; od;
  if A = A^0 then for i in [ 1 .. 6 ] do m[i+1][8] := ( J*v )[i]; od; fi; return m; end;;
P := Group( Concatenation( List( IdentityMat( 6, f ), v -> emb( v, IdentityMat( 6, f ) ) ), List( GeneratorsOfGroup( T ), A -> emb( 0*[ 1 .. 6 ]*on, A ) ) ) );;
P := Image( IsomorphismPcGroup( P ) );;
ucs := UpperCentralSeries( P );; Z2 := ucs[ Length( ucs )-2 ];; C := Centralizer( P, Z2 );;
Print( "|P| = 5^", LogInt( Size( P ), 5 ), ", |Z(P)| = ", Size( Center( P ) ), ", |Z_2(P)| = ", Size( Z2 ), ", |C_P(Z_2(P))| = 5^", LogInt( Size( C ), 5 ), "\n" );
C := Image( IsomorphismPcGroup( C ) );;
for bb in [ [ "1", w0^0 ] ] do
  Print( "C_P(Z_2(P)) isomorphic to S_", bb[1], ": ", IsIsomorphicPGroup( C, mk( bb[2] ) ), "\n" );
od;
QUIT;
