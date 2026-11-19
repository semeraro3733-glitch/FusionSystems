# Generation of the 49815 descendants of step size 2 of Q = SmallGroup(2187,9302) (19 November 2026):
# orbits of Aut(Q) on the complements of the nucleus N (order 3^2) in the multiplicator M (order 3^22)
# of the 3-covering group, level by level along a composition series of M/N (see r6c3_9302/notes.md).
# Run: gap -q -b -o 4g generate_ladder.g (about 10 minutes); writes q9302_groups.txt, q9302_params.txt, q9302_basis.g.
# Orbits of Aut(Q) on the complements of N in M (Q = SmallGroup(2187,9302)), level by level along the
# composition series 0 < W1 < W2 < W3 < M/N (dimensions 4, 6, 12, 20): levels 1-3 and statistics
LoadPackage( "anupq" ); LoadPackage( "autpgrp" );
F3 := GF(3);
Q := SmallGroup( 2187, 9302 );
Qs := PqPCover( Q );
pcs := Pcgs( Qs );
M := SubgroupNC( Qs, pcs{[ 8 .. Length( pcs ) ]} );
N := PCentralSeries( Qs, 3 )[3];
nat := NaturalHomomorphismByNormalSubgroup( Qs, M );
iso := IsomorphismGroups( Image( nat ), Q );
pi := CompositionMapping( iso, nat );
AQ := AutomorphismGroup( Q );
gensA := GeneratorsOfGroup( AQ );
gens6 := pcs{[ 1 .. 6 ]};
pN := Pcgs( N ); pM := InducedPcgsByGenerators( pcs, pcs{[ 8 .. Length( pcs ) ]} );
ex := m -> ExponentsOfPcElement( pM, m ) * One( F3 );
basN := List( pN, ex );
basis := ShallowCopy( basN );
for i in [ 1 .. Length( pM ) ] do
    v := ex( pM[i] );
    if RankMat( Concatenation( basis, [ v ] ) ) > Length( basis ) then Add( basis, v ); fi;
od;
matOf := function( a )
    local ys, h;
    ys := List( gens6, x -> PreImagesRepresentative( pi, ImagesRepresentative( a, ImagesRepresentative( pi, x ) ) ) );
    h := GroupHomomorphismByImages( Qs, Qs, gens6, ys );
    return List( basis, b -> ex( ImagesRepresentative( h, PcElementByExponents( pM, List( b, IntFFE ) ) ) ) );
end;
mats0 := List( gensA, matOf );
# coordinates w.r.t. basis: X0 = mats in the basis "basis"
Binv := basis^-1;
mats := List( mats0, m -> m * Binv );     # rows: images of the basis vectors, in basis coordinates
# composition series of M/N (rows 3..22), and a basis of M/N adapted to it
Amats := List( mats, m -> m{[ 3 .. 22 ]}{[ 3 .. 22 ]} );
MODMN := GModuleByMats( Amats, F3 );
cs := MTX.BasesCompositionSeries( MODMN );
Print( "#P composition series dims ", List( cs, Length ), "\n" );
adapted := [];
for k in [ 2 .. Length( cs ) ] do
    for v in cs[k] do
        if RankMat( Concatenation( adapted, [ v ] ) ) > Length( adapted ) then Add( adapted, v ); fi;
    od;
od;
# full change of basis on M: N basis (e1, e2) unchanged, M0 part replaced by the adapted vectors (lifted with 0 N-part)
P := IdentityMat( 22, F3 );
for i in [ 1 .. 20 ] do P[ 2 + i ] := Concatenation( [ Zero( F3 ), Zero( F3 ) ], adapted[i] ); od;
Pinv := P^-1;
G := List( mats, m -> P * m * Pinv );
Print( "#P N invariant: ", ForAll( G, m -> IsZero( m{[ 1, 2 ]}{[ 3 .. 22 ]} ) ), "\n" );
dims := List( cs{[ 2 .. Length( cs ) ]}, Length );
Print( "#P block lower triangular: ", ForAll( G, m -> ForAll( dims, d -> IsZero( m{[ 3 .. 2 + d ]}{[ 3 + d .. 22 ]} ) ) ), "\n" );
# the affine action of a 22x22 matrix g on h (a d x 2 matrix, d = dim W_k): h -> Ainv_k (h B + C_k)
actOn := function( h, g )
    local d, Ak, B, Ck;
    d := Length( h );
    Ak := g{[ 3 .. 2 + d ]}{[ 3 .. 2 + d ]};
    B := g{[ 1, 2 ]}{[ 1, 2 ]};
    Ck := g{[ 3 .. 2 + d ]}{[ 1, 2 ]};
    return Ak^-1 * ( h * B + Ck );
end;
# check that actOn is an action (right action): actOn( actOn( h, g1 ), g2 ) = actOn( h, g1 * g2 )
h0 := RandomMat( 20, 2, F3 );
Print( "#P action check: ", ForAll( [ 1 .. 5 ], i -> actOn( actOn( h0, G[i] ), G[i+1] ) = actOn( h0, G[i] * G[i+1] ) ), "\n" );
SaveG := function() PrintTo( "ladder_mats.g", "LADDER_G := ", G, ";\nLADDER_DIMS := ", dims, ";\n" ); end; SaveG();

