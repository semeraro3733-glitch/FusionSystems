#############################################################################
##
##  identify_302.g   The ten fusion systems on S = UT_3(49) =
##                   SmallGroup(7^6,302) and the ten groups G with
##                   L = PSL_3(49) <= G <= Aut(L).
##
##  Out(L) = <d> : <phi, gamma> is dihedral of order 12 (d diagonal of order
##  3, phi the field automorphism, gamma the graph automorphism) and has 10
##  classes of subgroups H, so there are 10 groups G = L.H up to conjugacy
##  in Aut(L).  Each F_S(G) is saturated with O_7 = 1 and O^7 = F, so it is
##  isomorphic to one of the systems of the list of Stage 2.
##
##  Out_{F_S(G)}(S) = N_G(S)/S (C_G(S) = Z(S)) is the preimage of H in
##     X = T : <phi, gamma'>,   T = { diag(a,b,1) } = C_48 x C_48
##  (the torus of PGL_3(49)), where phi: (a,b) -> (a^7,b^7) and gamma' (the
##  graph automorphism followed by the conjugation with the antidiagonal
##  matrix, which normalizes the group of upper triangular matrices and has
##  order 2) acts as diag(a,b,1) -> diag(1,b^-1,a^-1) = diag(a,ab^-1,1) modulo
##  scalars; the torus T_0 of L consists of the (a,b) with ab a cube, and
##  Out(L) = X/T_0.
##
##  X acts on Z(S) = { x_13(z) : z in GF(49) }: diag(a,b,1) as z -> az, phi as
##  z -> z^7 and gamma' as z -> -z.
##
##  The script computes invariants of the ten groups K = N_G(S)/S and of the
##  groups K = Out_F(S) of the ten systems of the list (from the stored
##  generators of a complement of Inn(S) in Aut_F(S), through its faithful
##  action on S/Phi(S) + Z(S)): the order, the abelian invariants, the order
##  of the centre, the orders and lengths of the conjugacy classes, and the
##  numbers of elements of K with a centralizer of order 1, 7, 49 in Z(S)
##  (the complement is determined by F up to conjugacy and Z(S) is
##  characteristic, so these are invariants of F).  If the invariants of
##  the ten groups N_G(S)/S are pairwise different and the two lists of
##  invariants agree, the ten groups G give ten pairwise non-isomorphic
##  fusion systems, hence all ten systems of the list, and the invariants
##  match the systems with the groups.
##
##  usage: gap -q -b -l ";<repo>/gap" identify_302.g -c 'FS76_Identify302(); QUIT;'
##
##  FS76_Identify773_780() does the same for PSL_4(7) (SmallGroup(7^6,773),
##  Out = 2^2, 5 groups) and PSU_4(7) (SmallGroup(7^6,780), Out = D_8, 8
##  groups); there the invariants of the abstract groups N_G(S)/S suffice.
##
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order76/scripts/common.g" ) ); fi;

# invariants of a soluble group G (computed in a pc group) with a
# homomorphism act from G to GL(Z(S)) = GL_2(7): see above
FS76_GroupInvariants := function( G, act )
    local iso, P, cl, one;
    iso := IsomorphismPcGroup( G );
    P := Image( iso );
    cl := ConjugacyClasses( P );
    one := IdentityMat( 2, GF( 7 ) );
    if act = fail then
        return [ Size( P ), AbelianInvariants( P ), Size( Centre( P ) ), Length( cl ),
                 Collected( List( cl, c -> [ Order( Representative( c ) ), Size( c ) ] ) ) ];
    fi;
    return [ Size( P ), AbelianInvariants( P ), Size( Centre( P ) ), Length( cl ),
             Collected( List( cl, c -> [ Order( Representative( c ) ), Size( c ) ] ) ),
             List( [ 0 .. 2 ], k -> Sum( Filtered( cl, c -> 2 - RankMat( act( PreImagesRepresentative( iso, Representative( c ) ) ) - one ) = k ), Size ) ) ];
end;

