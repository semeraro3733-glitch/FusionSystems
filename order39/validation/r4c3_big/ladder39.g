# Orbit ladder for the descendants of order 3^9 with |P_2(S)| = 27 of Q = SmallGroup(729, PID) (par39.g, mats<PID>.g):
# points are P (12 x 3 over GF(3), row i = image of m_i in Z) with rank(P_N) = 3 (N = nucleus rows 1..4), up to G_M
# (Aut(Q) on M) and GL_3(3) on Z.  Normal form: (P_N)^T in reduced row echelon form.  The flag N < N + cubes < M
# (rows 1..4, 9..12, 5..8) is G_M-invariant (setup39.g), so the action P -> NormP(A^-1 P) is triangular.
# Level 0 (rows 1..4) and level 1 (rows 9..12, the cubes, 3^12 completions, done with permutations of the
# completions) are done here; for each level-1 orbit (node) the stabiliser's affine action on the 12 coordinates of
# rows 5..8 (the corrections) is written to NODEFILE, with the kernel K (central automorphisms), which acts there by
# translations.  Format as nodes425.txt: "N <36 digits of P, rows 5..8 zero> <number of generators> <order of the
# stabiliser>" followed by "G <144 digits L (row major)> <12 digits t>" per generator: c -> L c + t.
#   run: gap -c 'PID := 469;' ladder39.g
if not IsBound( NODEFILE ) then NODEFILE := Concatenation( "nodes", String( PID ), ".txt" ); fi;
Read( "par39.g" ); Read( Concatenation( "mats", String( PID ), ".g" ) );
F3 := GF(3);
MATS := List( MATS39, m -> ImmutableMatrix( F3, m * One( F3 ) ) );
KMATS := List( KMATS39, m -> ImmutableMatrix( F3, m * One( F3 ) ) );
GM := Group( MATS );
t0 := Runtime();
NUC := [ 1 .. 4 ]; CUB := [ 9 .. 12 ]; COR := [ 5 .. 8 ];
NormP := function( P )
    local T, R, piv;
    T := TransposedMat( P{ NUC } ); R := TriangulizedMat( T ); piv := List( R, PositionNonZero );
    if piv[3] > 4 then Error( "rank of nucleus part < 3" ); fi;
    return P * TransposedMat( T{ [ 1 .. 3 ] }{ piv }^-1 );
end;
Cut := function( P, rows ) local Q, i; Q := MutableCopyMat( P ); for i in rows do Q[i] := Zero( Q[i] ); od; return ImmutableMatrix( F3, Q ); end;
Act0 := function( P, A ) return Cut( NormP( A^-1 * P ), Concatenation( CUB, COR ) ); end;
LDigits := l -> Concatenation( List( l, x -> String( IntFFE( x ) ) ) );
# the affine map c -> L c + t induced by B (P -> NormP(B P)) on the coordinates of the rows IDX of P, where P has
# zero rows ZERO (including IDX) and B fixes P modulo the rows IDX and ZERO
AffineOn := function( P, B, IDX, ZERO )
    local Q, t, L, j, E;
    Q := NormP( B * P );
    if Cut( Q, ZERO ) <> P then Error( "not in the stabiliser" ); fi;
    t := Concatenation( List( Q{ IDX }, List ) );
    L := [];
    for j in [ 1 .. 3 * Length( IDX ) ] do
        E := MutableCopyMat( P ); E[ IDX[ QuoInt( j - 1, 3 ) + 1 ] ][ ( j - 1 ) mod 3 + 1 ] := One( F3 );
        Add( L, Concatenation( List( Cut( NormP( B * E ), Difference( ZERO, IDX ) ){ IDX }, List ) ) - t );
    od;
    return [ ImmutableMatrix( F3, TransposedMat( L ) ), t ];
