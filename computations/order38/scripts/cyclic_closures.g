#############################################################################
##
##  cyclic_closures.g
##
##  Automizer candidates for an elementary abelian essential subgroup E with
##  Out_S(E) = <t> cyclic of order p (p = 3): the "t-closures" of GL(V),
##  V = E = F_q^n (q a power of p, usually q = p), i.e. the subgroups
##     K <= GL(V)  with  t in K,  K = <t^K>,  |K|_p = p,
##  one for each C_{GL(V)}(t)-conjugacy class.  Every subgroup H <= GL(V)
##  with Sylow p-subgroup <t> not normal in H (the condition for Out_F(E)
##  to have a strongly p-embedded subgroup when |Out_S(E)| = p) satisfies
##  H = K N_H(T) with K = <T^H> = O^{p'}(H) such a closure (Frattini
##  argument), so the closures together with the Borel data determine the
##  candidates for Aut_F(E).
##
##  Method (a recursive Aschbacher analysis, Parker's descent through the
##  maximal subgroups in the classes where it is cheap):
##   (A) reducible closures: K lies in the stabiliser P_W of a t-invariant
##       subspace W; since O_p(K) = 1, K meets O_p(P_W) trivially and is a
##       complement to O_p(P_W) in O_p(P_W) Kbar for a closure Kbar of the
##       image tbar of t in the Levi subgroup GL(W) x GL(V/W); the closures
##       of the Levi subgroup are fibre products (Goursat) of closures of
##       the factors, enumerated recursively, and the complements are found
##       by cohomology (ComplementClassesRepresentatives).
##   (B) irreducible closures: K lies in a maximal subgroup of SL(V) of one
##       of the Aschbacher classes C2 (imprimitive, with t permuting the
##       blocks), C3 (extension field), C4-C7, C8 (classical) or C9 (class
##       S); the classes C2, C3, C5, C8 are constructed directly, the
##       others are taken from the package ClassicalMaximals.  Inside a
##       small maximal subgroup the closures are read off the subgroup
##       lattice; inside the classical groups Sp(V), Omega(V) they are
##       found in the non-reducible maximal subgroups (ClassicalMaximals),
##       inside GL_{n/2}(q^2) by recursion over the extension field.
##
##  Everything is computed in a faithful permutation representation of
##  GL(n,q) on the non-zero vectors.
##
LoadPackage( "FusionSystems", false );
LoadPackage( "forms", false );
if not IsBound( RecogniseClassical ) then
    BindGlobal( "RecogniseClassical", function( arg ) Error( "the recog package is not available" ); end );
fi;
LoadPackage( "ClassicalMaximals", false );
BreakOnError := false;

CC := rec( p := 3, amb := rec(), cache := rec(), latcache := rec(), log := fail, latticeBound := 1200000,
           info := 1, incomplete := [], depth := 0 );

CC_Log := function( arg )
    local s;
    s := Concatenation( List( arg, x -> String( x ) ) );
    if CC.log <> fail then AppendTo( CC.log, ListWithIdenticalEntries( 2 * CC.depth, ' ' ), s, "\n" ); fi;
    if CC.info > 0 then Print( ListWithIdenticalEntries( 2 * CC.depth, ' ' ), s, "\n" ); fi;
end;

#############################################################################
##  ambient data for GL(n,q)
CC_Ambient := function( n, q )
    local key, F, G, vecs, iso, a;
    key := Concatenation( "a", String( n ), "_", String( q ) );
    if IsBound( CC.amb.( key ) ) then return CC.amb.( key ); fi;
    F := GF( q );
    G := GL( n, q );
    vecs := Filtered( Elements( F^n ), v -> not IsZero( v ) );
    vecs := List( vecs, v -> ImmutableVector( F, v ) );
    iso := ActionHomomorphism( G, vecs, OnRight );
    a := rec( n := n, q := q, F := F, G := G, iso := iso, Gp := Image( iso ), one := One( G ), vecs := vecs );
    a.Gp := Group( GeneratorsOfGroup( a.Gp ), () );
    SetSize( a.Gp, Size( G ) );
    # positions of the standard basis vectors (to read off the matrix of a permutation)
    a.basispos := List( [ 1 .. n ], i -> Position( vecs, ImmutableVector( F, IdentityMat( n, F )[i] ) ) );
    CC.amb.( key ) := a;
    return a;
end;

CC_Mat := function( a, x )
    # the matrix of the permutation x: row i is the image of the i-th basis vector
    return ImmutableMatrix( a.F, List( a.basispos, pos -> a.vecs[ pos^x ] ) );
end;
CC_Perm := function( a, m ) return ImageElm( a.iso, ImmutableMatrix( a.F, m ) ); end;
CC_PermGroup := function( a, mats )
    if Length( mats ) = 0 then return Group( () ); fi;
    return Group( List( mats, m -> CC_Perm( a, m ) ) );
end;
CC_MatGens := function( a, P ) return List( GeneratorsOfGroup( P ), x -> CC_Mat( a, x ) ); end;