# the invariants (without the action on the centre) of the groups Out_F(S)
# of the systems of the list of SmallGroup(7^6,id), from the stored
# generators of a complement of Inn(S) in Aut_F(S) acting on S/Phi(S)
FS76_OutFSInvariantsOfList := function( id )
    local L, S, pcgs, r, auts, res;
    Read( FS76_Path( "data/systems/", String( id ), ".g" ) );
    L := ValueGlobal( Concatenation( "FS76_SYSTEMS_", String( id ) ) );
    S := SmallGroup( 7^6, id ); pcgs := Pcgs( S );
    res := [];
    for r in L do
        auts := List( r.data.autS, imgs -> GroupHomomorphismByImagesNC( S, S, AsList( pcgs ), List( imgs, e -> PcElementByExponents( pcgs, e ) ) ) );
        Add( res, FS76_GroupInvariants( Group( List( auts, a -> FS_FrattiniMatrix( S, g -> ImagesRepresentative( a, g ) ) ) ), fail ) );
    od;
    return res;
end;

# X a group with normal subgroups T0 < T (T the torus of the group of inner
# and diagonal automorphisms, T0 that of the simple group L, X/T0 = Out(L)):
# the invariants of the preimages in X of the classes of subgroups of X/T0
# against those of the list of the group id
FS76_IdentifyByTorus := function( id, name, X, T, T0 )
    local q, cls, groups, found, ok, i, pos;
    q := NaturalHomomorphismByNormalSubgroup( X, T0 );
    cls := List( ConjugacyClassesSubgroups( Image( q ) ), Representative );
    groups := List( cls, H -> FS76_GroupInvariants( PreImage( q, H ), fail ) );
    found := FS76_OutFSInvariantsOfList( id );
    ok := Length( Set( groups ) ) = Length( groups ) and SortedList( groups ) = SortedList( found );
    Print( "SmallGroup(7^6,", id, "), L = ", name, ": Out(L) of order ", Size( Image( q ) ), " with ", Length( cls ), " classes of subgroups, ", Length( found ), " systems in the list\n" );
    Print( "  the invariants [ order, abelian invariants, |centre|, number of classes, class orders ] of the groups N_G(S)/S, L <= G <= Aut(L), are pairwise different: ",
           Length( Set( groups ) ) = Length( groups ), "\n" );
    Print( "  the groups Out_F(S) of the systems of the list have the same invariants: ", SortedList( groups ) = SortedList( found ), "\n" );
    for i in [ 1 .. Length( found ) ] do
        pos := Position( groups, found[i] );
        if pos = fail then Print( "  system ", i, ": no group\n" );
        else Print( "  system ", i, ": |Out_F(S)| = ", found[i][1], ", abelian invariants ", found[i][2], ": G/L of order ", Size( cls[pos] ), " (", StructureDescription( cls[pos] ),
                    "), G/L meets T/T0 in a group of order ", Size( Intersection( cls[pos], Image( q, T ) ) ), "\n" ); fi;
    od;
    Print( "  all systems of the list are realised by the groups G with L <= G <= Aut(L): ", ok, "\n" );
    return ok;
end;

