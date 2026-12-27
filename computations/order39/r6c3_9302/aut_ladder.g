#############################################################################
##
##  aut_ladder.g   Aut(S) for the groups S = Q*/U of the family q9302 (the
##                 descendants of step size 2 of Q = SmallGroup(2187,9302),
##                 generate_ladder.g), without autpgrp (29 November 2026).
##
##  Q* is the 3-covering group of Q, M its multiplicator (order 3^22), N the
##  nucleus (order 3^2) and U a complement of N in M.  Every automorphism of
##  S = Q*/U acts on S/P_2(S) = Q*/M = Q.  The image is the stabiliser of U
##  in Aut(Q), acting on Q* through the lifts of its elements.  The kernel is
##  Hom(S/Phi(S), P_2(S)) = 3^12 (x -> x f(x)), since P_2(S) = NU/U is
##  central of order 9.  This is the description of the automorphism group
##  of a descendant in the p-group generation algorithm.
##
##  The stabiliser is computed level by level along the composition series of
##  M/N of generate_ladder.g, whose adapted basis is stored in q9302_basis.g.
##  The fibres there have 3^8, 3^12 and 3^4 points.  The top fibre of 3^16
##  points is handled through the quotient by the translations of the
##  subgroup Kp, as in generate_ladder.g, followed by a correction by
##  elements of Kp.  The orbits never exceed the fibres; autpgrp would meet
##  orbits of about 10^9 subgroups.  Each generator of the stabiliser is
##  lifted to an automorphism of S, and the 12 central automorphisms are
##  added.  From these the record of Aut(S) in the format of
##  AutomorphismGroupPGroup is built (QL_Layered).  When Aut(S) is soluble,
##  glAutos is empty and agAutos is a layered pcgs along the action on
##  S/Phi(S), the kernel C2 of that action and the central automorphisms C3.
##  The LG layers of the special pcgs of S are S/Phi(S), Phi(S)/P_2(S) and
##  P_2(S); this is checked.  Otherwise glAutos are the lifts and agAutos is
##  the layered pcgs of the 3-group C2.  One line is written per group:
##    index;|Stab|;|Aut(S)|;glOrder;agOrder;glAutos;agAutos
##  agOrder is comma separated.  glAutos and agAutos list automorphisms,
##  separated by commas, each given by the images of the 9 elements of the
##  family pcgs of PcGroupCode( code, 3^9 ), 9 digits (exponents) per image.
##  The groups are those of
##  ../data/groups/q9302.txt (their codes are checked).
##
##  usage: gap -q -b -o 4g -l ";<repo>/gap" r6c3_9302/aut_ladder.g -c 'QL_Run( [ 142, 145 ], "out.txt" ); QUIT;'
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "anupq" ); LoadPackage( "autpgrp" ); LoadPackage( "FusionSystems" );
QL_DIR := FS_Repo( "order39/r6c3_9302/" );
QL_F := GF( 3 );
Read( Concatenation( QL_DIR, "q9302_basis.g" ) );
QL_Q := SmallGroup( 2187, 9302 );
QL_Qs := PqPCover( QL_Q );
QL_pcs := Pcgs( QL_Qs );
QL_M := SubgroupNC( QL_Qs, QL_pcs{[ 8 .. Length( QL_pcs ) ]} );
QL_N := PCentralSeries( QL_Qs, 3 )[3];
QL_nat := NaturalHomomorphismByNormalSubgroup( QL_Qs, QL_M );
QL_pi := CompositionMapping( IsomorphismGroups( Image( QL_nat ), QL_Q ), QL_nat );
QL_AQ := AutomorphismGroup( QL_Q );
QL_gens6 := QL_pcs{[ 1 .. 6 ]};
QL_pM := InducedPcgsByGenerators( QL_pcs, QL_pcs{[ 8 .. Length( QL_pcs ) ]} );
QL_ex := m -> ExponentsOfPcElement( QL_pM, m ) * One( QL_F );
QL_Pb := ImmutableMatrix( QL_F, Q9302_ADAPTED_BASIS * One( QL_F ) );
QL_Pbinv := QL_Pb^-1;
QL_D := [ 0, 4, 10, 12, 20 ];
QL_elt := w -> PcElementByExponents( QL_pM, List( w, IntFFE ) );
if Length( QL_pM ) <> 22 or Size( QL_N ) <> 9 or SubgroupNC( QL_Qs, List( QL_Pb{[ 1, 2 ]}, QL_elt ) ) <> QL_N then
    Error( "aut_ladder.g: the set-up does not match generate_ladder.g" );
