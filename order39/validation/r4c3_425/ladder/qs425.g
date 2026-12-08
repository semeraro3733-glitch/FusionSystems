# The 3-covering group Qs of Q = SmallGroup(729, 425) in the basis of param425.g, Q = Qs/M, and matOf(alpha):
# the matrix of an automorphism alpha of Q on the multiplicator M (rows = images of m1..m13). Extracted from setup425.g.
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