# the Jordan type of a unipotent matrix as the sequence of ranks of (m-1)^i
CC_JordanType := function( m )
    local d, r, x;
    d := m - m^0;
    r := [];
    x := d;
    while not IsZero( x ) do Add( r, RankMat( x ) ); x := x * d; od;
    return r;
end;

# a matrix g with g^-1 x g = t (x, t conjugate matrices), or fail
CC_Conjugator := function( a, x, t )
    local M1, M2, X;
    if CC_JordanType( x ) <> CC_JordanType( t ) then return fail; fi;
    M1 := GModuleByMats( [ x ], a.F ); M2 := GModuleByMats( [ t ], a.F );
    X := MTX.IsomorphismModules( M1, M2 );
    if X = fail then return fail; fi;
    X := ImmutableMatrix( a.F, X );
    if X^-1 * x * X = t then return X; fi;
    if X * x * X^-1 = t then return X^-1; fi;
    Error( "CC_Conjugator: unexpected convention" );
end;

CC_PPart := function( m ) return FS_PPart( m, CC.p ); end;

CC_IsClosure := function( K, tp )
    return Size( NormalClosure( K, Group( tp ) ) ) = Size( K );
end;

# invariants of a subgroup K of a.Gp for the conjugacy test
CC_Invariant := function( a, K )
    local mats, M, cf;
    mats := CC_MatGens( a, K );
    if Length( mats ) = 0 then mats := [ a.one ]; fi;
    M := GModuleByMats( mats, a.F );
    cf := Collected( List( MTX.CompositionFactors( M ), c -> c.dimension ) );
    return [ Size( K ), Collected( List( Orbits( K, [ 1 .. Length( a.vecs ) ] ), Length ) ), cf,
             Collected( List( ConjugacyClasses( K ), c -> [ Order( Representative( c ) ), Size( c ) ] ) ) ];
end;

# add the subgroups of <new> to <list> (records rec( K, inv )) unless conjugate under C to a member
CC_AddNew := function( a, list, new, C )
    local K, inv, r, old;
    for K in new do
        inv := CC_Invariant( a, K );
        old := false;
        for r in list do
            if r.inv = inv and RepresentativeAction( C, r.K, K ) <> fail then old := true; break; fi;
        od;
        if not old then Add( list, rec( K := K, inv := inv ) ); fi;
    od;
end;

#############################################################################
##  the closures inside a small group X (subgroup lattice), containing the
##  element x of order p, up to C_Y(x) where Y >= X is the group in which
##  the fusion of the elements of order p with x is tested
CC_LatticeClosures := function( a, X, t, key )
    local tm, lat, cls, res, K, cc, z, g, Ks, r, data, e, iso;
    if Size( X ) mod CC.p <> 0 then return []; fi;
    tm := CC_Mat( a, t );
    # the subgroups K of X with |K|_p = p and their classes of elements of
    # order p do not depend on t: cache them under <key>
    if key <> fail and IsBound( CC.latcache.( key ) ) and CC.latcache.( key ).size = Size( X ) then
        data := CC.latcache.( key ).data;
    else
        if IsSolvableGroup( X ) then
            # the lattice algorithm for soluble groups (through a pc
            # presentation) is much faster than the cyclic extension method
            iso := IsomorphismPcGroup( X );
            r := CALL_WITH_CATCH( ConjugacyClassesSubgroups, [ Image( iso ) ] );
            if r[1] then
                cls := List( Filtered( List( r[2], Representative ), H -> CC_PPart( Size( H ) ) = CC.p ), H -> PreImage( iso, H ) );
            fi;
        else
            r := CALL_WITH_CATCH( LatticeByCyclicExtension, [ X, function( H ) return CC_PPart( Size( H ) ) <= CC.p; end ] );
            if r[1] then
                cls := Filtered( List( ConjugacyClassesSubgroups( r[2] ), Representative ), H -> CC_PPart( Size( H ) ) = CC.p );
            fi;
        fi;
        if not r[1] then
            CC_Log( "lattice of a group of order ", Size( X ), " failed: ", r[2] );
            Add( CC.incomplete, Concatenation( "lattice of order ", String( Size( X ) ) ) );
            return [];
        fi;
        data := [];
        for K in cls do
            for cc in ConjugacyClasses( K ) do
                z := Representative( cc );
                if Order( z ) <> CC.p then continue; fi;
                Add( data, [ K, z, CC_Mat( a, z ) ] );
            od;
        od;
        if key <> fail then CC.latcache.( key ) := rec( size := Size( X ), data := data ); fi;
    fi;
    res := [];
    for e in data do
        # fusion with t in GL(V): module isomorphism (cheap)
        g := CC_Conjugator( a, e[3], tm );
        if g = fail then continue; fi;
        Ks := e[1]^CC_Perm( a, g );
        if CC_IsClosure( Ks, t ) then Add( res, Ks ); fi;
    od;
    return res;
end;