fi;

# the lift of an automorphism a of Q to Q*, and its matrix on M in the adapted basis (rows: images of
# the basis vectors)
QL_Lift := function( a )
    local ys;
    ys := List( QL_gens6, x -> PreImagesRepresentative( QL_pi, ImagesRepresentative( a, ImagesRepresentative( QL_pi, x ) ) ) );
    return GroupHomomorphismByImagesNC( QL_Qs, QL_Qs, QL_gens6, ys );
end;
QL_Mat := function( a )
    local h;
    h := QL_Lift( a );
    return ImmutableMatrix( QL_F, List( QL_Pb, b -> QL_ex( ImagesRepresentative( h, QL_elt( b ) ) ) ) * QL_Pbinv );
end;
# the affine map h -> A^-1 ( h B + C ) of the complements (h: 20 x 2, flattened by rows) as an
# augmented matrix on ( v, 1 ), restricted to the first 2d coordinates (d = 4, 10, 12, 20)
QL_Aug := function( g, d )
    local Ainv, B, C, L, t, a, i;
    Ainv := g{[ 3 .. 22 ]}{[ 3 .. 22 ]}^-1; B := g{[ 1, 2 ]}{[ 1, 2 ]}; C := g{[ 3 .. 22 ]}{[ 1, 2 ]};
    L := KroneckerProduct( TransposedMat( Ainv ), B );
    t := Concatenation( Ainv * C );
    a := List( [ 1 .. 2 * d ], i -> Concatenation( L[i]{[ 1 .. 2 * d ]}, [ Zero( QL_F ) ] ) );
    Add( a, Concatenation( t{[ 1 .. 2 * d ]}, [ One( QL_F ) ] ) );
    return ImmutableMatrix( QL_F, a );
end;
QL_Check := function()
    local G, ok, g, v, d;
    G := List( GeneratorsOfGroup( QL_AQ ), QL_Mat );
    ok := ForAll( G, m -> IsZero( m{[ 1, 2 ]}{[ 3 .. 22 ]} ) and ForAll( QL_D{[ 2 .. 4 ]}, d -> IsZero( m{[ 3 .. 2 + d ]}{[ 3 + d .. 22 ]} ) ) );
    # the restriction to the first rows is compatible with the full action
    for g in G do
        v := List( [ 1 .. 40 ], i -> Random( QL_F ) );
        for d in QL_D{[ 2 .. 4 ]} do
            ok := ok and ( Concatenation( v, [ One( QL_F ) ] ) * QL_Aug( g, 20 ) ){[ 1 .. 2 * d ]} = ( Concatenation( v{[ 1 .. 2 * d ]}, [ One( QL_F ) ] ) * QL_Aug( g, d ) ){[ 1 .. 2 * d ]};
        od;
    od;
    return ok;
end;
if not QL_Check() then Error( "aut_ladder.g: the matrices are not block lower triangular in the stored basis" ); fi;

# the stabilisers of the prefixes of the levels 1-3 (cached)
QL_StabCache := rec( );
QL_Key := v -> Concatenation( List( v, x -> String( IntFFE( x ) ) ) );
QL_StabPrefix := function( v, k )
    local key, H, gs, acts, os, d, pt;
    if k = 0 then return QL_AQ; fi;
    d := QL_D[ k + 1 ];
    key := Concatenation( "L", String( k ), "_", QL_Key( v{[ 1 .. 2 * d ]} ) );
    if IsBound( QL_StabCache.( key ) ) then return QL_StabCache.( key ); fi;
    H := QL_StabPrefix( v, k - 1 );
    gs := GeneratorsOfGroup( H );
    acts := List( gs, a -> QL_Aug( QL_Mat( a ), d ) );
    pt := ImmutableVector( QL_F, Concatenation( v{[ 1 .. 2 * d ]}, [ One( QL_F ) ] ) );
    os := OrbitStabilizer( H, pt, gs, acts, OnRight );
    QL_StabCache.( key ) := os.stabilizer;
    return os.stabilizer;
end;

