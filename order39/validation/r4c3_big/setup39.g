# The action of Aut(Q) on the multiplicator M of the 3-covering group Qs (par39.g basis m1..m12), Q = SmallGroup(729, PID):
# matrices with rows = images of m1..m12, the central automorphisms x_i -> x_i w_j (KMATS), checks; writes mats<PID>.g.
#   run: gap -c 'PID := 469;' setup39.g
LoadPackage( "autpgrp", false ); LoadPackage( "anupq", false );
Read( "par39.g" );
F3 := GF(3);
Qs := MakeQs39( PID );
pcs := Pcgs( Qs );
Mgrp := SubgroupNC( Qs, pcs{[ 7 .. 18 ]} );
nat := NaturalHomomorphismByNormalSubgroup( Qs, Mgrp );
Q0 := Image( nat );
ref := IsomorphismRefinedPcGroup( Q0 );
Q := Image( ref );
isoQ := CompositionMapping( ref, nat );
Print( "#P Q: IdGroup ", IdGroup( Q ), "\n" );
AQ := AutomorphismGroupPGroup( Q );
Print( "#P |Aut(Q)| = ", AQ.size, " = ", Collected( Factors( AQ.size ) ), "\n" );
gensA := Concatenation( AQ.glAutos, AQ.agAutos );
ex := m -> ExponentsOfPcElement( pcs, m ){[ 7 .. 18 ]} * One( F3 );
matOf := function( alpha )
    local im, rel;
    im := List( pcs{[ 1 .. 4 ]}, x -> PreImagesRepresentative( isoQ, ImagesRepresentative( alpha, ImagesRepresentative( isoQ, x ) ) ) );
    rel := Relators39( PID, im );
    if ForAny( rel, x -> ExponentsOfPcElement( pcs, x ){[ 1 .. 6 ]} <> [ 0, 0, 0, 0, 0, 0 ] ) then Error( "relator not in M" ); fi;
    return ImmutableMatrix( F3, List( rel, ex ) );
end;
MATS := List( gensA, matOf );
GM := Group( MATS );
Print( "#P |G_M| = ", Size( GM ), " = |Aut(Q)| / ", AQ.size / Size( GM ), "\n" );
Print( "#P nucleus <m1..m4> invariant: ", ForAll( MATS, A -> IsZero( A{[ 1 .. 4 ]}{[ 5 .. 12 ]} ) ), "\n" );
Print( "#P N + cubes <m1..m4, m9..m12> invariant: ", ForAll( MATS, A -> IsZero( A{[ 9 .. 12 ]}{[ 5 .. 8 ]} ) ), "\n" );
Print( "#P N + corrections <m1..m8> invariant: ", ForAll( MATS, A -> IsZero( A{[ 5 .. 8 ]}{[ 9 .. 12 ]} ) ), "\n" );
# central automorphisms x_i -> x_i w_j
gQ := List( pcs{[ 1 .. 6 ]}, x -> ImagesRepresentative( isoQ, x ) );
KM := [];
for i in [ 1 .. 4 ] do for j in [ 5, 6 ] do
    imgs := ShallowCopy( gQ{[ 1 .. 4 ]} ); imgs[i] := imgs[i] * gQ[j];
    alpha := GroupHomomorphismByImages( Q, Q, gQ{[ 1 .. 4 ]}, imgs );
    if alpha = fail or not IsBijective( alpha ) then Error( "not an automorphism" ); fi;
    Add( KM, matOf( alpha ) );
od; od;
one := IdentityMat( 12, F3 );
Print( "#P K: block form I + (rows 5..8, columns 1..4): ",
       ForAll( KM, A -> IsZero( ( A - one ){ Difference( [ 1 .. 12 ], [ 5 .. 8 ] ) } ) and IsZero( ( A - one ){[ 5 .. 8 ]}{[ 5 .. 12 ]} ) ),
       ", |K| (image in GL(M)) = ", Size( Group( KM ) ), ", K <= G_M: ", ForAll( KM, A -> A in GM ), "\n" );
PrintTo( Concatenation( "mats", String( PID ), ".g" ),
    "MATS39 := ", List( MATS, A -> List( A, r -> List( r, IntFFE ) ) ), ";\nAUTSIZE39 := ", AQ.size, ";\nGMSIZE39 := ", Size( GM ), ";\n",
    "KMATS39 := ", List( KM, A -> List( A, r -> List( r, IntFFE ) ) ), ";\n" );
QUIT;