# the same by Parker's descent through the maximal subgroups computed by GAP
# (fallback for groups too large for the lattice); X = <x^X>
CC_DescentClosures := function( a, X, t, C )
    local res, r, maxes, m, cc, z, g, m2, Z, Z2, seen, tm, inv;
    if Size( X ) <= CC.latticeBound or ( IsSolvableGroup( X ) and Size( X ) <= 4 * CC.latticeBound ) then
        return CC_LatticeClosures( a, X, t, fail );
    fi;
    res := [];
    if t in X and CC_PPart( Size( X ) ) = CC.p and CC_IsClosure( X, t ) then Add( res, X ); fi;
    r := CALL_WITH_CATCH( MaximalSubgroupClassReps, [ X ] );
    if not r[1] then
        CC_Log( "maximal subgroups of a group of order ", Size( X ), " failed" );
        Add( CC.incomplete, Concatenation( "maximal subgroups of order ", String( Size( X ) ) ) );
        return res;
    fi;
    maxes := r[2];
    tm := CC_Mat( a, t );
    seen := [];
    for m in maxes do
        if Size( m ) mod CC.p <> 0 then continue; fi;
        for cc in ConjugacyClasses( m ) do
            z := Representative( cc );
            if Order( z ) <> CC.p then continue; fi;
            g := CC_Conjugator( a, CC_Mat( a, z ), tm );
            if g = fail then continue; fi;
            m2 := m^CC_Perm( a, g );          # a GL-conjugate of m containing t
            Z := NormalClosure( m2, Group( t ) ); Z2 := NormalClosure( Z, Group( t ) );
            while Size( Z2 ) < Size( Z ) do Z := Z2; Z2 := NormalClosure( Z, Group( t ) ); od;
            inv := [ Size( Z ), Collected( List( Orbits( Z, [ 1 .. Length( a.vecs ) ] ), Length ) ) ];
            if ForAny( seen, W -> W.inv = inv and RepresentativeAction( C, W.Z, Z ) <> fail ) then continue; fi;
            Add( seen, rec( Z := Z, inv := inv ) );
            Append( res, CC_DescentClosures( a, Z, t, C ) );
        od;
    od;
    return res;
end;

# closures inside the subgroup X (a maximal subgroup or a node) relative to Y
CC_ClosuresInSubgroup := function( a, X, t, C, key )
    if Size( X ) <= CC.latticeBound or ( IsSolvableGroup( X ) and Size( X ) <= 4 * CC.latticeBound ) then
        return CC_LatticeClosures( a, X, t, key );
    fi;
    return CC_DescentClosures( a, X, t, C );
end;

#############################################################################
##  extension fields: the F_q-matrix of multiplication by a in F_{q^r}, the
##  blow-up of matrices over F_{q^r} and its inverse
CC_FieldData := function( q, r )
    local key, F, E, w, basis, mult, Fr, d;
    key := Concatenation( "f", String( q ), "_", String( r ) );
    if IsBound( CC.cache.( key ) ) then return CC.cache.( key ); fi;
    F := GF( q ); E := GF( q^r ); w := Z( q^r );
    basis := Basis( AsVectorSpace( F, E ), List( [ 0 .. r - 1 ], i -> w^i ) );
    mult := a -> ImmutableMatrix( F, List( [ 0 .. r - 1 ], i -> Coefficients( basis, w^i * a ) ) );
    Fr := ImmutableMatrix( F, List( [ 0 .. r - 1 ], i -> Coefficients( basis, ( w^i )^q ) ) );
    d := rec( q := q, r := r, F := F, E := E, w := w, basis := basis, mult := mult, Fr := Fr );
    CC.cache.( key ) := d;
    return d;
end;

CC_BlowUp := function( d, A )
    local m, r, B, i, j, blk, k, l;
    m := Length( A ); r := d.r;
    B := NullMat( m * r, m * r, d.F );
    for i in [ 1 .. m ] do for j in [ 1 .. m ] do
        blk := d.mult( A[i][j] );
        for k in [ 1 .. r ] do for l in [ 1 .. r ] do B[ (i-1)*r + k ][ (j-1)*r + l ] := blk[k][l]; od; od;
    od; od;
    return ImmutableMatrix( d.F, B );
end;

CC_BlowDown := function( d, B )
    local m, r, A, i, j, k;
    r := d.r; m := Length( B ) / r;
    A := NullMat( m, m, d.E );
    for i in [ 1 .. m ] do for j in [ 1 .. m ] do
        A[i][j] := Sum( [ 1 .. r ], k -> B[ (i-1)*r + 1 ][ (j-1)*r + k ] * d.w^( k - 1 ) );
    od; od;
    return ImmutableMatrix( d.E, A );
end;

# the Frobenius of F_{q^r}^m as an F_q-matrix on F_q^{rm}
CC_FrobeniusMatrix := function( d, m )
    local B, i, k, l;
    B := NullMat( m * d.r, m * d.r, d.F );
    for i in [ 1 .. m ] do for k in [ 1 .. d.r ] do for l in [ 1 .. d.r ] do
        B[ (i-1)*d.r + k ][ (i-1)*d.r + l ] := d.Fr[k][l];
    od; od; od;
    return ImmutableMatrix( d.F, B );
end;