# the stabiliser of the complement with the flat vector v (length 40) in Aut(Q); len is the orbit
# length on the quotient of the top fibre stored in q9302_params.txt (checked)
QL_Stab := function( v, len )
    local H, gs, ms, augs, psiImgs, psi, sc, Zsc, Kp, kgs, tv, z, ech, piv, free, reduce, F4, fibIdx, qmaps, a, g,
          Mg, cg, Mq, cq, aug, nq, q, os, Sq, stabgens, x, w, c, k0, imgs, hom, K0, St, i, E;
    F4 := 16; fibIdx := [ 25 .. 40 ];
    H := QL_StabPrefix( v, 3 );
    gs := GeneratorsOfGroup( H );
    ms := List( gs, QL_Mat );
    augs := List( ms, g -> QL_Aug( g, 20 ) );
    psiImgs := List( ms, g -> DirectSumMat( g{[ 15 .. 22 ]}{[ 15 .. 22 ]}, g{[ 1, 2 ]}{[ 1, 2 ]} ) );
    psi := GroupHomomorphismByImagesNC( H, Group( psiImgs ), gs, psiImgs );
    sc := DirectSumMat( -IdentityMat( 8, QL_F ), -IdentityMat( 2, QL_F ) );
    Zsc := Intersection( Image( psi ), Group( sc ) );
    Kp := PreImage( psi, Zsc );
    kgs := GeneratorsOfGroup( Kp );
    # the translations of the generators of Kp on the fibre over v{[1..24]}
    z := ImmutableVector( QL_F, Concatenation( v{[ 1 .. 24 ]}, ListWithIdenticalEntries( F4, Zero( QL_F ) ), [ One( QL_F ) ] ) );
    tv := List( kgs, x -> ( z * QL_Aug( QL_Mat( x ), 20 ) ){ fibIdx } );
    if Length( tv ) > 0 and RankMat( tv ) > 0 then ech := SemiEchelonMat( tv ); else ech := rec( vectors := [], heads := ListWithIdenticalEntries( F4, 0 ) ); fi;
    piv := Filtered( [ 1 .. F4 ], c -> ech.heads[c] <> 0 );
    free := Filtered( [ 1 .. F4 ], c -> ech.heads[c] = 0 );
    reduce := function( y ) local c; y := ShallowCopy( y ); for c in piv do if not IsZero( y[c] ) then y := y - y[c] * ech.vectors[ ech.heads[c] ]; fi; od; return y; end;
    if ForAny( piv, c -> not IsZero( v[ 24 + c ] ) ) then Error( "QL_Stab: v is not the representative of generate_ladder.g" ); fi;
    # the affine action of H on the quotient coordinates
    qmaps := [];
    for a in augs do
        Mg := a{ fibIdx }{ fibIdx }; cg := v{[ 1 .. 24 ]} * a{[ 1 .. 24 ]}{ fibIdx } + a[41]{ fibIdx };
        Mq := List( free, i -> reduce( Mg[i] ){ free } );
        cq := reduce( cg ){ free };
        aug := List( Mq, row -> Concatenation( row, [ Zero( QL_F ) ] ) );
        Add( aug, Concatenation( cq, [ One( QL_F ) ] ) );
        Add( qmaps, ImmutableMatrix( QL_F, aug ) );
    od;
    nq := Length( free );
    q := ImmutableVector( QL_F, Concatenation( v{ 24 + free }, [ One( QL_F ) ] ) );
    if nq = 0 then
        Sq := H; if len <> 1 then Error( "QL_Stab: orbit length ", len, " expected, 1 found" ); fi;
    else
        os := OrbitStabilizer( H, q, gs, qmaps, OnRight );
        if Length( os.orbit ) <> len then Error( "QL_Stab: orbit length ", len, " expected, ", Length( os.orbit ), " found" ); fi;
        Sq := os.stabilizer;
    fi;
    # Stab(v) = { x in Sq : v x = v }: every x in Sq moves v by a translation in the span of tv, which
    # an element of Kp undoes; with K0 = the elements of Kp acting trivially on the fibre
    stabgens := [];
    for x in GeneratorsOfGroup( Sq ) do
        w := ( Concatenation( v, [ One( QL_F ) ] ) * QL_Aug( QL_Mat( x ), 20 ) ){ fibIdx } - v{ 24 + [ 1 .. F4 ] };
        if IsZero( w ) then Add( stabgens, x ); continue; fi;
        c := SolutionMat( tv, -w );
        if c = fail then Error( "QL_Stab: the translation is not in the span of Kp" ); fi;
        Add( stabgens, x * Product( List( [ 1 .. Length( kgs ) ], i -> kgs[i]^IntFFE( c[i] ) ) ) );
    od;
    # K0 is the kernel of Kp -> span(tv), computed in an elementary abelian pc group (a matrix group of
    # translations makes GAP act on up to 3^16 vectors)
    if Length( kgs ) > 0 then
        if IsZero( tv ) then
            Append( stabgens, kgs );
        else
            E := ElementaryAbelianGroup( IsPcGroup, 3^Length( ech.vectors ) );
            imgs := List( tv, t -> PcElementByExponentsNC( Pcgs( E ), IntVecFFE( SolutionMat( ech.vectors, t ) ) ) );
            hom := GroupHomomorphismByImagesNC( Kp, E, kgs, imgs );
            K0 := Kernel( hom );
            Append( stabgens, GeneratorsOfGroup( K0 ) );
        fi;
    fi;
    St := SubgroupNC( H, stabgens );
    if Size( St ) * len * 3^RankMat( Concatenation( tv, [ ListWithIdenticalEntries( F4, Zero( QL_F ) ) ] ) ) <> Size( H ) then
        Error( "QL_Stab: the order of the stabiliser does not match" );
    fi;
    return St;
