# Orbit ladder for the immediate descendants of order 3^9 of Q = SmallGroup(729, 425) with P_2(S) = Z of order 27:
# points are P (13 x 3 over GF(3), row i = image of m_i in Z, param425.g) with rank(P_N) = 3 (N = nucleus rows 1..5),
# up to G_M (Aut(Q) on M, mats425.g) and GL_3(3) on Z.  Normal form: (P_N)^T in reduced row echelon form.
# The flag of M by levels 0: rows 1..5, 1: row 13, 2: rows 11, 12, 3: row 10, 4: rows 6..9 is G_M-invariant
# (setup425.g), so the action P -> NormP(A^-1 P) is triangular.  Levels 0..3 are done here (GAP, G_M as a pc group);
# for each level-3 orbit (node) the stabiliser's affine action on the 12 coordinates of rows 6..9 is written to
# NODEFILE, together with the kernel K (central automorphisms, kmats425.g), which acts there by translations.
# Format: "N <39 digits of P, rows 6..9 zero> <number of generators> <order of the stabiliser>" followed by one line
# "G <144 digits L (row major)> <12 digits t>" per generator: c -> L c + t, c = rows 6..9 flattened row by row.
if not IsBound( NODEFILE ) then NODEFILE := "nodes425.txt"; fi;
if not IsBound( MAXLEVEL ) then MAXLEVEL := 3; fi;
Read( "mats425.g" ); Read( "kmats425.g" );
F3 := GF(3);
MATS := List( MATS425, m -> ImmutableMatrix( F3, m * One( F3 ) ) );
KMATS := List( KMATS425, m -> ImmutableMatrix( F3, m * One( F3 ) ) );
GM := Group( MATS );
E13 := ImmutableMatrix( F3, IdentityMat( 13, F3 ) );
t0 := Runtime();
dom := Set( Concatenation( List( [ 1 .. 13 ], i -> Orbit( GM, E13[i], OnRight ) ) ) );
hom := ActionHomomorphism( GM, dom, OnRight );
PG := Image( hom );
Print( "#P permutation domain ", Length( dom ), ", |G_M| = ", Size( PG ), " (", Runtime() - t0, " ms)\n" );
if Size( PG ) <> AUTSIZE425 / 27 then Error( "unexpected order of G_M" ); fi;
iso := IsomorphismPcGroup( PG );
H := Image( iso );
posE := List( [ 1 .. 13 ], i -> Position( dom, E13[i] ) );
MatOfPc := function( h ) local p; p := PreImagesRepresentative( iso, h ); return ImmutableMatrix( F3, List( posE, i -> dom[ i^p ] ) ); end;
pcgsH := Pcgs( H );
rho := GroupHomomorphismByImagesNC( H, GM, pcgsH, List( pcgsH, MatOfPc ) );
for i in [ 1 .. 20 ] do h := Random( H ); if ImagesRepresentative( rho, h ) <> MatOfPc( h ) then Error( "rho is not a homomorphism" ); fi; od;
for A in MATS do if MatOfPc( ImagesRepresentative( iso, ImagesRepresentative( hom, A ) ) ) <> A then Error( "MatOfPc wrong" ); fi; od;
Print( "#P pc group: length ", Length( pcgsH ), " (", Runtime() - t0, " ms)\n" );
InvMats := gens -> List( gens, g -> ImagesRepresentative( rho, g )^-1 );
NUC := [ 1 .. 5 ];
LEV := [ [ 1 .. 5 ], [ 13 ], [ 11, 12 ], [ 10 ], [ 6 .. 9 ] ];
NormP := function( P )
    local T, R, piv;
    T := TransposedMat( P{ NUC } );
    R := TriangulizedMat( T );
    piv := List( R, PositionNonZero );
    if piv[3] > 5 then Error( "rank of nucleus part < 3" ); fi;
    # R = C T with C = (T restricted to the pivot columns)^-1; P_N C^T has transpose R
    return P * TransposedMat( T{ [ 1 .. 3 ] }{ piv }^-1 );
end;
LCut := function( P, k )   # zero the rows of the levels > k
    local Q, i;
    Q := MutableCopyMat( P );
    for i in Concatenation( LEV{[ k + 2 .. 5 ]} ) do Q[i] := Zero( Q[i] ); od;
    return ImmutableMatrix( F3, Q );