#############################################################################
##  block matrices
CC_BlockDiag := function( F, A, B )
    local n, m, r, i, j;
    n := Length( A ); m := Length( B );
    r := NullMat( n + m, n + m, F );
    for i in [ 1 .. n ] do for j in [ 1 .. n ] do r[i][j] := A[i][j]; od; od;
    for i in [ 1 .. m ] do for j in [ 1 .. m ] do r[n+i][n+j] := B[i][j]; od; od;
    return ImmutableMatrix( F, r );
end;

# the canonical unipotent matrix with Jordan blocks of the given sizes
CC_JordanMatrix := function( F, sizes )
    local n, m, pos, s, i;
    n := Sum( sizes );
    m := IdentityMat( n, F );
    pos := 0;
    for s in sizes do
        for i in [ 1 .. s - 1 ] do m[ pos + i ][ pos + i + 1 ] := One( F ); od;
        pos := pos + s;
    od;
    return ImmutableMatrix( F, m );
end;

# all partitions of n into parts <= p (the Jordan types of elements of order p)
CC_UnipotentTypes := function( n )
    return Filtered( Partitions( n ), l -> Maximum( l ) <= CC.p and Maximum( l ) > 1 );
end;

#############################################################################
##  the main recursion
DeclareGlobalFunction( "CC_ClosuresGL" );
DeclareGlobalFunction( "CC_ClosuresGLCore" );

# all t-invariant proper non-zero subspaces, as canonical (triangulised) bases
CC_InvariantSubspaces := function( a, t )
    local M, bases, res, b;
    M := GModuleByMats( [ t ], a.F );
    bases := MTX.BasesSubmodules( M );
    res := [];
    for b in bases do
        if Length( b ) = 0 or Length( b ) = a.n then continue; fi;
        b := List( b, ShallowCopy );
        TriangulizeMat( b );
        Add( res, ImmutableMatrix( a.F, b ) );
    od;
    return Set( res );
end;

#############################################################################
##  closures of the Levi subgroup GL(k1,q) x GL(k2,q) containing
##  diag(t1,t2) (t1, t2 not both trivial), as lists of block diagonal
##  matrix generators, up to C(t1) x C(t2)
CC_ProductClosures := function( q, k1, k2, t1, t2 )
    local F, res, L1, L2, a1, a2, C1, C2, K1, K2, K1p, K2p, N1s, N2s, N1, N2, nat1, nat2, Q1, Q2, th0, tb1, tb2, s,
          Aut1, al, St, A1, A2, gensK1, gensK2, induced, dcs, d, th, gens, g, img, lift, t1p, t2p, Kbar, n, K1gens, K2gens;
    F := GF( q );
    n := k1 + k2;
    res := [];
    if IsOne( t1 ) then
        for K2 in CC_ClosuresGL( k2, q, t2 ) do
            Add( res, List( K2, m -> CC_BlockDiag( F, IdentityMat( k1, F ), m ) ) );
        od;
        return res;
    fi;
    if IsOne( t2 ) then
        for K1 in CC_ClosuresGL( k1, q, t1 ) do
            Add( res, List( K1, m -> CC_BlockDiag( F, m, IdentityMat( k2, F ) ) ) );
        od;
        return res;
    fi;
    L1 := CC_ClosuresGL( k1, q, t1 ); L2 := CC_ClosuresGL( k2, q, t2 );
    a1 := CC_Ambient( k1, q ); a2 := CC_Ambient( k2, q );
    t1p := CC_Perm( a1, t1 ); t2p := CC_Perm( a2, t2 );
    C1 := Centralizer( a1.Gp, t1p ); C2 := Centralizer( a2.Gp, t2p );
    # the automorphisms of Q = K/N induced by the elements of the normaliser NC of K and N in C
    induced := function( Q, nat, K, gensK, NC )
        local auts, c;
        auts := [];
        for c in GeneratorsOfGroup( NC ) do
            Add( auts, GroupHomomorphismByImagesNC( Q, Q, List( gensK, g -> ImageElm( nat, g ) ), List( gensK, g -> ImageElm( nat, g^c ) ) ) );
        od;
        return auts;
    end;
    for K1gens in L1 do
        K1p := CC_PermGroup( a1, K1gens );
        gensK1 := GeneratorsOfGroup( K1p );
        N1s := Filtered( NormalSubgroups( K1p ), N -> Size( N ) mod CC.p <> 0 );
        for K2gens in L2 do
            K2p := CC_PermGroup( a2, K2gens );
            gensK2 := GeneratorsOfGroup( K2p );
            N2s := Filtered( NormalSubgroups( K2p ), N -> Size( N ) mod CC.p <> 0 );
            for N1 in N1s do
                for N2 in N2s do
                    if Size( K1p ) / Size( N1 ) <> Size( K2p ) / Size( N2 ) then continue; fi;
                    nat1 := NaturalHomomorphismByNormalSubgroup( K1p, N1 ); Q1 := Image( nat1 );
                    nat2 := NaturalHomomorphismByNormalSubgroup( K2p, N2 ); Q2 := Image( nat2 );
                    th0 := IsomorphismGroups( Q1, Q2 );
                    if th0 = fail then continue; fi;
                    tb1 := ImageElm( nat1, t1p ); tb2 := ImageElm( nat2, t2p );
                    s := PreImagesRepresentative( th0, tb2 );
                    Aut1 := AutomorphismGroup( Q1 );
                    al := RepresentativeAction( Aut1, tb1, s );
                    if al = fail then continue; fi;
                    th0 := al * th0;      # now th0( tb1 ) = tb2
                    St := Stabilizer( Aut1, tb1 );
                    A1 := Subgroup( Aut1, induced( Q1, nat1, K1p, gensK1, Normalizer( Normalizer( C1, K1p ), N1 ) ) );
                    A2 := induced( Q2, nat2, K2p, gensK2, Normalizer( Normalizer( C2, K2p ), N2 ) );
                    A2 := Subgroup( Aut1, List( A2, b -> th0 * b * InverseGeneralMapping( th0 ) ) );
                    dcs := DoubleCosetRepsAndSizes( St, A2, A1 );
                    for d in dcs do
                        th := d[1] * th0;
                        gens := [];
                        for g in GeneratorsOfGroup( N1 ) do Add( gens, CC_BlockDiag( F, CC_Mat( a1, g ), IdentityMat( k2, F ) ) ); od;
                        for g in GeneratorsOfGroup( N2 ) do Add( gens, CC_BlockDiag( F, IdentityMat( k1, F ), CC_Mat( a2, g ) ) ); od;
                        for g in gensK1 do
                            img := ImageElm( th, ImageElm( nat1, g ) );
                            lift := PreImagesRepresentative( nat2, img );
                            Add( gens, CC_BlockDiag( F, CC_Mat( a1, g ), CC_Mat( a2, lift ) ) );
                        od;
                        Add( res, gens );
                    od;
                od;
            od;
        od;
    od;
    return res;
