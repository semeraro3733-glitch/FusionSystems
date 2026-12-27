# The 3-covering group Qs of a parent Q = SmallGroup(PORD, PID) of order 3^7 and p-class 2, its multiplicator M with the
# basis B (nucleus N first, then a complement), as in cand9.g (the same code, so the same basis), 8 December 2026.
# Defines F3, one, Q, n, d, Qs, pc, mg, m, Mg, Nb, nN, B, Binv, vecM, eltM and MakeS9( P ): S = Qs/U for U = the left
# kernel of P (m x 2 over GF(3), in the basis B).
LoadPackage( "anupq", false );
F3 := GF( 3 ); one := One( F3 );
Q := SmallGroup( PORD, PID );
n := Length( Factors( PORD ) ); d := RankPGroup( Q );
Qs := PqPCover( Q ); pc := Pcgs( Qs );
mg := pc{[ n + 1 .. Length( pc ) ]}; m := Length( mg );
Mg := SubgroupNC( Qs, mg );
N0 := PCentralSeries( Qs, 3 )[ PClassPGroup( Q ) + 1 ];
vec0 := g -> ExponentsOfPcElement( pc, g ){[ n + 1 .. Length( pc ) ]} * one;
Nb := Filtered( TriangulizedMat( List( GeneratorsOfGroup( N0 ), vec0 ) ), v -> not IsZero( v ) ); nN := Length( Nb );
Bc := BaseSteinitzVectors( IdentityMat( m, F3 ), Nb ).factorspace;
B := ImmutableMatrix( F3, Concatenation( Nb, Bc ) ); Binv := B^-1;
vecM := function( g )
    local e;
    e := ExponentsOfPcElement( pc, g );
    if ForAny( [ 1 .. n ], i -> e[i] <> 0 ) then Error( "vecM: element not in M" ); fi;
    return e{[ n + 1 .. Length( pc ) ]} * one * Binv;
end;
eltM := v -> Product( [ 1 .. m ], i -> mg[i]^IntFFE( ( v * B )[i] ) );
MakeS9 := function( P )
    local Ub, Ug;
    Ub := NullspaceMat( P );
    if Length( Ub ) <> m - 2 then Error( "MakeS9: rank of P" ); fi;
    Ug := SubgroupNC( Qs, List( Ub, eltM ) );
    return Image( NaturalHomomorphismByNormalSubgroupNC( Qs, Ug ) );
end;
# check that B is the basis of the node file of ladder9.g (line "B <m^2 digits>")
Check9B := function( nodefile )
    local l, d;
    for l in SplitString( StringFile( nodefile ), "\n" ) do
        if Length( l ) > 2 and l{[ 1, 2 ]} = "B " then
            d := List( l{[ 3 .. Length( l ) ]}, c -> IntChar( c ) - 48 );
            if Length( d ) <> m^2 or List( [ 1 .. m ], i -> d{[ ( i - 1 ) * m + 1 .. i * m ]} ) * one <> B then Error( "Check9B: the basis differs" ); fi;
            return true;
        fi;
    od;
    Error( "Check9B: no B line" );
end;