# PSL_4(7) (773) and PSU_4(7) (780)
FS76_Identify773_780 := function()
    local A, x, y, z, gam, AG, X, emb, T, T0, ok, phi, N, nat, e1;
    # PSL_4(7): T = { diag(a,b,c,1) } = C_6^3; gamma' (graph automorphism and
    # conjugation with the antidiagonal matrix): diag(a,b,c,1) -> diag(1,c^-1,b^-1,a^-1)
    # = diag(a, a c^-1, a b^-1, 1) modulo scalars; T_0: abc a square
    A := AbelianGroup( IsPcGroup, [ 6, 6, 6 ] );
    x := A.1; y := A.2; z := A.3;
    gam := GroupHomomorphismByImages( A, A, [ x, y, z ], [ x * y * z, z^-1, y^-1 ] );
    AG := Group( gam );
    if Size( AG ) <> 2 then Error( "gamma'" ); fi;
    X := SemidirectProduct( AG, A );
    emb := Embedding( X, 2 );
    T := Image( emb, A );
    T0 := Subgroup( X, List( [ x^2, y^2, z^2, x * y, x * z ], g -> Image( emb, g ) ) );
    if Index( T, T0 ) <> 2 or not IsNormal( X, T0 ) then Error( "T_0 for PSL_4(7)" ); fi;
    ok := FS76_IdentifyByTorus( 773, "PSL_4(7)", X, T, T0 );
    # PSU_4(7) (hermitian form with antidiagonal Gram matrix): the diagonal
    # matrices diag(a,b,b^-7,a^-7) of GU_4(7), a, b in GF(49)^*, modulo the
    # scalars (lambda^8 = 1); phi: a -> a^7; SU_4(7): (ab)^6 = 1
    A := AbelianGroup( IsPcGroup, [ 48, 48 ] );
    x := A.1; y := A.2;
    phi := GroupHomomorphismByImages( A, A, [ x, y ], [ x^7, y^7 ] );
    AG := Group( phi );
    X := SemidirectProduct( AG, A );
    emb := Embedding( X, 2 );
    N := Subgroup( X, [ Image( emb, ( x * y )^6 ) ] );
    if Size( N ) <> 8 or not IsNormal( X, N ) then Error( "scalars of GU_4(7)" ); fi;
    nat := NaturalHomomorphismByNormalSubgroup( X, N );
    T := Image( nat, Image( emb, A ) );
    T0 := Image( nat, Subgroup( X, List( [ x * y^-1, x^8, y^8 ], g -> Image( emb, g ) ) ) );
    if Size( T ) <> 288 or Size( T0 ) <> 72 or not IsNormal( Image( nat ), T0 ) then Error( "T_0 for PSU_4(7)" ); fi;
    ok := FS76_IdentifyByTorus( 780, "PSU_4(7)", Image( nat ), T, T0 ) and ok;
    return ok;
end;