end;

#############################################################################
##  closures inside the stabiliser of the t-invariant subspace W (A)
CC_ParabolicClosures := function( a, t, W, tp, C )
    local n, k, F, comp, P, Pinv, tn, t1, t2, prods, Omats, i, j, E, Op, tbar, tbarp, CL, A, orbit, Oorbs, reps, aj, res,
          Kbargens, Kbarp, OK, comps, nat, img, Kc, rm, tc, x, K, a1, a2, c, mats, Tp;
    n := a.n; k := Length( W ); F := a.F;
    comp := BaseSteinitzVectors( IdentityMat( n, F ), W ).factorspace;
    P := ImmutableMatrix( F, Concatenation( List( W, ShallowCopy ), List( comp, ShallowCopy ) ) );
    Pinv := P^-1;
    tn := P * t * Pinv;
    t1 := ImmutableMatrix( F, tn{[ 1 .. k ]}{[ 1 .. k ]} );
    t2 := ImmutableMatrix( F, tn{[ k + 1 .. n ]}{[ k + 1 .. n ]} );
    if IsOne( t1 ) and IsOne( t2 ) then return []; fi;
    prods := CC_ProductClosures( a.q, k, n - k, t1, t2 );
    # O_p(P_W) (old basis)
    Omats := [];
    for i in [ 1 .. n - k ] do for j in [ 1 .. k ] do
        E := IdentityMat( n, F ); E[ k + i ][ j ] := One( F );
        Add( Omats, Pinv * ImmutableMatrix( F, E ) * P );
    od; od;
    Op := CC_PermGroup( a, Omats );
    tbar := Pinv * CC_BlockDiag( F, t1, t2 ) * P;
    tbarp := CC_Perm( a, tbar );
    Tp := Group( tp );
    # C_L(tbar) = C(t1) x C(t2) embedded (old basis)
    a1 := CC_Ambient( k, a.q ); a2 := CC_Ambient( n - k, a.q );
    mats := [];
    for c in GeneratorsOfGroup( Centralizer( a1.Gp, CC_Perm( a1, t1 ) ) ) do
        Add( mats, Pinv * CC_BlockDiag( F, CC_Mat( a1, c ), IdentityMat( n - k, F ) ) * P );
    od;
    for c in GeneratorsOfGroup( Centralizer( a2.Gp, CC_Perm( a2, t2 ) ) ) do
        Add( mats, Pinv * CC_BlockDiag( F, IdentityMat( k, F ), CC_Mat( a2, c ) ) * P );
    od;
    CL := CC_PermGroup( a, mats );
    A := ClosureGroup( CL, Op );
    orbit := Orbit( A, tp, OnPoints );
    Oorbs := Orbits( Op, orbit, OnPoints );
    reps := List( Oorbs, o -> o[1] );
    aj := List( reps, r -> RepresentativeAction( A, tp, r ) );
    res := [];
    for Kbargens in prods do
        Kbarp := CC_PermGroup( a, List( Kbargens, m -> Pinv * m * P ) );
        if not tbarp in Kbarp then Error( "tbar not in Kbar" ); fi;
        OK := ClosureGroup( Op, Kbarp );
        comps := ComplementClassesRepresentatives( OK, Op );
        nat := NaturalHomomorphismByNormalSubgroup( OK, Op );
        img := ImageElm( nat, tbarp );
        for Kc in comps do
            rm := RestrictedMapping( nat, Kc );
            tc := PreImagesRepresentative( rm, img );
            for j in [ 1 .. Length( reps ) ] do
                x := RepresentativeAction( Op, tc, reps[j] );
                if x = fail then continue; fi;
                K := ( Kc^x )^( aj[j]^-1 );
                if not tp in K then Error( "t not in the lifted closure" ); fi;
                if CC_PPart( Size( K ) ) = CC.p and CC_IsClosure( K, tp ) then Add( res, K ); fi;
            od;
        od;
    od;
    return res;