end;

# the group S of index k: U, S0 = Q*/U, the refined pc group S1 and G = PcGroupCode( code )
QL_Codes := fail;
QL_Params := fail;
QL_ReadData := function()
    local line, w;
    QL_Codes := []; QL_Params := [];
    for line in SplitString( StringFile( Concatenation( QL_DIR, "../data/groups/q9302.txt" ) ), "\n" ) do
        if Length( line ) = 0 then continue; fi;
        w := SplitString( line, ";" );
        QL_Codes[ Int( w[1] ) ] := Int( w[5] );
    od;
    for line in SplitString( StringFile( Concatenation( QL_DIR, "q9302_params.txt" ) ), "\n" ) do
        if Length( line ) = 0 or line[1] = '#' then continue; fi;
        w := SplitString( line, ";" );
        QL_Params[ Int( w[1] ) ] := rec( lev3 := Int( w[2] ), len := Int( w[3] ), v := ImmutableVector( QL_F, List( w[4], c -> ( IntChar( c ) - 48 ) * One( QL_F ) ) ) );
    od;
end;

# the automorphisms of G = PcGroupCode( code ) given by the stabiliser and the central ones, as lists
# of images of the family pcgs; returns rec( G, auts, central, stabOrder )
QL_AutGenerators := function( k )
    local par, v, h, rows, U, nh, S0, isoR, S1, G, pG, p1, QsToG, GToQs, St, auts, a, hq, imgs, ggen, NG, nb, central, i, j, c;
    if QL_Codes = fail then QL_ReadData(); fi;
    par := QL_Params[k];
    v := par.v;
    h := List( [ 1 .. 20 ], i -> v{[ 2 * i - 1, 2 * i ]} );
    rows := List( [ 1 .. 20 ], i -> Concatenation( h[i], IdentityMat( 20, QL_F )[i] ) * QL_Pb );
    U := SubgroupNC( QL_Qs, List( rows, QL_elt ) );
    nh := NaturalHomomorphismByNormalSubgroupNC( QL_Qs, U );
    S0 := Image( nh );
    isoR := IsomorphismRefinedPcGroup( S0 );
    S1 := Image( isoR );
    if CodePcGroup( S1 ) <> QL_Codes[k] then Error( "QL_AutGenerators: the code of q9302.", k, " does not match" ); fi;
    G := PcGroupCode( QL_Codes[k], 3^9 );
    pG := FamilyPcgs( G ); p1 := Pcgs( S1 );
    QsToG := x -> PcElementByExponentsNC( pG, ExponentsOfPcElement( p1, ImagesRepresentative( isoR, ImagesRepresentative( nh, x ) ) ) );
    GToQs := g -> PreImagesRepresentative( nh, PreImagesRepresentative( isoR, PcElementByExponentsNC( p1, ExponentsOfPcElement( pG, g ) ) ) );
    St := QL_Stab( v, par.len );
    auts := [];
    for a in GeneratorsOfGroup( St ) do
        hq := QL_Lift( a );
        if not ForAll( GeneratorsOfGroup( U ), u -> ImagesRepresentative( hq, u ) in U ) then Error( "QL_AutGenerators: U is not stabilised" ); fi;
        imgs := List( pG, g -> QsToG( ImagesRepresentative( hq, GToQs( g ) ) ) );
        c := GroupHomomorphismByImages( G, G, AsList( pG ), imgs );
        if c = fail or not IsBijective( c ) then Error( "QL_AutGenerators: a lift is not an automorphism" ); fi;
        Add( auts, c );
    od;
    # the central automorphisms x -> x f(x), f in Hom(G/Phi(G), P_2(G))
    ggen := List( QL_gens6, QsToG );
    NG := PCentralSeries( G, 3 )[3];
    if Size( NG ) <> 9 or NG <> SubgroupNC( G, List( GeneratorsOfGroup( QL_N ), QsToG ) ) then Error( "QL_AutGenerators: P_2(S) is not the image of N" ); fi;
    nb := Pcgs( NG );
    central := [];
    for i in [ 1 .. 6 ] do
        for j in [ 1 .. 2 ] do
            imgs := ShallowCopy( ggen ); imgs[i] := imgs[i] * nb[j];
            c := GroupHomomorphismByImages( G, G, ggen, imgs );
            if c = fail or not IsBijective( c ) then Error( "QL_AutGenerators: a central map is not an automorphism" ); fi;
            Add( central, c );
        od;
    od;
    return rec( G := G, auts := auts, central := central, stabOrder := Size( St ) );