flat := h -> Concatenation( h );
unflat := function( v, d ) return List( [ 1 .. d ], i -> v{[ 2*i - 1, 2*i ]} ); end;
actFlat := function( v, g ) local d; d := Length( v ) / 2; return ImmutableVector( F3, flat( actOn( unflat( v, d ), g ) ) ); end;
phi := GroupHomomorphismByImagesNC( AQ, Group( G ), gensA, G );
Print( "#P homomorphism check: ", ForAll( [ 1 .. Length( gensA ) ], i -> ImageElm( phi, gensA[i] ) = G[i] ), " ", ForAll( [ 1 .. 5 ], i -> ImageElm( phi, gensA[i] * gensA[i+1] ) = G[i] * G[i+1] ), "\n" );
matsOf := H -> List( GeneratorsOfGroup( H ), x -> ImageElm( phi, x ) );
D := Concatenation( [ 0 ], dims );     # 0, 4, 10, 12, 20
# level k: list of records rec( v (flat vector of length 2 D[k+1]), stab )
toInt := function( y ) local s, i; s := 0; for i in [ 1 .. Length( y ) ] do s := 3 * s + IntFFE( y[i] ); od; return s + 1; end;
fromInt := function( n, len ) local y, i; n := n - 1; y := []; for i in [ 1 .. len ] do y[ len + 1 - i ] := n mod 3; n := QuoInt( n, 3 ); od; return y * One( F3 ); end;
levels := [ [ rec( v := [], stab := AQ ) ] ];
for k in [ 1 .. 3 ] do
    t := Runtime();
    new := [];
    for r in levels[k] do
        fd := 2 * ( D[k+1] - D[k] );
        seen := BlistList( [ 1 .. 3^fd ], [] );
        gs := GeneratorsOfGroup( r.stab ); ms := List( gs, x -> ImageElm( phi, x ) );
        for n in [ 1 .. 3^fd ] do
            if seen[n] then continue; fi;
            pt := ImmutableVector( F3, Concatenation( r.v, fromInt( n, fd ) ) );
            os := OrbitStabilizer( r.stab, pt, gs, ms, actFlat );
            for q in os.orbit do seen[ toInt( q{[ 2 * D[k] + 1 .. 2 * D[k+1] ]} ) ] := true; od;
            Add( new, rec( v := pt, stab := os.stabilizer, len := Length( os.orbit ) ) );
        od;
    od;
    Add( levels, new );
    Print( "#P level ", k, ": ", Length( new ), " orbits (", Runtime() - t, " ms); stabilizer orders ", Collected( List( new, r -> Size( r.stab ) ) ), "\n" );
od;

# level 4: orbits of the stabilizer of each level-3 representative on the fibre (dimension F4 = 16),
# modulo the translations by the subgroup Kp (linear part +-identity): the action on the quotient is affine
F4 := 2 * ( D[5] - D[4] );
lowIdx := [ 1 .. 2 * D[4] ]; fibIdx := [ 2 * D[4] + 1 .. 2 * D[5] ];
affOf := function( g )     # the affine map v -> v L + t on flat vectors of length 40 (h -> Ainv (h B + C))
    local Ainv, B, C, L, tt;
    Ainv := g{[ 3 .. 22 ]}{[ 3 .. 22 ]}^-1; B := g{[ 1, 2 ]}{[ 1, 2 ]}; C := g{[ 3 .. 22 ]}{[ 1, 2 ]};
    L := KroneckerProduct( TransposedMat( Ainv ), B );
    tt := Concatenation( Ainv * C );
    return rec( L := ImmutableMatrix( F3, L ), t := ImmutableVector( F3, tt ) );