end;

#############################################################################
##  the irreducible closures (B): inside the maximal subgroups of SL(V) of
##  the classes C2-C9

# closures of t inside the conjugates of M (a subgroup of a.Gp), found by
# the lattice or the descent inside M
CC_ClosuresInMaxSmall := function( a, Mp, t, name, C )
    local res;
    res := CC_ClosuresInSubgroup( a, Mp, t, C, Concatenation( "L", String( a.n ), "_", String( a.q ), "_", name, "_", String( Size( Mp ) ) ) );
    CC_Log( name, ": ", Length( res ), " closures" );
    return res;
end;

# the imprimitive groups GL(k,q) wr Sym(m) with m >= 3 blocks (as matrix groups)
CC_ImprimitiveGroups := function( a )
    local res, k, m, gens, g, E, i, perm, mat, F, n;
    n := a.n; F := a.F;
    res := [];
    for k in DivisorsInt( n ) do
        m := n / k;
        if m < 3 then continue; fi;
        gens := [];
        for g in GeneratorsOfGroup( GL( k, a.q ) ) do
            E := IdentityMat( n, F );
            E{[ 1 .. k ]}{[ 1 .. k ]} := g;
            Add( gens, ImmutableMatrix( F, E ) );
        od;
        for perm in GeneratorsOfGroup( SymmetricGroup( m ) ) do
            mat := NullMat( n, n, F );
            for i in [ 1 .. n ] do
                mat[i][ ( ( QuoInt( i - 1, k ) + 1 )^perm - 1 ) * k + ( ( i - 1 ) mod k ) + 1 ] := One( F );
            od;
            Add( gens, ImmutableMatrix( F, mat ) );
        od;
        Add( res, rec( name := Concatenation( "GL(", String( k ), ",", String( a.q ), ") wr S", String( m ) ), grp := Group( gens ) ) );
    od;
    return res;
end;

# the extension field groups GammaL(n/r, q^r) for primes r | n (as matrix groups)
CC_ExtensionFieldGroups := function( a )
    local res, r, m, d, gens, g;
    res := [];
    for r in Filtered( DivisorsInt( a.n ), IsPrimeInt ) do
        m := a.n / r;
        d := CC_FieldData( a.q, r );
        gens := List( GeneratorsOfGroup( GL( m, a.q^r ) ), g -> CC_BlowUp( d, g ) );
        Add( gens, CC_FrobeniusMatrix( d, m ) );
        Add( res, rec( name := Concatenation( "GammaL(", String( m ), ",", String( a.q^r ), ")" ), grp := Group( gens ), r := r, m := m, d := d ) );
    od;
    return res;
end;

# the classical groups: [ type, standard group ] for the lattice/recursion
CC_ClassicalGroups := function( a )
    local res, n, q, q0;
    n := a.n; q := a.q;
    res := [];
    if IsEvenInt( n ) then
        Add( res, rec( name := "Sp", type := "S", grp := Sp( n, q ), node := Sp( n, q ) ) );
        Add( res, rec( name := "Omega+", type := "O+", grp := SO( 1, n, q ), node := Omega( 1, n, q ) ) );
        Add( res, rec( name := "Omega-", type := "O-", grp := SO( -1, n, q ), node := Omega( -1, n, q ) ) );
    elif n >= 3 then
        Add( res, rec( name := "Omega", type := "O", grp := SO( 0, n, q ), node := Omega( 0, n, q ) ) );
    fi;
    if IsEvenInt( DegreeOverPrimeField( GF( q ) ) ) then
        q0 := RootInt( q, 2 );
        Add( res, rec( name := "SU", type := "U", grp := GU( n, q0 ), node := SU( n, q0 ) ) );
    fi;
    return res;
end;

# the subfield groups GL(n, q0) for q = q0^r
CC_SubfieldGroups := function( a )
    local res, e, r, q0;
    res := [];
    e := DegreeOverPrimeField( GF( a.q ) );
    for r in Filtered( DivisorsInt( e ), IsPrimeInt ) do
        q0 := RootInt( a.q, r );
        Add( res, rec( name := Concatenation( "GL(", String( a.n ), ",", String( q0 ), ")" ), grp := GL( a.n, q0 ) ) );
    od;
    return res;
end;

