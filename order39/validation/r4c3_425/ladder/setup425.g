# The 3-covering group of Q = SmallGroup(729, 425) in the basis of param425.g, the action of Aut(Q) on its
# multiplicator M (13 x 13 matrices over GF(3), rows = images of the basis vectors m1..m13), and checks.
# m1..m13 = tau_b, tau_c, s_bb, s_bc, s_cc, w, gam_a, gam_b, gam_c, kap_a, kap_b, kap_c, kap_y (P425Names).
LoadPackage( "autpgrp", false ); LoadPackage( "anupq", false );
F3 := GF(3);
MakeQs425 := function()
    local F, g, coll, S;
    F := FreeGroup( 19 ); g := GeneratorsOfGroup( F );
    coll := SingleCollector( F, List( [ 1 .. 19 ], i -> 3 ) );
    SetPower( coll, 1, g[16] ); SetPower( coll, 2, g[17] ); SetPower( coll, 3, g[18] ); SetPower( coll, 4, g[19] );
    SetConjugate( coll, 2, 1, g[2] * g[5] );  SetConjugate( coll, 3, 1, g[3] * g[6] );
    SetConjugate( coll, 4, 1, g[4] * g[13] ); SetConjugate( coll, 5, 1, g[5] * g[7] );
    SetConjugate( coll, 6, 1, g[6] * g[8] );  SetConjugate( coll, 3, 2, g[3] * g[12] );
    SetConjugate( coll, 4, 2, g[4] * g[14] ); SetConjugate( coll, 5, 2, g[5] * g[9] );
    SetConjugate( coll, 6, 2, g[6] * g[10] ); SetConjugate( coll, 4, 3, g[4] * g[15] );
    SetConjugate( coll, 5, 3, g[5] * g[10] ); SetConjugate( coll, 6, 3, g[6] * g[11] );
    UpdatePolycyclicCollector( coll );
    if not IsConfluent( coll ) then Error( "Qs not consistent" ); fi;
    return GroupByRwsNC( coll );
end;
Qs := MakeQs425();
pcs := Pcgs( Qs );
Print( "#P |Qs| = 3^", LogInt( Size( Qs ), 3 ), "\n" );
Mgrp := SubgroupNC( Qs, pcs{[ 7 .. 19 ]} );
nat := NaturalHomomorphismByNormalSubgroup( Qs, Mgrp );
Q0 := Image( nat );
Q := Image( IsomorphismRefinedPcGroup( Q0 ) );
isoQ := CompositionMapping( IsomorphismRefinedPcGroup( Q0 ), nat );   # Qs -> Q
Print( "#P Q: order ", Size( Q ), ", IdGroup ", IdGroup( Q ), "\n" );
Print( "#P p-cover of SmallGroup(729,425): 3^", LogInt( Size( PqPCover( SmallGroup( 729, 425 ) ) ), 3 ), "\n" );
AQ := AutomorphismGroupPGroup( Q );
Print( "#P |Aut(Q)| = ", AQ.size, " = ", Collected( Factors( AQ.size ) ), "\n" );
gensA := Concatenation( AQ.glAutos, AQ.agAutos );
abcy := pcs{[ 1 .. 4 ]};
ex := m -> ExponentsOfPcElement( pcs, m ){[ 7 .. 19 ]} * One( F3 );
matOf := function( alpha )
    local im, a, b, c, y, rows, w;
    im := List( abcy, x -> PreImagesRepresentative( isoQ, ImagesRepresentative( alpha, ImagesRepresentative( isoQ, x ) ) ) );
    a := im[1]; b := im[2]; c := im[3]; y := im[4];
    w := [ Comm( Comm( b, a ), a ), Comm( Comm( c, a ), a ), Comm( Comm( b, a ), b ), Comm( Comm( c, a ), b ),
           Comm( Comm( c, a ), c ), Comm( c, b ), Comm( y, a ), Comm( y, b ), Comm( y, c ), a^3, b^3, c^3, y^3 ];
    if ForAny( w, x -> ExponentsOfPcElement( pcs, x ){[ 1 .. 6 ]} <> [ 0, 0, 0, 0, 0, 0 ] ) then Error( "relator not in M" ); fi;
    return ImmutableMatrix( F3, List( w, ex ) );
end;
MATS := List( gensA, matOf );
GM := Group( MATS );
Print( "#P |G_M| = ", Size( GM ), " (expected ", AQ.size / 27, ")\n" );
# check: the relation [z1, c] = [z2, b] in the images (m4 twice)
alpha := gensA[1];
# block structure: Nuc = <m1..m5> invariant
Print( "#P Nuc invariant: ", ForAll( MATS, A -> IsZero( A{[ 1 .. 5 ]}{[ 6 .. 13 ]} ) ), "\n" );
ORD := [ 13, 11, 12, 10, 8, 9, 6, 7 ];
Print( "#P levels lower triangular: ", ForAll( MATS, A -> ForAll( [ 1 .. 8 ], i -> ForAll( [ i + 1 .. 8 ], j ->
    IsZero( A[ ORD[i] ][ ORD[j] ] ) or ( ORD[i] in [ 11, 12 ] and ORD[j] in [ 11, 12 ] ) or ( ORD[i] in [ 8, 9 ] and ORD[j] in [ 8, 9 ] ) ) ) ), "\n" );
PrintTo( "mats425.g", "MATS425 := ", List( MATS, A -> List( A, r -> List( r, IntFFE ) ) ), ";\nAUTSIZE425 := ", AQ.size, ";\n" );
QUIT;
