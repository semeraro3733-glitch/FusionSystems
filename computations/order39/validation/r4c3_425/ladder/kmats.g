# The kernel K of Aut(Q) -> GL(Q/Phi(Q)) acting on the multiplicator: central automorphisms x -> x d(x),
# d : Q/Phi(Q) -> Phi(Q) = <z1, z2>; writes their matrices (rows = images of m1..m13) to kmats425.g.
F3 := GF(3);
Read( "qs425.g" );   # MakeQs425, Qs, pcs, isoQ, Q, matOf (shared with setup425.g)
gQ := List( pcs{[ 1 .. 6 ]}, x -> ImagesRepresentative( isoQ, x ) );   # a, b, c, y, z1, z2 in Q
KM := [];
for i in [ 1 .. 4 ] do for j in [ 5, 6 ] do
    imgs := ShallowCopy( gQ{[ 1 .. 4 ]} ); imgs[i] := imgs[i] * gQ[j];
    alpha := GroupHomomorphismByImages( Q, Q, gQ{[ 1 .. 4 ]}, imgs );
    if alpha = fail or not IsBijective( alpha ) then Error( "not an automorphism" ); fi;
    Add( KM, matOf( alpha ) );
od; od;
one := IdentityMat( 13, F3 );
Print( "#P K generators of block form I + (rows 6..9, columns 1..5): ",
       ForAll( KM, A -> IsZero( ( A - one ){ Difference( [ 1 .. 13 ], [ 6 .. 9 ] ) } ) and IsZero( ( A - one ){[ 6 .. 9 ]}{[ 6 .. 13 ]} ) ), "\n" );
Print( "#P |K| (image in GL(M)) = ", Size( Group( KM ) ), "\n" );
PrintTo( "kmats425.g", "KMATS425 := ", List( KM, A -> List( A, r -> List( r, IntFFE ) ) ), ";\n" );
QUIT;