# closures inside the classical group (type, standard copy): the non-reducible
# maximal subgroups from ClassicalMaximals
CC_ClassicalClosures := function( a, cg, t, C )
    local Np, res, r, c, m, mp, Ks, i;
    Np := CC_PermGroup( a, GeneratorsOfGroup( cg.node ) );
    SetSize( Np, Size( cg.node ) );
    if Size( Np ) <= CC.latticeBound then
        return CC_ClosuresInMaxSmall( a, Np, t, cg.name, C );
    fi;
    # the non-reducible maximal subgroups of the classical group (the
    # reducible closures are found in the parabolic branch)
    res := [];
    for c in [ 2 .. 9 ] do
        r := CALL_WITH_CATCH( ClassicalMaximalsGeneric, [ cg.type, a.n, a.q, [ c ] ] );
        if not r[1] then
            CC_Log( cg.name, ": ClassicalMaximals failed for class ", c );
            Add( CC.incomplete, Concatenation( cg.name, " class ", String( c ) ) );
            continue;
        fi;
        for i in [ 1 .. Length( r[2] ) ] do
            m := r[2][i];
            if not IsSubset( cg.node, m ) then m := Intersection( m, cg.node ); fi;
            mp := CC_PermGroup( a, GeneratorsOfGroup( m ) );
            if Size( mp ) mod CC.p <> 0 then continue; fi;
            Ks := CC_ClosuresInSubgroup( a, mp, t, C, Concatenation( "L", String( a.n ), "_", String( a.q ), "_", cg.name, "_C", String( c ), "_", String( i ) ) );
            CC_Log( cg.name, ", maximal subgroup of class C", c, " of order ", Size( mp ), ": ", Length( Ks ), " closures" );
            Append( res, Ks );
        od;
    od;
    return res;
end;

InstallGlobalFunction( CC_ClosuresGLCore, function( a, t, irreducibleOnly )
    local tp, Tp, C, res, subs, Cmat, orbs, W, M, r, c, pair, x, Ks, name, cg, eg, d, xq, types, lam, xE, Kq, Kqgens, g, K, Np, mp, L, i;
    tp := CC_Perm( a, t ); Tp := Group( tp );
    CC_Log( "GL(", a.n, ",", a.q, "), t of type ", CC_JordanType( t ), irreducibleOnly );
    CC.depth := CC.depth + 1;
    C := Centralizer( a.Gp, tp );
    res := [];
    CC_AddNew( a, res, [ Tp ], C );
    if a.n = 1 then CC.depth := CC.depth - 1; return res; fi;
    if Size( a.Gp ) <= CC.latticeBound then
        # the whole group is small: subgroup lattice
        CC_AddNew( a, res, CC_LatticeClosures( a, a.Gp, tp, Concatenation( "GL", String( a.n ), "_", String( a.q ) ) ), C );
        CC.depth := CC.depth - 1;
        CC_Log( "GL(", a.n, ",", a.q, "), type ", CC_JordanType( t ), ": ", Length( res ), " closures (lattice), orders ", Collected( List( res, r -> Size( r.K ) ) ) );
        return res;
    fi;
    # (A) reducible closures
    if not irreducibleOnly then
        subs := CC_InvariantSubspaces( a, t );
        Cmat := Group( List( GeneratorsOfGroup( C ), c -> CC_Mat( a, c ) ), a.one );
        orbs := Orbits( Cmat, subs, OnSubspacesByCanonicalBasis );
        CC_Log( Length( subs ), " invariant subspaces in ", Length( orbs ), " orbits" );
        for W in List( orbs, o -> o[1] ) do
            Ks := CC_ParabolicClosures( a, t, W, tp, C );
            CC_Log( "subspace of dimension ", Length( W ), ": ", Length( Ks ), " closures" );
            CC_AddNew( a, res, Ks, C );
        od;
    fi;
    # (B) irreducible closures
    # C2: imprimitive, t permuting the blocks (m >= 3 blocks)
    for eg in CC_ImprimitiveGroups( a ) do
        mp := CC_PermGroup( a, GeneratorsOfGroup( eg.grp ) );
        CC_AddNew( a, res, CC_ClosuresInMaxSmall( a, mp, tp, eg.name, C ), C );
    od;
    # C3: extension fields
    for eg in CC_ExtensionFieldGroups( a ) do
        mp := CC_PermGroup( a, GeneratorsOfGroup( eg.grp ) );
        if Size( mp ) <= CC.latticeBound or eg.r = CC.p then
            CC_AddNew( a, res, CC_ClosuresInMaxSmall( a, mp, tp, eg.name, C ), C );
        else
            # elements of order p lie in GL(m, q^r); their classes are the Jordan types over F_{q^r}
            d := eg.d;
            Ks := [];
            for lam in CC_UnipotentTypes( eg.m ) do
                xE := CC_JordanMatrix( d.E, lam );
                x := CC_BlowUp( d, xE );
                g := CC_Conjugator( a, x, t );
                if g = fail then continue; fi;
                for Kqgens in CC_ClosuresGL( eg.m, a.q^eg.r, xE, true ) do
                    K := CC_PermGroup( a, List( Kqgens, m -> CC_BlowUp( d, m ) ) )^CC_Perm( a, g );
                    Add( Ks, K );
                od;
            od;
            CC_Log( eg.name, ": ", Length( Ks ), " closures (recursion over the extension field)" );
            CC_AddNew( a, res, Ks, C );
        fi;
    od;
    # C5: subfields
    for eg in CC_SubfieldGroups( a ) do
        mp := CC_PermGroup( a, GeneratorsOfGroup( eg.grp ) );
        CC_AddNew( a, res, CC_ClosuresInMaxSmall( a, mp, tp, eg.name, C ), C );
    od;
    # C8: classical groups
    for cg in CC_ClassicalGroups( a ) do
        CC_AddNew( a, res, CC_ClassicalClosures( a, cg, tp, C ), C );
    od;
    # C4, C6, C7, C9 from ClassicalMaximals
    for c in [ 4, 6, 7, 9 ] do
        r := CALL_WITH_CATCH( ClassicalMaximalsGeneric, [ "L", a.n, a.q, [ c ] ] );
        if not r[1] then
            CC_Log( "ClassicalMaximals failed for SL(", a.n, ",", a.q, ") class ", c );
            Add( CC.incomplete, Concatenation( "SL(", String( a.n ), ",", String( a.q ), ") class ", String( c ) ) );
            continue;
        fi;
        L := [];
        for i in [ 1 .. Length( r[2] ) ] do
            M := r[2][i];
            # skip GL-conjugate copies
            mp := CC_PermGroup( a, GeneratorsOfGroup( M ) );
            if ForAny( L, X -> Size( X ) = Size( mp ) and RepresentativeAction( a.Gp, X, mp ) <> fail ) then continue; fi;
            Add( L, mp );
            CC_AddNew( a, res, CC_ClosuresInMaxSmall( a, mp, tp, Concatenation( "class C", String( c ), " no. ", String( i ), " of order ", String( Size( mp ) ) ), C ), C );
        od;
    od;
    CC.depth := CC.depth - 1;
    CC_Log( "GL(", a.n, ",", a.q, "), type ", CC_JordanType( t ), ": ", Length( res ), " closures, orders ", Collected( List( res, r -> Size( r.K ) ) ) );
    return res;
end );