end;

# the record of Aut(G) = < auts, central > (of order expected) in the format of AutomorphismGroupPGroup:
# when Aut(G) is soluble, glAutos = [] and agAutos is a layered pcgs along G/Phi(G) (a pcgs of the image
# in GL(6,3)), C2/C3 and C3 (C2 the kernel of the action on G/Phi(G), C3 the central automorphisms,
# the kernel of the action on G/P_2(G)); otherwise glAutos are the given generators, glOrder the order
# of the image in GL(6,3), and agAutos the layered pcgs of the 3-group C2
QL_Layered := function( G, auts, central, expected )
    local pG, spec, d, lgf, gensA, A, nice, P, gensP, matOf, mats, hom2, C2P, C3P, glOrder, iso, Pc, C2, C3,
          mp1, mp2, mp3, ags, agOrder, from, glAutos;
    pG := FamilyPcgs( G );
    spec := SpecialPcgs( G ); d := RankPGroup( G );
    lgf := LGFirst( spec );
    if d <> 6 or lgf <> [ 1, 7, 8, 10 ] or SubgroupNC( G, spec{[ 7 .. 9 ]} ) <> FrattiniSubgroup( G )
       or SubgroupNC( G, spec{[ 8, 9 ]} ) <> PCentralSeries( G, 3 )[3] then
        Error( "QL_Layered: unexpected LG layers ", lgf );
    fi;
    gensA := Concatenation( auts, central );
    A := Group( gensA );
    SetIsGroupOfAutomorphisms( A, true );
    AssignNiceMonomorphismAutomorphismGroup( A, G );
    nice := NiceMonomorphism( A );
    P := Image( nice, A );
    if Size( P ) <> expected then Error( "QL_Layered: the automorphisms generate a group of order ", Size( P ), " instead of ", expected ); fi;
    gensP := List( gensA, a -> ImagesRepresentative( nice, a ) );
    matOf := a -> ImmutableMatrix( GF( 3 ), List( spec{[ 1 .. d ]}, x -> ExponentsOfPcElement( spec, ImagesRepresentative( a, x ) ){[ 1 .. d ]} * One( GF( 3 ) ) ) );
    mats := List( gensA, matOf );
    hom2 := GroupHomomorphismByImagesNC( P, Group( mats, IdentityMat( d, GF( 3 ) ) ), gensP, mats );
    C2P := Kernel( hom2 );
    C3P := SubgroupNC( P, List( central, a -> ImagesRepresentative( nice, a ) ) );
    if Size( C3P ) <> 3^12 or not IsSubgroup( C2P, C3P ) or not IsElementaryAbelian( C2P / C3P ) then Error( "QL_Layered: unexpected kernels" ); fi;
    glOrder := Size( P ) / Size( C2P );
    if IsSolvableGroup( P ) then
        iso := IsomorphismPcGroup( P ); Pc := Image( iso );
        C2 := Image( iso, C2P ); C3 := Image( iso, C3P );
        mp1 := ModuloPcgs( Pc, C2 ); mp2 := ModuloPcgs( C2, C3 ); mp3 := InducedPcgs( Pcgs( Pc ), C3 );
        ags := Concatenation( AsList( mp1 ), AsList( mp2 ), AsList( mp3 ) );
        agOrder := Concatenation( RelativeOrders( mp1 ), RelativeOrders( mp2 ), RelativeOrders( mp3 ) );
        glAutos := []; glOrder := 1;
    else
        iso := IsomorphismPcGroup( C2P ); Pc := Image( iso );
        C3 := Image( iso, C3P );
        mp2 := ModuloPcgs( Pc, C3 ); mp3 := InducedPcgs( Pcgs( Pc ), C3 );
        ags := Concatenation( AsList( mp2 ), AsList( mp3 ) );
        agOrder := Concatenation( RelativeOrders( mp2 ), RelativeOrders( mp3 ) );
        glAutos := List( auts, a -> List( pG, g -> ImagesRepresentative( a, g ) ) );
    fi;
    from := x -> PreImagesRepresentative( nice, PreImagesRepresentative( iso, x ) );
    if glOrder * Product( agOrder ) <> expected then Error( "QL_Layered: wrong relative orders" ); fi;
    return rec( glOrder := glOrder, glAutos := glAutos, agOrder := agOrder,
                agAutos := List( ags, x -> List( pG, g -> ImagesRepresentative( from( x ), g ) ) ) );
