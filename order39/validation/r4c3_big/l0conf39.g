# For each level-0 node of SmallGroup(729, PID): the possible configurations of a Z-mover E (8 December 2026).
# Case A (Phi <= E): X = E/Phi with W_X <> 0 (Z(E) > Z under G1').  Case B (E not >= Phi): Y = Z(E)Phi/Phi isotropic,
# Y <= X <= C_V(Y), f(X, X) <= W_Y <> W; N_V = {v : f(X, v) <= W_Y}; printed with dims.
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
for o in orbs do
    P := o[1];
    B := List( [ 1, 2 ], k -> List( [ 1 .. 4 ], i -> D.BETA[k][i] * One( F3 ) * P{[ 1 .. 4 ]} ) );
    beta := function( w, v ) return Sum( [ 1, 2 ], k -> Sum( [ 1 .. 4 ], i -> w[k] * v[i] * B[k][i] ) ); end;
    WX := XX -> Subspace( Wsp, NullspaceMat( TransposedMat( Concatenation( List( Basis( XX ), x -> List( Basis( Wsp ), w -> beta( w, x ) ) ) ) ) ) );
    # careful: WX = {w : beta(w, x) = 0 for x in X}
    WX := function( XX ) local M, bw, bx; bw := Basis( Wsp ); bx := Basis( XX );
        M := List( bw, w -> Concatenation( List( bx, x -> beta( w, x ) ) ) );   # rows: w-basis, columns: conditions
        return Subspace( Wsp, List( NullspaceMat( M ), c -> c * bw ) ); end;
    CV := XX -> Subspace( Vsp, NullspaceMat( TransposedMat( List( Basis( Vsp ), v -> Concatenation( List( Basis( XX ), x -> fW( x, v ) ) ) ) ) ) * Basis( Vsp ) );
    CV := function( XX ) local M, bv; bv := Basis( Vsp );
        M := List( bv, v -> Concatenation( List( Basis( XX ), x -> fW( x, v ) ) ) );
        return Subspace( Vsp, List( NullspaceMat( M ), c -> c * bv ) ); end;
    V0 := Filtered( Elements( Vsp ), v -> not IsZero( v ) and Dimension( WX( Subspace( Vsp, [ v ] ) ) ) = 2 );
    Print( "== ", PID, " node of length ", Length( o ), ", P_N = ", List( P{[1..4]}, r -> List( r, IntFFE ) ), ", G1' fails on ", Length( V0 ) / 2, " points\n" );
    # Case A
    for d in [ 2, 3 ] do for XX in Subspaces( Vsp, d ) do
        if Dimension( WX( XX ) ) > 0 then Print( "  A", d, ": X = ", List( Basis( XX ), b -> List( b, IntFFE ) ), " dim W_X = ", Dimension( WX( XX ) ),
            ", f(X,X) dim ", Dimension( SpanW( List( Combinations( Basis( XX ), 2 ), c -> fW( c[1], c[2] ) ) ) ), "\n" ); fi;
    od; od;
    # Case B
    cnt := rec();
    for dy in [ 1, 2 ] do for YY in Subspaces( Vsp, dy ) do
        if dy = 2 and Dimension( SpanW( List( Combinations( Basis( YY ), 2 ), c -> fW( c[1], c[2] ) ) ) ) > 0 then continue; fi;
        wy := WX( YY ); if Dimension( wy ) = 2 then continue; fi;
        C := CV( YY );
        for XX in Filtered( Concatenation( List( [ dy .. Dimension( C ) ], k -> AsList( Subspaces( C, k ) ) ) ), XX -> IsSubset( XX, YY ) ) do
            if Dimension( XX ) = 1 then continue; fi;
            if not IsSubset( wy, SpanW( List( Combinations( Basis( XX ), 2 ), c -> fW( c[1], c[2] ) ) ) ) then continue; fi;
            if Dimension( wy ) = 0 then Ann := IdentityMat( 2, F3 ); else Ann := TransposedMat( NullspaceMat( TransposedMat( List( Basis( wy ), List ) ) ) ); fi;
            NV := Subspace( Vsp, List( NullspaceMat( List( Basis( Vsp ), v -> Concatenation( List( Basis( XX ), x -> fW( x, v ) * Ann ) ) ) ), c -> c * Basis( Vsp ) ) );
            key := Concatenation( "dimY", String( dy ), "_dimX", String( Dimension( XX ) ), "_b", String( 2 - Dimension( wy ) ),
                   "_NVoverX", String( Dimension( NV ) - Dimension( XX ) ), "_dimCVY", String( Dimension( C ) ),
                   "_minrkbetaY", String( Minimum( List( Filtered( Elements( Wsp ), w -> not IsZero( w ) ), w -> Dimension( Subspace( F3^3, List( Basis( XX ), x -> beta( w, x ) ) ) ) ) ) ) );
            if not IsBound( cnt.( key ) ) then cnt.( key ) := 0; fi;
            cnt.( key ) := cnt.( key ) + 1;
        od;
    od; od;
    Print( "  B: ", cnt, "\n" );
od;
QUIT;