# the closures of t in GL(n,q) as lists of matrix generators (cached by type)
InstallGlobalFunction( CC_ClosuresGL, function( arg )
    local n, q, t, irr, key, a, type, entry, t0, res, g, F;
    n := arg[1]; q := arg[2]; t := arg[3];
    irr := Length( arg ) > 3 and arg[4];
    F := GF( q );
    t := ImmutableMatrix( F, t );
    if IsOne( t ) then return [ [ ] ]; fi;
    a := CC_Ambient( n, q );
    type := CC_JordanType( t );
    key := Concatenation( "c", String( n ), "_", String( q ), "_", String( type ), "_", String( irr ) );
    if not IsBound( CC.cache.( key ) ) then
        res := CC_ClosuresGLCore( a, t, irr );
        CC.cache.( key ) := rec( t0 := t, gens := List( res, r -> CC_MatGens( a, r.K ) ), perm := List( res, r -> r.K ) );
    fi;
    entry := CC.cache.( key );
    if entry.t0 = t then return entry.gens; fi;
    g := CC_Conjugator( a, entry.t0, t );
    return List( entry.gens, l -> List( l, m -> g^-1 * m * g ) );
end );

#############################################################################
##  the candidates H = K M (all subgroups with Sylow p-subgroup T not normal)
##  from the closures, one per N(T)-class, for the small cases (comparison
##  with the tables)
CC_CandidatesFromClosures := function( n, q, t )
    local a, tp, Tp, NT, res, Kgens, K, R0, nat, Rbar, lat, Qs, Q, H, found, inv;
    a := CC_Ambient( n, q );
    t := ImmutableMatrix( GF( q ), t );
    tp := CC_Perm( a, t ); Tp := Group( tp );
    NT := Normalizer( a.Gp, Tp );
    res := [];
    for Kgens in CC_ClosuresGL( n, q, t ) do
        K := CC_PermGroup( a, Kgens );
        if Size( K ) = CC.p then continue; fi;
        R0 := Normalizer( NT, K );
        # H = K Q, Q a p'-subgroup of R0 (up to R0-conjugacy)
        lat := LatticeByCyclicExtension( R0, function( U ) return Size( U ) mod CC.p <> 0; end );
        Qs := List( ConjugacyClassesSubgroups( lat ), Representative );
        for Q in Qs do
            H := ClosureGroup( K, Q );
            if CC_PPart( Size( H ) ) <> CC.p then continue; fi;
            found := false;
            for inv in res do
                if Size( inv ) = Size( H ) and RepresentativeAction( NT, inv, H ) <> fail then found := true; break; fi;
            od;
            if not found then Add( res, H ); fi;
        od;
    od;
    return res;
end;

CC_Report := function( a, Ks )
    local K;
    for K in Ks do
        Print( "   |K| = ", Size( K ), " ", StructureDescription( K ), "  N_K(T)... module: ",
               Collected( List( MTX.CompositionFactors( GModuleByMats( CC_MatGens( a, K ), a.F ) ), c -> c.dimension ) ), "\n" );
    od;
end;
