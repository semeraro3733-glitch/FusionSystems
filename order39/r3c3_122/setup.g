# Setup for the enumeration of the descendants of 3^6#122 with condition C at the line <x1> (r3c3_122/notes.md),
# 1 December 2026: coordinates of the multiplicator M (3^11) of the 3-covering group Qs, the nucleus N (3^8), the
# subspace D = [Lambda^2 V, x1] of N, the cubes c_i = x_i^3 (a complement of N in M), and the action on M of the
# automorphisms of Qs induced by the stabilizer of <x1> in GL_3(3).
LoadPackage( "anupq", false );
Q122 := SmallGroup( 729, 122 );
Qs := PqPCover( Q122 );
pc := Pcgs( Qs );
xs := pc{[ 1 .. 3 ]};
mg := pc{[ 7 .. Length( pc ) ]};
F3 := GF( 3 );
Mvec := g -> ExponentsOfPcElement( pc, g ){[ 7 .. Length( pc ) ]} * One( F3 );
Melt := v -> Product( [ 1 .. Length( mg ) ], i -> mg[i]^IntFFE( v[i] ) );
Nsub := PCentralSeries( Qs, 3 )[3];
Nbasis := SemiEchelonMat( List( GeneratorsOfGroup( Nsub ), Mvec ) ).vectors;
if Length( Nbasis ) <> 8 then Error( "N" ); fi;
cubes := List( xs, x -> Mvec( x^3 ) );
if RankMat( Concatenation( Nbasis, cubes ) ) <> 11 then Error( "the cubes are not a complement of N" ); fi;
Dvecs := List( [ Comm( Comm( xs[1], xs[2] ), xs[1] ), Comm( Comm( xs[1], xs[3] ), xs[1] ), Comm( Comm( xs[2], xs[3] ), xs[1] ) ], Mvec );
if RankMat( Dvecs ) <> 3 or RankMat( Concatenation( Nbasis, Dvecs ) ) <> 8 then Error( "D" ); fi;
# the automorphism of Qs with x_i -> prod_j x_j^A[i][j], and its matrix on M (rows: images of the basis mg)
AutOfMat := function( A )
    local imgs, phi;
    imgs := List( [ 1 .. 3 ], i -> Product( [ 1 .. 3 ], j -> xs[j]^IntFFE( A[i][j] ) ) );
    phi := GroupHomomorphismByImagesNC( Qs, Qs, xs, imgs );
    return List( mg, m -> Mvec( Image( phi, m ) ) );
end;
# the stabilizer of the line <x1> (row vector e1): A[1] in <e1>
GL3 := GL( 3, F3 );
H3 := Stabilizer( GL3, [ One( F3 ), Zero( F3 ), Zero( F3 ) ], OnLines );
Hgens3 := GeneratorsOfGroup( H3 );
Hmats := List( Hgens3, AutOfMat );
Hmat := Group( Hmats );
Print( "#I  |stabilizer of <x1> in GL_3(3)| = ", Size( H3 ), ", |its image on M| = ", Size( Hmat ), "\n" );
# checks: N, D, the line of c1 invariant
for Xm in Hmats do
    if RankMat( Concatenation( Nbasis, Nbasis * Xm ) ) <> 8 then Error( "N not invariant" ); fi;
    if RankMat( Concatenation( Dvecs, Dvecs * Xm ) ) <> 3 then Error( "D not invariant" ); fi;
    if RankMat( [ cubes[1], cubes[1] * Xm ] ) <> 1 then Error( "<c1> not invariant" ); fi;
od;
# the action on M is a homomorphism H3 -> GL(M): check on random products
for i in [ 1 .. 5 ] do
    a := Random( H3 ); b := Random( H3 );
    if AutOfMat( a * b ) <> AutOfMat( a ) * AutOfMat( b ) and AutOfMat( a * b ) <> AutOfMat( b ) * AutOfMat( a ) then Error( "not a homomorphism" ); fi;
od;
Print( "#I  setup checks passed\n" );
