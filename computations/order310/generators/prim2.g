# prim2.g   the irreducible groups L of REDUCTION.md, 9.1, for d <= 7 from the library of primitive groups, up to conjugacy in GL_d(3) as far as orbit lengths tell; Jordan types of T
LoadPackage( "primgrp", false );;
JT := function( m ) local d, l, i, n, r; n := m - m^0; r := n^0; l := [ Length( m ) ]; repeat r := r * n; Add( l, RankMat( r ) ); until l[Length(l)] = 0;
    # number of blocks of size >= i: l[i] - l[i+1]
    return List( [ 1 .. Length( l ) - 1 ], i -> l[i] - l[i+1] ); end;;
PR_List := function( d, orders )
    local n, res, i, G, s, H, L, T, Sc, pc, mats, key, k;
    n := 3^d; res := [];
    for i in [ 1 .. NrPrimitiveGroups( n ) ] do
        G := PrimitiveGroup( n, i ); if IsNaturalAlternatingGroup( G ) or IsNaturalSymmetricGroup( G ) then continue; fi;
        s := Size( G ) / n; if not ForAny( orders, o -> s mod o = 0 ) or s > 10^7 then continue; fi;
        Sc := Socle( G ); if not IsElementaryAbelian( Sc ) then continue; fi;
        H := Stabilizer( G, 1 ); L := NormalClosure( H, SylowSubgroup( H, 3 ) ); if not Size( L ) in orders then continue; fi;
        L := Group( SmallGeneratingSet( L ) ); T := SylowSubgroup( L, 3 ); pc := Pcgs( Sc );
        mats := g -> ImmutableMatrix( GF(3), List( pc, v -> ExponentsOfPcElement( pc, v^g ) * Z(3)^0 ) );
        key := [ d, Size( L ), Collected( List( Orbits( L, MovedPoints( L ) ), Length ) ), Collected( List( Filtered( AsList( T ), x -> x <> () ), x -> [ Order( x ), JT( mats( x ) ) ] ) ), IdGroup( T ), Size( H ) / Size( L ) ];
        Add( res, [ key, L, mats, i ] );
    od;
    return res;
end;;