FS76_Identify302 := function()
    local S, pcgs, L, r, auts, mats, G, found, A, x, y, phi, gam, AG, X, emb, T, T0, q, Q, cls, H, groups, names, i, j, ok, d, sub, k, name, pos, graph, fused,
          ZS, pcZ, zmat, m, F49, zeta, bas, lin, xact, hom, e1;
    # --- the systems of the list
    Read( FS76_Path( "data/systems/302.g" ) );
    L := ValueGlobal( "FS76_SYSTEMS_302" );
    S := SmallGroup( 7^6, 302 ); pcgs := Pcgs( S );
    found := [];
    ZS := Centre( S ); pcZ := Pcgs( ZS );
    if Size( ZS ) <> 49 then Error( "Z(S)" ); fi;
    zmat := a -> List( pcZ, g -> ExponentsOfPcElement( pcZ, ImagesRepresentative( a, g ) ) * One( GF( 7 ) ) );
    for r in L do
        auts := List( r.data.autS, imgs -> GroupHomomorphismByImagesNC( S, S, AsList( pcgs ), List( imgs, e -> PcElementByExponents( pcgs, e ) ) ) );
        # the block diagonal matrices of the actions on S/Phi(S) and on Z(S)
        mats := [];
        for i in [ 1 .. Length( auts ) ] do
            m := NullMat( 6, 6, GF( 7 ) );
            m{[ 1 .. 4 ]}{[ 1 .. 4 ]} := FS_FrattiniMatrix( S, g -> ImagesRepresentative( auts[i], g ) );
            m{[ 5, 6 ]}{[ 5, 6 ]} := zmat( auts[i] );
            Add( mats, ImmutableMatrix( GF( 7 ), m ) );
        od;
        G := Group( mats );
        Add( found, FS76_GroupInvariants( G, g -> g{[ 5, 6 ]}{[ 5, 6 ]} ) );
    od;
    # --- the groups N_G(S)/S
    A := AbelianGroup( IsPcGroup, [ 48, 48 ] );
    x := A.1; y := A.2;
    phi := GroupHomomorphismByImages( A, A, [ x, y ], [ x^7, y^7 ] );
    gam := GroupHomomorphismByImages( A, A, [ x, y ], [ x * y, y^-1 ] );
    AG := Group( phi, gam );
    if Size( AG ) <> 4 then Error( "<phi, gamma'> must have order 4" ); fi;
    X := SemidirectProduct( AG, A );
    emb := Embedding( X, 2 );
    T := Image( emb, A );
    T0 := Subgroup( X, List( [ x^3, y^3, x * y^-1 ], g -> Image( emb, g ) ) );
    if Index( T, T0 ) <> 3 or not IsNormal( X, T0 ) then Error( "T_0" ); fi;
    q := NaturalHomomorphismByNormalSubgroup( X, T0 );
    Q := Image( q );
    if IdGroup( Q ) <> IdGroup( DihedralGroup( 12 ) ) then Error( "Out(PSL_3(49)) must be dihedral of order 12" ); fi;
    cls := List( ConjugacyClassesSubgroups( Q ), Representative );
    # the action of X on Z(S) = GF(49) with the GF(7)-basis 1, zeta
    F49 := GF( 49 ); zeta := Z( 49 ); bas := Basis( F49, [ One( F49 ), zeta ] );
    lin := f -> List( [ One( F49 ), zeta ], v -> Coefficients( bas, f( v ) ) );
    e1 := Embedding( X, 1 );
    hom := GroupHomomorphismByImages( X, GL( 2, 7 ),
               [ Image( emb, x ), Image( emb, y ), Image( e1, phi ), Image( e1, gam ) ],
               [ lin( v -> zeta * v ), lin( v -> v ), lin( v -> v^7 ), lin( v -> -v ) ] );
    if hom = fail then Error( "the action of X on Z(S)" ); fi;
    xact := g -> ImagesRepresentative( hom, g );
    groups := []; names := [];
    d := Image( q, T );                                   # <d>
    for H in cls do
        Add( groups, FS76_GroupInvariants( PreImage( q, H ), xact ) );
        # a name for G = L.H: does H contain d; the image of H in Q/<d> = <phi, gamma'>
        sub := [];
        if IsSubset( H, d ) then Add( sub, "d" ); fi;
        k := Filtered( [ [ "phi", Image( q, Image( Embedding( X, 1 ), phi ) ) ], [ "gamma", Image( q, Image( Embedding( X, 1 ), gam ) ) ],
                         [ "gamma phi", Image( q, Image( Embedding( X, 1 ), gam * phi ) ) ] ],
                       z -> ForAny( AsList( d ), u -> z[2] * u in H ) );
        Append( sub, List( k, z -> z[1] ) );
        if Length( sub ) = 0 then Add( names, "PSL_3(49)" ); else Add( names, Concatenation( "PSL_3(49).<", JoinStringsWithSeparator( sub, ", " ), ">" ) ); fi;
    od;
    Print( Length( cls ), " classes of subgroups of Out(PSL_3(49)), ", Length( found ), " systems in the list\n" );
    ok := Length( Set( groups ) ) = Length( groups ) and SortedList( groups ) = SortedList( found );
    Print( "the invariants [ order, abelian invariants, |centre|, number of classes, class orders, elements with |C_Z(S)| = 1, 7, 49 ] of the ten groups N_G(S)/S are pairwise different: ",
           Length( Set( groups ) ) = Length( groups ), "\n" );
    Print( "the groups Out_F(S) of the systems of the list have the same invariants: ", SortedList( groups ) = SortedList( found ), "\n" );
    for i in [ 1 .. Length( found ) ] do
        pos := Position( groups, found[i] );
        if pos = fail then name := "?"; else name := names[pos]; fi;
        # the two classes of essential subgroups are fused iff G contains a graph automorphism
        graph := PositionSublist( name, "gamma" ) <> fail;
        fused := PositionSublist( L[i].desc, "[2 S-class(es)" ) <> fail;
        if graph <> fused then ok := false; fi;
        Print( "  system ", i, ": |Out_F(S)| = ", found[i][1], ", abelian invariants ", found[i][2], ", centre ", found[i][3], ", ", found[i][4], " classes, |C_Z(S)(g)| = 1, 7, 49 for ", found[i][6], " elements: ", name,
               "; essential subgroups fused: ", fused, "\n" );
    od;
    Print( "all ten systems are realised by the groups G with PSL_3(49) <= G <= Aut(PSL_3(49)): ", ok, "\n" );
    return ok;
end;
