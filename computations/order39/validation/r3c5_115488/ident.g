# Is r3c5.115488 isomorphic to (C9 wr C3) x C9, the Sylow 3-subgroup of SL_5(q), Sp_8(q), Spin_8^+(q)
# for q = 1 mod 9, q <> 1 mod 27?
LoadPackage( "anupq", false );
fam := FS39_ReadFamily( "r3c5", 0 );
S := PcGroupCode( fam[115488].code, FS39_ORDER );
W := WreathProduct( CyclicGroup( IsPermGroup, 9 ), Group( (1,2,3) ) );
T := DirectProduct( W, CyclicGroup( IsPermGroup, 9 ) );
T := Image( IsomorphismPcGroup( T ) );
Print( "orders ", Size( S ), " ", Size( T ), "; ranks ", RankPGroup( S ), " ", RankPGroup( T ), "\n" );
Print( "|Z| ", Size( Centre( S ) ), " ", Size( Centre( T ) ), "; class ", NilpotencyClassOfGroup( S ), " ", NilpotencyClassOfGroup( T ), "\n" );
Print( "IsIsomorphicPGroup: ", IsIsomorphicPGroup( S, T ), "\n" );
# the Sylow 3-subgroup of SL_5(19) directly: diagonal matrices with entries of order dividing 9 and
# determinant 1, and the permutation matrix of a 3-cycle
F := GF( 19 ); z := PrimitiveRoot( F )^2;   # an element of order 9
gens := [];
for i in [ 1 .. 4 ] do
    d := IdentityMat( 5, F ); d[i][i] := z; d[5][5] := z^-1; Add( gens, d );
od;
P := PermutationMat( (1,2,3), 5, F ); Add( gens, P );
U := Group( gens );
Print( "|U| = ", Size( U ), "\n" );
U := Image( IsomorphismPcGroup( U ) );
Print( "IsIsomorphicPGroup( S, Syl_3(SL_5(19)) ): ", IsIsomorphicPGroup( S, U ), "\n" );
QUIT;
