# Level 0 of the ladder for SmallGroup(729, PID): orbits of G_M on the 40 nucleus parts (P_N up to GL_3(3)) and the
# structure of beta : W x V -> Z for each orbit (8 December 2026).
Read( "par39.g" ); Read( Concatenation( "mats", String( PID ), ".g" ) );
F3 := GF(3); D := PAR39.( PID );
MATS := List( MATS39, m -> ImmutableMatrix( F3, m * One( F3 ) ) );
GM := Group( MATS );
NUC := [ 1 .. 4 ];
NormP := function( P )
    local T, R, piv;
    T := TransposedMat( P{ NUC } ); R := TriangulizedMat( T ); piv := List( R, PositionNonZero );
    if piv[3] > 4 then Error( "rank of nucleus part < 3" ); fi;
    return P * TransposedMat( T{ [ 1 .. 3 ] }{ piv }^-1 );
end;
Act0 := function( P, A ) local Q; Q := NormP( A^-1 * P ); return ImmutableMatrix( F3, Concatenation( Q{[1..4]}, NullMat( 8, 3, F3 ) ) ); end;
allPN := [];
for U in Subspaces( F3^4, 3 ) do
    PN := TransposedMat( List( CanonicalBasis( U ), List ) );
    Add( allPN, ImmutableMatrix( F3, Concatenation( PN, NullMat( 8, 3, F3 ) ) ) );
od;
orbs := OrbitsDomain( GM, allPN, Act0 );
Print( "#P ", PID, ": level 0: ", Length( allPN ), " points, ", Length( orbs ), " orbits, lengths ", List( orbs, Length ), "\n" );
Vv := Elements( F3^4 ); Wv := Elements( F3^2 );
for o in orbs do
    P := o[1];
    # beta(w_k, x_i) in Z
    B := List( [ 1, 2 ], k -> List( [ 1 .. 4 ], i -> D.BETA[k][i] * One( F3 ) * P{[ 1 .. 4 ]} ) );
    beta := function( w, v ) return Sum( [ 1, 2 ], k -> Sum( [ 1 .. 4 ], i -> w[k] * v[i] * B[k][i] ) ); end;
    # N_v = beta(., v) : W -> Z as a 2 x 3 matrix
    Nv := v -> List( [ 1, 2 ], k -> Sum( [ 1 .. 4 ], i -> v[i] * B[k][i] ) );
    g1fail := Filtered( Vv, v -> not IsZero( v ) and IsZero( Nv( v ) ) );
    rkw := List( Filtered( Wv, w -> not IsZero( w ) and PositionNonZero( w ) = PositionProperty( w, x -> x = One( F3 ) ) ),
                 w -> [ List( w, IntFFE ), RankMat( List( IdentityMat( 4, F3 ), v -> beta( w, v ) ) ) ] );
    # W_X for subspaces X: dims
    wx := [];
    for d in [ 1 .. 3 ] do
        cnt := [ 0, 0, 0 ];
        for XX in Subspaces( F3^4, d ) do
            bx := Basis( XX );
            # w with beta(w, x) = 0 for x in basis: linear system in w (2 unknowns, 3 * d equations)
            mat := Concatenation( List( bx, x -> TransposedMat( Nv( x ) ) ) );  # rows: equations; columns: w1, w2
            cnt[ 3 - RankMat( mat ) ] := cnt[ 3 - RankMat( mat ) ] + 1;   # dim W_X = 2 - rank, index dim + 1
        od;
        Add( wx, cnt );
    od;
    St := Stabilizer( GM, P, Act0 );
    Print( "  orbit of length ", Length( o ), ", |stabiliser| ", Size( St ), ": P_N = ", List( P{[ 1 .. 4 ]}, r -> List( r, IntFFE ) ),
           "\n    G1' fails for ", Length( g1fail ) / 2, " points of V; rank of beta(w, .) for w = [1,*],[0,1]: ", rkw,
           "\n    number of X of dim 1, 2, 3 with dim W_X = 0, 1, 2: ", wx, "\n" );
od;
QUIT;