end;
# check against actFlat
g0 := G[3]; a0 := affOf( g0 ); v0 := ImmutableVector( F3, List( [ 1 .. 40 ], i -> Random( F3 ) ) );
Print( "#P affine check: ", v0 * a0.L + a0.t = actFlat( v0, g0 ), "\n" );
final := []; t := Runtime(); nquot := 0;
for j in [ 1 .. Length( levels[4] ) ] do
    r := levels[4][j];
    gs := GeneratorsOfGroup( r.stab ); ms := List( gs, x -> ImageElm( phi, x ) );
    psiImgs := List( ms, g -> DirectSumMat( g{[ 3 + D[4] .. 22 ]}{[ 3 + D[4] .. 22 ]}, g{[ 1, 2 ]}{[ 1, 2 ]} ) );
    psi := GroupHomomorphismByImagesNC( r.stab, Group( psiImgs ), gs, psiImgs );
    sc := DirectSumMat( -IdentityMat( D[5] - D[4], F3 ), -IdentityMat( 2, F3 ) );
    Zsc := Intersection( Image( psi ), Group( sc ) );
    Kp := PreImage( psi, Zsc );
    tv := [];
    for x in GeneratorsOfGroup( Kp ) do
        w := actFlat( Concatenation( r.v, ListWithIdenticalEntries( F4, Zero( F3 ) ) ), ImageElm( phi, x ) );
        Add( tv, w{ fibIdx } );
    od;
    if Length( tv ) > 0 and RankMat( tv ) > 0 then ech := SemiEchelonMat( tv ); else ech := rec( vectors := [], heads := ListWithIdenticalEntries( F4, 0 ) ); fi;
    piv := Filtered( [ 1 .. F4 ], c -> ech.heads[c] <> 0 );
    free := Filtered( [ 1 .. F4 ], c -> ech.heads[c] = 0 );
    reduce := function( y ) local c; y := ShallowCopy( y ); for c in piv do if not IsZero( y[c] ) then y := y - y[c] * ech.vectors[ ech.heads[c] ]; fi; od; return y; end;
    # the affine maps on the quotient coordinates (the free columns)
    qmaps := [];
    for g in ms do
        a := affOf( g );
        Mg := a.L{ fibIdx }{ fibIdx }; cg := r.v * a.L{ lowIdx }{ fibIdx } + a.t{ fibIdx };
        Mq := List( free, i -> reduce( Mg[i] ){ free } );
        cq := reduce( cg ){ free };
        # augmented matrix of q -> q Mq + cq, acting on (q, 1) from the right
        aug := List( Mq, row -> Concatenation( row, [ Zero( F3 ) ] ) );
        Add( aug, Concatenation( cq, [ One( F3 ) ] ) );
        Add( qmaps, ImmutableMatrix( F3, aug ) );
    od;
    nq := Length( free );
    seen := BlistList( [ 1 .. 3^nq ], [] );
    for n in [ 1 .. 3^nq ] do
        if seen[n] then continue; fi;
        q := ImmutableVector( F3, Concatenation( fromInt( n, nq ), [ One( F3 ) ] ) );
        if nq = 0 then o := [ q ]; else o := Orbit( r.stab, q, gs, qmaps, OnRight ); fi;
        for x in o do seen[ toInt( x{[ 1 .. nq ]} ) ] := true; od;
        q := q{[ 1 .. nq ]};
        y := ListWithIdenticalEntries( F4, Zero( F3 ) ); y{ free } := q;
        Add( final, rec( lev3 := j, v := ImmutableVector( F3, Concatenation( r.v, y ) ), len := Length( o ) ) );
    od;
    nquot := nquot + 3^nq;
    if j mod 20 = 0 then Print( "#P level 4: ", j, " of ", Length( levels[4] ), " representatives, ", Length( final ), " orbits so far (", Runtime() - t, " ms)\n" ); fi;
od;
Print( "#P level 4: ", Length( final ), " orbits in total (", nquot, " quotient points, ", Runtime() - t, " ms)\n" );
Pb := P * basis;     # adapted basis of M in pM coordinates
out := OutputTextFile( "q9302_params.txt", false ); SetPrintFormattingStatus( out, false );
AppendTo( out, "# the complements U of N in M (adapted basis, rows of h, N-coordinates): index;level-3 representative;orbit length on the quotient;40 digits\n" );
for k in [ 1 .. Length( final ) ] do AppendTo( out, k, ";", final[k].lev3, ";", final[k].len, ";", Concatenation( List( final[k].v, x -> String( IntFFE( x ) ) ) ), "\n" ); od;
CloseStream( out );
PrintTo( "q9302_basis.g", "Q9302_ADAPTED_BASIS := ", List( Pb, w -> List( w, IntFFE ) ), ";\n" );
Print( "#P parameters written\n" );
# the groups S = Q*/U, U = row space of [h | I] (adapted coordinates; N first)
Pb := P * basis;     # adapted basis of M in pM coordinates
codes := []; bad := 0; t := Runtime();
for k in [ 1 .. Length( final ) ] do
    h := unflat( final[k].v, 20 );
    rows := List( [ 1 .. 20 ], i -> Concatenation( h[i], IdentityMat( 20, F3 )[i] ) * Pb );
    U := SubgroupNC( Qs, List( rows, w -> PcElementByExponents( pM, List( w, IntFFE ) ) ) );
    nh := NaturalHomomorphismByNormalSubgroupNC( Qs, U );
    S := Image( nh );
    S := Image( IsomorphismRefinedPcGroup( S ) );
    if Size( S ) <> 3^9 or RankPGroup( S ) <> 6 or PClassPGroup( S ) <> 3 or Size( PCentralSeries( S, 3 )[3] ) <> 9 then bad := bad + 1; fi;
    Add( codes, CodePcGroup( S ) );
    if k mod 5000 = 0 then Print( "#P groups: ", k, " (", Runtime() - t, " ms)\n" ); fi;
od;
Print( "#P groups: ", Length( codes ), ", failing the checks: ", bad, " (", Runtime() - t, " ms)\n" );
out := OutputTextFile( "q9302_groups.txt", false ); SetPrintFormattingStatus( out, false );
for k in [ 1 .. Length( codes ) ] do AppendTo( out, k, ";2187;9302;0;", codes[k], "\n" ); od;
CloseStream( out );
Print( "#P written\n" );
QUIT;