end;
LAct := k -> function( P, Binv ) return LCut( NormP( Binv * P ), k ); end;
VALS := List( Tuples( [ 0, 1, 2 ], 3 ), t -> t * One( F3 ) );
Completions := function( P, k )   # all P with the level-k rows replaced by arbitrary values
    local rows, res, tup, Q, j;
    rows := LEV[ k + 1 ]; res := [];
    for tup in Tuples( VALS, Length( rows ) ) do
        Q := MutableCopyMat( P );
        for j in [ 1 .. Length( rows ) ] do Q[ rows[j] ] := tup[j]; od;
        Add( res, ImmutableMatrix( F3, Q ) );
    od;
    return res;
end;
LDigits := l -> Concatenation( List( l, x -> String( IntFFE( x ) ) ) );
CIDX := [ 6 .. 9 ];
AffineOf := function( P, Binv )   # c -> L c + t on rows 6..9 (P has zero rows 6..9 and is fixed on levels 0..3)
    local t, L, j, E, Q;
    Q := NormP( Binv * P );
    if LCut( Q, 3 ) <> P then Error( "not in the stabiliser" ); fi;
    t := Concatenation( List( Q{ CIDX }, List ) );
    L := [];
    for j in [ 1 .. 12 ] do
        E := MutableCopyMat( P ); E[ CIDX[ QuoInt( j - 1, 3 ) + 1 ] ][ ( j - 1 ) mod 3 + 1 ] := One( F3 );
        Add( L, Concatenation( List( NormP( Binv * E ){ CIDX }, List ) ) - t );
    od;
    return [ TransposedMat( L ), t ];
end;
out := OutputTextFile( NODEFILE, false ); SetPrintFormattingStatus( out, false );
NNODES := [ 0, 0, 0, 0 ];
OutputNode := function( P, S )
    local gens, mats, af, B;
    gens := Pcgs( S );
    mats := Concatenation( InvMats( gens ), List( KMATS, B -> B^-1 ) );
    AppendTo( out, "N ", LDigits( Concatenation( List( P, List ) ) ), " ", Length( mats ), " ", Size( S ), "\n" );
    for B in mats do
        af := AffineOf( P, B );
        AppendTo( out, "G ", LDigits( Concatenation( af[1] ) ), " ", LDigits( af[2] ), "\n" );
    od;
end;
LProcess := function( k, P, S )   # P: a node of level k - 1 with stabiliser S; orbits on the level-k completions
    local gens, oprs, D, orbs, o, St;
    gens := Pcgs( S ); oprs := InvMats( gens );
    D := Completions( P, k );
    orbs := OrbitsDomain( S, D, gens, oprs, LAct( k ) );
    NNODES[ k + 1 ] := NNODES[ k + 1 ] + Length( orbs );
    for o in orbs do
        St := Stabilizer( S, o[1], gens, oprs, LAct( k ) );
        if Size( S ) <> Size( St ) * Length( o ) then Error( "orbit-stabiliser mismatch" ); fi;
        if k < MAXLEVEL then LProcess( k + 1, o[1], St ); elif MAXLEVEL = 3 then OutputNode( o[1], St ); fi;
    od;
end;
# level 0
allPN := [];
for U in Subspaces( F3^5, 3 ) do
    PN := TransposedMat( List( CanonicalBasis( U ), List ) );
    Add( allPN, ImmutableMatrix( F3, Concatenation( PN, NullMat( 8, 3, F3 ) ) ) );
od;
if ForAny( allPN, P -> NormP( P ) <> P ) then Error( "NormP not canonical" ); fi;
oprsH := InvMats( pcgsH );
orbs0 := OrbitsDomain( H, allPN, pcgsH, oprsH, LAct( 0 ) );
NNODES[1] := Length( orbs0 );
Print( "#P level 0: ", Length( allPN ), " points, ", Length( orbs0 ), " orbits, lengths ", List( orbs0, Length ), " (", Runtime() - t0, " ms)\n" );
for o in orbs0 do
    St := Stabilizer( H, o[1], pcgsH, oprsH, LAct( 0 ) );
    if Size( H ) <> Size( St ) * Length( o ) then Error( "orbit-stabiliser mismatch" ); fi;
    if MAXLEVEL >= 1 then LProcess( 1, o[1], St ); fi;
    Print( "#I level-0 orbit done: nodes per level so far ", NNODES, " (", Runtime() - t0, " ms)\n" );
od;
CloseStream( out );
Print( "#P nodes per level: ", NNODES, " (", Runtime() - t0, " ms)\n" );
QUIT;