end;
# all vectors of GF(3)^12 in the order of NumberFFVector
ALLV := List( [ 0 .. 3^12 - 1 ], function( n ) local v, i; v := []; for i in [ 1 .. 12 ] do v[13 - i] := n mod 3; n := QuoInt( n, 3 ); od; return v * One( F3 ); end );
ALLV := ImmutableMatrix( F3, ALLV );
if ForAny( [ 1, 2, 1000, 3^12 ], i -> NumberFFVector( ALLV[i], 3 ) <> i - 1 ) then Error( "ALLV order" ); fi;
PermOfAffine := function( af )   # permutation of [1 .. 3^12] (point n + 1 = vector number n)
    local img;
    img := ALLV * TransposedMat( af[1] );
    img := List( img, v -> NumberFFVector( v + af[2], 3 ) + 1 );
    return PermList( img );
end;
CubesOf := function( P, n ) local Q, i; Q := MutableCopyMat( P ); for i in [ 1 .. 4 ] do Q[ CUB[i] ] := ALLV[n]{[ 3 * i - 2 .. 3 * i ]}; od; return ImmutableMatrix( F3, Q ); end;
out := OutputTextFile( NODEFILE, false ); SetPrintFormattingStatus( out, false );
orbs0 := OrbitsDomain( GM, List( Subspaces( F3^4, 3 ), U -> ImmutableMatrix( F3, Concatenation( TransposedMat( List( CanonicalBasis( U ), List ) ), NullMat( 8, 3, F3 ) ) ) ), Act0 );
Print( "#P ", PID, ": level 0: ", Length( orbs0 ), " orbits, lengths ", List( orbs0, Length ), " (", Runtime() - t0, " ms)\n" );
NN := [ 0, 0 ]; TOT := 0;
for o in orbs0 do
    P0 := o[1];
    St0 := Stabilizer( GM, P0, Act0 );
    if Size( GM ) <> Size( St0 ) * Length( o ) then Error( "orbit-stabiliser mismatch at level 0" ); fi;
    iso := IsomorphismPcGroup( St0 ); H0 := Image( iso ); pc0 := Pcgs( H0 );
    Binv := List( pc0, h -> PreImagesRepresentative( iso, h )^-1 );
    perms := List( Binv, B -> PermOfAffine( AffineOn( P0, B, CUB, Concatenation( CUB, COR ) ) ) );
    if fail in perms then Error( "level 1 action is not bijective" ); fi;
    # check: the map pc0 -> perms is a homomorphism (relations of the pcgs)
    hom1 := GroupHomomorphismByImages( H0, Group( perms ), pc0, perms );
    if hom1 = fail then Error( "level 1 action is not a homomorphism" ); fi;
    orbs1 := OrbitsDomain( H0, [ 1 .. 3^12 ], pc0, perms, OnPoints );
    NN[1] := NN[1] + 1; NN[2] := NN[2] + Length( orbs1 );
    Print( "#I level-0 orbit of length ", Length( o ), ", |St0| = ", Size( St0 ), ": ", Length( orbs1 ), " level-1 orbits (", Runtime() - t0, " ms)\n" );
    for o1 in orbs1 do
        St1 := Stabilizer( H0, o1[1], pc0, perms, OnPoints );
        if Size( H0 ) <> Size( St1 ) * Length( o1 ) then Error( "orbit-stabiliser mismatch at level 1" ); fi;
        P1 := CubesOf( P0, o1[1] );
        gens := Pcgs( St1 );
        mats := Concatenation( List( gens, h -> PreImagesRepresentative( iso, h )^-1 ), List( KMATS, B -> B^-1 ) );
        AppendTo( out, "N ", LDigits( Concatenation( List( P1, List ) ) ), " ", Length( mats ), " ", Size( St1 ), "\n" );
        for B in mats do
            af := AffineOn( P1, B, COR, COR );
            AppendTo( out, "G ", LDigits( Concatenation( af[1] ) ), " ", LDigits( af[2] ), "\n" );
        od;
    od;
od;
CloseStream( out );
Print( "#P nodes per level: ", NN, " (", Runtime() - t0, " ms)\n" );
QUIT;