end;

# the record of AutomorphismGroupPGroup format for G from lists of images of the family pcgs
QL_AutRecord := function( G, L )
    local pG;
    pG := FamilyPcgs( G );
    if not IsPGroup( G ) then Error( "QL_AutRecord: not a p-group" ); fi;     # (sets the filter PGAutomorphism needs)
    return rec( glAutos := List( L.glAutos, imgs -> PGAutomorphism( G, pG, imgs ) ), glOrder := L.glOrder, glOper := [],
                agOrder := L.agOrder, group := G, agAutos := List( L.agAutos, imgs -> PGAutomorphism( G, pG, imgs ) ),
                one := IdentityPGAutomorphism( G ), size := L.glOrder * Product( L.agOrder ) );
end;

QL_Encode := function( pG, imgs )
    return Concatenation( List( imgs, x -> Concatenation( List( ExponentsOfPcElement( pG, x ), String ) ) ) );
end;

QL_Run := function( indices, file )
    local k, t, r, expected, L, line, h, G2, ok, pG, out, enc, tr;
    for k in indices do
        t := Runtime();
        r := QL_AutGenerators( k );
        expected := r.stabOrder * 3^12;
        L := QL_Layered( r.G, r.auts, r.central, expected );
        # check on a fresh copy of G: FS_AutHandle accepts the record, its model has the right order,
        # and every generator maps into the model
        G2 := PcGroupCode( CodePcGroup( r.G ), 3^9 );
        pG := FamilyPcgs( G2 );
        tr := imgs -> List( imgs, x -> PcElementByExponentsNC( pG, ExponentsOfPcElement( FamilyPcgs( r.G ), x ) ) );
        h := FS_AutHandle( G2, QL_AutRecord( G2, rec( glOrder := L.glOrder, agOrder := L.agOrder,
                 glAutos := List( L.glAutos, tr ), agAutos := List( L.agAutos, tr ) ) ) );
        ok := Size( h.model ) = expected and h.ispc = ( L.glOrder = 1 ) and ForAll( Concatenation( r.auts, r.central ), a ->
                  h.to( GroupHomomorphismByImagesNC( G2, G2, AsList( pG ), List( FamilyPcgs( r.G ), g -> PcElementByExponentsNC( pG, ExponentsOfPcElement( FamilyPcgs( r.G ), ImagesRepresentative( a, g ) ) ) ) ) ) in h.model );
        if not ok then Error( "QL_Run: the record of q9302.", k, " fails its check" ); fi;
        enc := auts -> JoinStringsWithSeparator( List( auts, imgs -> QL_Encode( FamilyPcgs( r.G ), imgs ) ), "," );
        line := Concatenation( String( k ), ";", String( r.stabOrder ), ";", String( expected ), ";", String( L.glOrder ), ";",
                               JoinStringsWithSeparator( List( L.agOrder, String ), "," ), ";", enc( L.glAutos ), ";", enc( L.agAutos ) );
        PrintTo( "*stdout*", "#Q ", k, ": |Stab| = ", r.stabOrder, ", |Aut(S)| = ", expected, ", glOrder ", L.glOrder, ", ",
                 Length( L.glAutos ), " glAutos, ", Length( L.agOrder ), " agAutos (", Runtime() - t, " ms)\n" );
        out := OutputTextFile( file, true ); SetPrintFormattingStatus( out, false );
        AppendTo( out, line, "\n" ); CloseStream( out );
    od;
end;
