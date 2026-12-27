# Details of the Case B configurations (Y, X) per level-0 node (8 December 2026); also Y inside V0 (B0) and Case A.
SetPrintFormattingStatus( "*stdout*", false );
Read( "par39.g" ); Read( Concatenation( "mats", String( PID ), ".g" ) );
F3 := GF(3); D := PAR39.( PID );
MATS := List( MATS39, m -> ImmutableMatrix( F3, m * One( F3 ) ) );
GM := Group( MATS );
NormP := function( P ) local T, R, piv; T := TransposedMat( P{[1..4]} ); R := TriangulizedMat( T ); piv := List( R, PositionNonZero );
    return P * TransposedMat( T{ [ 1 .. 3 ] }{ piv }^-1 ); end;
Act0 := function( P, A ) local Q; Q := NormP( A^-1 * P ); return ImmutableMatrix( F3, Concatenation( Q{[1..4]}, NullMat( 8, 3, F3 ) ) ); end;
orbs := OrbitsDomain( GM, List( Subspaces( F3^4, 3 ), U -> ImmutableMatrix( F3, Concatenation( TransposedMat( List( CanonicalBasis( U ), List ) ), NullMat( 8, 3, F3 ) ) ) ), Act0 );
fW := function( u, v ) local r, j, i, c; r := [ 0, 0 ] * One( F3 );
    for j in [ 1 .. 4 ] do for i in [ 1 .. 4 ] do if j > i then c := D.FC( j, i ) * One( F3 ); r := r + ( u[j] * v[i] - u[i] * v[j] ) * c; fi; od; od; return r; end;
Vsp := F3^4; Wsp := F3^2;
SpanW := l -> Subspace( Wsp, Filtered( l, x -> not IsZero( x ) ) );
I := v -> List( v, IntFFE );
IB := U -> List( Basis( U ), I );
for o in orbs do
    P := o[1];
    B := List( [ 1, 2 ], k -> List( [ 1 .. 4 ], i -> D.BETA[k][i] * One( F3 ) * P{[ 1 .. 4 ]} ) );
    beta := function( w, v ) return Sum( [ 1, 2 ], k -> Sum( [ 1 .. 4 ], i -> w[k] * v[i] * B[k][i] ) ); end;
    WX := function( XX ) local M, bw, bx; bw := Basis( Wsp ); bx := Basis( XX );
        if Dimension( XX ) = 0 then return Wsp; fi;
        M := List( bw, w -> Concatenation( List( bx, x -> beta( w, x ) ) ) );
        return Subspace( Wsp, List( NullspaceMat( M ), c -> c * bw ) ); end;
    CV := function( XX ) local M, bv; bv := Basis( Vsp );
        M := List( bv, v -> Concatenation( List( Basis( XX ), x -> fW( x, v ) ) ) );
        return Subspace( Vsp, List( NullspaceMat( M ), c -> c * bv ) ); end;
    V0 := Subspace( Vsp, Filtered( Elements( Vsp ), v -> Dimension( WX( Subspace( Vsp, [ v ] ) ) ) = 2 ) );
    Print( "== ", PID, " node of length ", Length( o ), ", beta(w1, x_i) = ", List( B[1], I ), ", beta(w2, x_i) = ", List( B[2], I ), ", V0 = ", IB( V0 ), "\n" );
    for dy in [ 1, 2 ] do for YY in Subspaces( Vsp, dy ) do
        if dy = 2 and Dimension( SpanW( List( Combinations( Basis( YY ), 2 ), c -> fW( c[1], c[2] ) ) ) ) > 0 then continue; fi;
        wy := WX( YY );
        C := CV( YY );
        for XX in Filtered( Concatenation( List( [ dy .. Dimension( C ) ], k -> AsList( Subspaces( C, k ) ) ) ), XX -> IsSubset( XX, YY ) ) do
            if Dimension( XX ) = 1 and Dimension( wy ) < 2 then continue; fi;   # B(i)
            if not IsSubset( wy, SpanW( List( Combinations( Basis( XX ), 2 ), c -> fW( c[1], c[2] ) ) ) ) then continue; fi;
            if Dimension( wy ) = 0 then Ann := IdentityMat( 2, F3 ); elif Dimension( wy ) = 2 then Ann := NullMat( 2, 0, F3 ); else Ann := TransposedMat( NullspaceMat( TransposedMat( List( Basis( wy ), List ) ) ) ); fi;
            if Dimension( wy ) = 2 then NV := CV( XX ); NV := Vsp; else
            NV := Subspace( Vsp, List( NullspaceMat( List( Basis( Vsp ), v -> Concatenation( List( Basis( XX ), x -> fW( x, v ) * Ann ) ) ) ), c -> c * Basis( Vsp ) ) ); fi;
            b := 2 - Dimension( wy );
            Print( "  Y = ", IB( YY ), " X = ", IB( XX ), " W_Y = ", IB( wy ), " W_X = ", IB( WX( XX ) ), " NV = ", IB( NV ),
                   " b = ", b, " dim(X meet V0) = ", Dimension( Intersection( XX, V0 ) ),
                   " beta(W,X) dim ", Dimension( Subspace( F3^3, Concatenation( List( Basis( XX ), x -> [ beta( [1,0]*One(F3), x ), beta( [0,1]*One(F3), x ) ] ) ) ) ),
                   " ranks beta(w, X) for w in W: ", List( Filtered( Elements( Wsp ), w -> not IsZero( w ) and PositionNonZero( w ) <= 2 and w[ PositionNonZero( w ) ] = One( F3 ) ),
                        w -> [ I( w ), Dimension( Subspace( F3^3, List( Basis( XX ), x -> beta( w, x ) ) ) ) ] ),
                   " f(X,X) = ", IB( SpanW( List( Combinations( Basis( XX ), 2 ), c -> fW( c[1], c[2] ) ) ) ), "\n" );
        od;
    od; od;
od;
QUIT;
