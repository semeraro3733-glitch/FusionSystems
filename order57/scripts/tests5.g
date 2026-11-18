#############################################################################
##
##  tests5.g      Additions to Stage 1a (../order76/scripts/reduce.g) for
##                the groups of order 5^7: FS76_FullTest is replaced by a
##                version with two more tests, both made before Aut(E) is
##                computed (which takes about half of the time of Stage 1a).
##
##  (N1) Candidates E which are not elementary abelian, with T = Out_S(E)
##  of order 25.  For an essential subgroup E the group Out_F(E) acts
##  faithfully on V = E/Phi(E) (the kernel of Aut(E) -> GL(V) is a 5-group
##  and O_5(Out_F(E)) = 1), its image H has the image of T as a Sylow
##  5-subgroup and a strongly 5-embedded subgroup, and |V| >= |T|^2 = 5^4.
##  Suppose that |E| = 5^5 (in a group S of order 5^7 this is forced), so
##  dim V = 4 and |Phi(E)| = 5.  By the Proposition of noncyclic_tables.g
##  the image of T is conjugate to the subgroup T of a row of the table of
##  GL_4(5), and H contains a subgroup Y isomorphic to SL_2(25) or L_2(25)
##  which is irreducible on V.  Then E is extraspecial of exponent 5:
##   - E is not abelian: otherwise E = C_25 x C_5^3 and Omega_1(E)/Phi(E)
##     is an invariant subspace of dimension 3;
##   - so E' = Phi(E) has order 5, the commutator defines an alternating
##     form on V, invariant under the perfect group Y, whose radical
##     Z(E)/Phi(E) is a proper Y-invariant subspace: Z(E) = Phi(E), E is
##     extraspecial;
##   - if E had exponent 25 then Omega_1(E) would have index 5 in E.
##  Moreover the image M of Aut(E) in GL(V) is irreducible and its order is
##  divisible by |L_2(25)| = 7800.
##
##  (N2) A finer chain of characteristic subgroups.  If an element of
##  N_S(E) \ E centralises all factors of a chain of characteristic
##  subgroups of E then Aut_S(E) meets O_5(Aut(E)) outside Inn(E), which is
##  the condition tested exactly by FS76_RadicalTestGL after the
##  computation of Aut(E).  FS76_FullTest tests it before with the chain
##  from FS76_CharList; here it is tested once more with a larger family of
##  characteristic subgroups (FS57_CharListRich).  This does not change the
##  result of Stage 1a, only the time: in a sample it rejects four of five
##  subgroups which reach this point.
##
##  (N3) Automorphisms of N_S(E).  Let E be essential in a saturated fusion
##  system F on S, T = Out_S(E), A = Out_F(E), K = O^{5'}(A) = <T^A>, and
##  let x be a 5'-element of Aut_F(E) whose image in A normalizes T.  Then x
##  normalizes Aut_S(E), so N_x = N_S(E), and as E is fully normalized (hence
##  receptive) x extends to an F-automorphism phi of N_S(E) (phi(E) = E
##  gives phi(N_S(E)) = N_S(E)); the order of phi is a multiple of that of
##  x.  More precisely, a 2-subgroup Q of N_{Out_F(E)}(T) is the isomorphic
##  image of a 2-subgroup X of Aut_F(E), the extensions of the elements of X
##  form a group R of F-automorphisms of N_S(E) which maps onto X with a
##  kernel of 5-power order (a 5'-automorphism of N_S(E) which is trivial on
##  the centric subgroup E is trivial), and a Sylow 2-subgroup of R is
##  isomorphic to Q.  So |Aut(N_S(E))| is divisible by |Q| (and by the order
##  of every 5'-element of N_{Out_F(E)}(T)):
##   - T of order 25: K contains SL_2(25) or L_2(25), whose torus N_K(T)/T
##     is cyclic of order 24 or 12 (the elements of T have Jordan type
##     (2,2) on [V,K] in the first case and (3,1) in the second), so 24,
##     respectively 12, divides |Aut(N_S(E))|;
##   - T of order 5 and V = E/Phi(E) of dimension r: K acts on V as a
##     t-closure of GL_r(5) different from T, t the image of a generator of
##     T; |Aut(N_S(E))| is divisible by the smallest 2-part of |N_K(T)| over
##     the closures K of the Jordan type of t (read off the tables
##     gl<r>_c5_table.g: 4 for the types (2,1^k), (2,2), (2,2,1), (3,2),
##     whose only closure is SL_2(5), and 2 for the other types with
##     r <= 5 except (5), where there are closures with N_K(T) = T).
##  For E normal in S this is a condition on Aut(S).  The test is applied
##  before Aut(E) is computed.
##
FS57_CharListRich := function( X )
    local p, L, add, U, round, n, i, j, q, cnt, Q, Zq;
    p := FS76_P; n := Size( X );
    L := [];
    add := function( Y ) if Size( Y ) > 1 and Size( Y ) < n and not Y in L then Add( L, Y ); fi; end;
    for U in FS76_CharList( X ) do add( U ); od;
    add( Omega( X, p ) ); add( Agemo( X, p ) );
    for U in LowerCentralSeriesOfGroup( X ) do add( U ); od;
    for U in UpperCentralSeriesOfGroup( X ) do add( U ); od;
    for round in [ 1 .. 2 ] do
        for U in ShallowCopy( L ) do
            add( Centralizer( X, U ) ); add( Omega( U, p ) ); add( Agemo( U, p ) ); add( Center( U ) ); add( CommutatorSubgroup( U, X ) );
            add( FrattiniSubgroup( U ) ); add( DerivedSubgroup( U ) );
            # the preimages of Z(X/U) and Omega_1(Z(X/U))
            q := NaturalHomomorphismByNormalSubgroup( X, U );
            Zq := Center( Image( q ) );
            add( PreImage( q, Zq ) );
            add( PreImage( q, Omega( Zq, p ) ) );
        od;
    od;
    cnt := Length( L );
    for i in [ 1 .. cnt ] do for j in [ i + 1 .. cnt ] do add( Intersection( L[i], L[j] ) ); add( ClosureGroup( L[i], L[j] ) ); od; od;
    return L;
end;

# FS57_NKT2[r]: for the complete rows of the table of GL_r(5) the pairs
# [ Jordan type (sorted block sizes), smallest 2-part of |N_K(T)| over the closures K ]
FS57_NKT2 := [];
FS57_ReadNKT := function()
    local n, f, name, r, two;
    two := function( m ) local x; x := 1; while m mod 2 = 0 do m := m / 2; x := 2 * x; od; return x; end;
    for n in [ 2 .. 6 ] do
        FS57_NKT2[n] := [];
        f := FS76_TablePath( Concatenation( "gl", String( n ), "_c5_table.g" ) );
        if not IsExistingFile( f ) then continue; fi;
        Read( f );
        name := Concatenation( "GLTABLE_C5_", String( n ) );
        for r in ValueGlobal( name ) do
            if Length( r.incomplete ) = 0 and Length( r.closures ) > 0 then
                Add( FS57_NKT2[n], [ SortedList( r.jordan ), Minimum( List( r.closures, c -> two( c.NKT ) ) ) ] );
            fi;
        od;
    od;
end;
if FS76_P = 5 then FS57_ReadNKT(); fi;
if not IsBound( FS57_UseN3 ) then FS57_UseN3 := true; fi;
# the cache of |Aut(N)| for the subgroups N of the group S treated last
FS57_AutOrderCache := rec( S := fail, subs := [], orders := [] );
FS57_AutOrder := function( S, N )
    local c, i, a;
    c := FS57_AutOrderCache;
    if not IsIdenticalObj( c.S, S ) then c.S := S; c.subs := []; c.orders := []; fi;
    i := Position( c.subs, N );
    if i <> fail then return c.orders[i]; fi;
    if HasFSAutRec( N ) then a := FSAutRec( N ); else a := AutomorphismGroupPGroup( N, "Over" ); SetFSAutRec( N, a ); fi;
    Add( c.subs, N ); Add( c.orders, a.size );
    return a.size;
end;
# (N3) for the subgroup E with N = N_S(E), type the type of N/E and tmat the
# matrix of a non-trivial element of N/E on E/Phi(E) (for cyclic N/E):
# false if E is excluded
FS57_N3 := function( S, E, N, type, tmat )
    local r, jt, x;
    if not FS57_UseN3 then return true; fi;
    jt := SortedList( FS76_JordanBlocks( tmat ) );
    if type = "5^2" then
        # SL_2(25): the elements of T have the Jordan type (2,2) or (2,2,1); L_2(25): (3,1) or (3,1,1)
        if Maximum( jt ) = 2 then return FS57_AutOrder( S, N ) mod 24 = 0; fi;
        return FS57_AutOrder( S, N ) mod 12 = 0;
    elif type = "C5" then
        r := Length( tmat );
        if r > 6 then return true; fi;
        x := First( FS57_NKT2[r], y -> y[1] = jt );
        if x = fail or x[2] = 1 then return true; fi;
        return FS57_AutOrder( S, N ) mod x[2] = 0;
    fi;
    return true;
end;

# (N5) The closures inside Aut(E).  Let E be a subgroup which is not
# elementary abelian, with T = Out_S(E) of order 5, V = E/Phi(E), M the image
# of Aut(E) in GL(V) and t the image of a generator of T.  If E is essential
# then K = O^{5'}(Out_F(E)) is mapped isomorphically onto a subgroup of M
# which meets O_5(M) trivially, and its image in Mbar = M/O_5(M) is a closure
# of the image tbar of t (a subgroup Kbar with tbar in Kbar = <tbar^Kbar>,
# |Kbar|_5 = 5) different from <tbar>.  FS57_ClosureInfo( mats, tm ) returns
# for M = <mats> and t = tm
#   rec( nclosures := the number of closures Kbar <> <tbar> of Mbar up to
#                     N_Mbar(<tbar>) (closures_generic.g),
#        min2      := the smallest order of a Sylow 2-subgroup of
#                     N_Kbar(<tbar>) over these closures,
#        allowed   := the pairs [ order, characteristic polynomial on V ] of
#                     the 2-elements of M which map to an element of the
#                     largest order of a Sylow 2-subgroup of N_Kbar(<tbar>)
#                     (all 2-elements of M above a 2-element zbar of Mbar of
#                     the same order as zbar are conjugate under O_5(M)) ),
# or fail if Mbar has more than FS57_ClosureInfoBound elements.  So E is not
# essential if nclosures = 0, min2 divides |Aut(N_S(E))| (see (N3)), and the
# pairs are used by the rule (R7) of Stage 1b.
Read( Concatenation( FS76_REPO, "/order57/scripts/closures_generic.g" ) );
# the pairs [ order, characteristic polynomial ] of the elements of the
# largest order of a Sylow 2-subgroup of N_K(T), for the matrix group K
# generated by mats, the first nT of which generate T
FS57_MaxTwoElements := function( mats, nT, F )
    # mats: generators of the group, the first nT of them generating T
    local n, seeds, orb, gens, G, T, N, hom, z, o, els, res;
    n := Length( mats[1] );
    seeds := List( IdentityMat( n, F ), v -> ImmutableVector( F, v ) );
    orb := Set( Concatenation( Orbits( Group( mats ), seeds, OnRight ) ) );
    gens := List( mats, m -> PermList( List( orb, v -> PositionSorted( orb, v * m ) ) ) );
    G := Group( gens, () ); T := Subgroup( G, gens{[ 1 .. nT ]} );
    N := Normalizer( G, T );
    hom := GroupHomomorphismByImagesNC( G, Group( mats ), gens, mats );
    els := Filtered( Elements( SylowSubgroup( N, 2 ) ), z -> not IsOne( z ) );
    if Length( els ) = 0 then return []; fi;
    o := Maximum( List( els, Order ) );
    return Set( Filtered( els, z -> Order( z ) = o ), z -> [ o, CharacteristicPolynomial( F, F, ImagesRepresentative( hom, z ), 1 ) ] );
end;
# the 2-part of |N_K(T)| for K generated by mats, T by the first of them
FS57_NKT2OfGens := function( mats, F )
    local n, seeds, orb, gens, G, T, x, m;
    n := Length( mats[1] );
    seeds := List( IdentityMat( n, F ), v -> ImmutableVector( F, v ) );
    orb := Set( Concatenation( Orbits( Group( mats ), seeds, OnRight ) ) );
    gens := List( mats, m -> PermList( List( orb, v -> PositionSorted( orb, v * m ) ) ) );
    G := Group( gens, () ); T := Subgroup( G, [ gens[1] ] );
    m := Size( Normalizer( G, T ) ); x := 1;
    while m mod 2 = 0 do m := m / 2; x := 2 * x; od;
    return x;
end;
# If Mbar is too large for the enumeration of its closures, the closures of M
# are taken from the table of GL(V) = GL_r(5): a closure of M is a closure of
# GL(V) containing t, hence of the form (K0^g)^c with K0 a closure of the
# table row of the Jordan type of t, g a fixed matrix with g^-1 t0 g = t and
# c in C_GL(V)(t).  FS57_ClosureInfoByTable runs through the units c of the
# algebra of the matrices commuting with t (of dimension at most
# FS57_CommutantBound; fail otherwise, or if there is no table row) and
# returns the record of FS57_ClosureInfo for the closures K0 which have a
# conjugate (K0^g)^c inside M (membership: invariance of the M-submodules of
# V first, then the test in the permutation group G of M).
FS57_CommutantBound := 7;
# FS57_TableClosuresInM( G, orb, tm, modM, all ): G the permutation group of M
# on the sorted list orb of vectors (the orbits of the basis vectors), tm the
# matrix of t, modM the module of M.  Returns fail (no table row, or the
# commutant of t too large) or a list of records
#   rec( K0 := generators of a closure of the table row, t0 := the t of the row,
#        gens := generators of a conjugate (K0^g)^c inside M )
# for all = false one record for each K0 which has such a conjugate; for
# all = true one record for each class of such conjugates under C_M(t)
# (and possibly more).
FS57_TableClosuresInM := function( G, orb, tm, modM, all )
    local F, r, jt, row, g, eqs, i, j, X, basis, d, units, c, K0, gens, subs, inM, res, cinv, coeffs, z, basepos, Gb,
          norm, CM, good, cls, x, y, pos, reps, perm, grp, grps;
    F := FS76_F; r := Length( tm );
    jt := SortedList( FS76_JordanBlocks( tm ) );
    if not IsBound( FS76_GLTables[r] ) then return fail; fi;
    row := First( FS76_GLTables[r], x -> IsBound( x.closures ) and SortedList( x.jordan ) = jt );
    if row = fail then return fail; fi;
    g := FS76_CyclicConjugator( row.Tmats[1], tm );
    if g = fail then return fail; fi;
    # the matrices X with X t = t X
    eqs := [];
    for i in [ 1 .. r ] do for j in [ 1 .. r ] do
        X := NullMat( r, r, F ); X[i][j] := One( F );
        Add( eqs, Concatenation( X * tm - tm * X ) );
    od; od;
    basis := List( NullspaceMat( eqs ), v -> List( [ 1 .. r ], i -> v{[ ( i - 1 ) * r + 1 .. i * r ]} ) );
    d := Length( basis );
    if d > FS57_CommutantBound then return fail; fi;
    # the units modulo scalars (the first non-zero coefficient is 1)
    units := [];
    for coeffs in Tuples( Elements( F ), d ) do
        z := First( coeffs, x -> not IsZero( x ) );
        if z = fail or not IsOne( z ) then continue; fi;
        c := Sum( [ 1 .. d ], i -> coeffs[i] * basis[i] );
        if RankMat( c ) = r then Add( units, ImmutableMatrix( F, c ) ); fi;
    od;
    # the submodules of V for M (their invariance is necessary for membership)
    subs := Filtered( MTX.BasesSubmodules( modM ), b -> Length( b ) > 0 and Length( b ) < r );
    # m lies in M iff some element of G maps the positions of the basis
    # vectors to the positions of their images under m
    basepos := List( IdentityMat( r, F ), v -> PositionSorted( orb, ImmutableVector( F, v ) ) );
    Gb := Group( GeneratorsOfGroup( G ), () );
    StabChain( Gb, rec( base := basepos, reduced := false ) );
    inM := function( m )
        local b, l, i, p;
        for b in subs do
            if RankMat( Concatenation( b, b * m ) ) > Length( b ) then return false; fi;
        od;
        l := [];
        for i in [ 1 .. r ] do
            p := PositionSorted( orb, m[i] );
            if p > Length( orb ) or orb[p] <> m[i] then return false; fi;
            Add( l, p );
        od;
        return RepresentativeAction( Gb, basepos, l, OnTuples ) <> fail;
    end;
    res := [];
    if all then
        # a matrix modulo scalars: its multiple with the first non-zero entry 1
        norm := function( m ) local e; e := First( Concatenation( m ), x -> not IsZero( x ) ); return ImmutableMatrix( F, e^-1 * m ); end;
        units := List( units, norm );
        CM := Filtered( units, inM );
        perm := m -> PermList( List( orb, v -> PositionSorted( orb, v * m ) ) );
    fi;
    for K0 in row.closures do
        gens := List( Concatenation( [ row.Tmats[1] ], K0 ), m -> g^-1 * m * g );
        if not all then
            for c in units do
                cinv := c^-1;
                if ForAll( gens, m -> inM( cinv * m * c ) ) then
                    Add( res, rec( K0 := K0, t0 := row.Tmats[1], gens := List( gens, m -> cinv * m * c ) ) ); break;
                fi;
            od;
        else
            good := Filtered( units, c -> ForAll( gens, m -> inM( c^-1 * m * c ) ) );
            good := Set( good );
            grps := [];
            while Length( good ) > 0 do
                c := good[1];
                # the conjugates under C_M(t): c x, x in C_M(t)
                SubtractSet( good, Set( CM, x -> norm( c * x ) ) );
                RemoveSet( good, c );
                grp := Group( List( gens, m -> perm( c^-1 * m * c ) ), () );
                if ForAny( grps, y -> y = grp ) then continue; fi;
                Add( grps, grp );
                Add( res, rec( K0 := K0, t0 := row.Tmats[1], gens := List( gens, m -> c^-1 * m * c ) ) );
            od;
        fi;
    od;
    return res;
end;
FS57_ClosureInfoByTable := function( G, orb, tm, modM )
    local F, cls, x, c, allowed, min2, Q;
    F := FS76_F;
    cls := FS57_TableClosuresInM( G, orb, tm, modM, false );
    if cls = fail then return fail; fi;
    allowed := []; min2 := 0;
    for c in cls do
        x := FS57_MaxTwoElements( Concatenation( [ c.t0 ], c.K0 ), 1, F );
        if Length( x ) = 0 then
            Q := 1;
        else
            UniteSet( allowed, x );
            Q := FS57_NKT2OfGens( Concatenation( [ c.t0 ], c.K0 ), F );
        fi;
        if min2 = 0 or Q < min2 then min2 := Q; fi;
    od;
    if min2 = 0 then min2 := 1; fi;
    return rec( nclosures := Length( cls ), min2 := min2, allowed := allowed, bytable := true );
end;
FS57_ClosureInfoBound := 2000000;
FS57_ConjugatesBound := 300000;
FS57_ClosureInfo := function( mats, tm )
    local F, r, one, seeds, orb, perm, gens, G, tp, O, nat, Gb, Tb, cls, K, Nk, Q, o, z, lift, c, y, allowed, min2, hom, ordl, m5, info;
    F := FS76_F; r := Length( tm ); one := IdentityMat( r, F );
    mats := Filtered( mats, m -> m <> one );
    if Length( mats ) = 0 then return rec( nclosures := 0, min2 := 1, allowed := [] ); fi;
    seeds := List( one, v -> ImmutableVector( F, v ) );
    orb := Set( Concatenation( Orbits( Group( Concatenation( mats, [ tm ] ) ), seeds, OnRight ) ) );
    perm := m -> PermList( List( orb, v -> PositionSorted( orb, v * m ) ) );
    gens := List( mats, perm ); tp := perm( tm );
    G := Group( gens, () );
    if not tp in G then Error( "the image of T is not in the image of Aut(E)" ); fi;
    O := PCore( G, 5 );
    if Size( G ) / Size( O ) > FS57_ClosureInfoBound then
        # Mbar is large: the closures from the table of GL(V), or, if this is
        # not possible, by adjoining conjugates if <tbar> has few conjugates
        info := FS57_ClosureInfoByTable( G, orb, tm, GModuleByMats( mats, F ) );
        if info <> fail then return info; fi;
        nat := NaturalHomomorphismByNormalSubgroup( G, O ); Gb := Image( nat );
        Tb := Subgroup( Gb, [ ImageElm( nat, tp ) ] );
        if Size( Tb ) = 1 then return rec( nclosures := 0, min2 := 1, allowed := [] ); fi;
        if Size( Gb ) / Size( Normalizer( Gb, Tb ) ) > FS57_ConjugatesBound then return fail; fi;
    else
        nat := NaturalHomomorphismByNormalSubgroup( G, O ); Gb := Image( nat );
    fi;
    Tb := Subgroup( Gb, [ ImageElm( nat, tp ) ] );
    if Size( Tb ) = 1 then return rec( nclosures := 0, min2 := 1, allowed := [] ); fi;
    cls := Filtered( FS57_ClosuresInGroup( Gb, 5, Tb ), K -> Size( K ) > 5 );
    hom := GroupHomomorphismByImagesNC( G, Group( mats ), gens, mats );
    allowed := []; min2 := 0;
    for K in cls do
        Nk := Normalizer( K, Tb );
        Q := SylowSubgroup( Nk, 2 );
        if min2 = 0 or Size( Q ) < min2 then min2 := Size( Q ); fi;
        if Size( Q ) = 1 then continue; fi;
        o := Maximum( List( Elements( Q ), Order ) );
        for z in Elements( Q ) do
            if Order( z ) <> o then continue; fi;
            lift := PreImagesRepresentative( nat, z );
            ordl := Order( lift ); m5 := ordl / o;
            y := lift^ChineseRem( [ o, m5 ], [ 1, 0 ] );
            AddSet( allowed, [ o, CharacteristicPolynomial( F, F, ImagesRepresentative( hom, y ), 1 ) ] );
        od;
    od;
    if min2 = 0 then min2 := 1; fi;
    return rec( nclosures := Length( cls ), min2 := min2, allowed := allowed );
end;
# the cache of these records for the subgroups E of the group S treated last
FS57_InfoCache := rec( S := fail, subs := [], infos := [] );
FS57_ClosureInfoOf := function( S, E, N )
    local c, i, a, Phi, pcgsQ, mats, tm, info;
    c := FS57_InfoCache;
    if not IsIdenticalObj( c.S, S ) then c.S := S; c.subs := []; c.infos := []; fi;
    i := Position( c.subs, E );
    if i <> fail then return c.infos[i]; fi;
    if HasFSAutRec( E ) then a := FSAutRec( E ); else a := AutomorphismGroupPGroup( E, "Over" ); SetFSAutRec( E, a ); fi;
    Phi := FrattiniSubgroup( E );
    pcgsQ := ModuloPcgs( E, Phi );
    mats := List( Concatenation( a.glAutos, a.agAutos ), aut -> FS76_FrattiniMatrix( pcgsQ, g -> ImagesRepresentative( aut, g ) ) );
    tm := FS76_FrattiniMatrix( pcgsQ, g -> g^( First( GeneratorsOfGroup( N ), x -> not x in E ) ) );
    info := FS57_ClosureInfo( mats, tm );
    Add( c.subs, E ); Add( c.infos, info );
    return info;
end;
if not IsBound( FS57_UseN5 ) then FS57_UseN5 := true; fi;

FS57_Counts := rec( n1 := 0, n1aut := 0, rich := 0, reachaut := 0, n3 := 0, n5 := 0 );
# (FS57_UseN1 := false switches (N1) off, for the comparison of the new function with the old one)
if not IsBound( FS57_UseN1 ) then FS57_UseN1 := true; fi;
FS57_FullTest0 := FS76_FullTest;
FS76_FullTest := function( S, E, pre )
    local p, t, n, glorder, row, charsE, pairs, C, a, asize, rt, N, idx, type, Q, Phi, n1, pcgsQ, Tm, F, mats, one, rich, c, tm, info;
    p := FS76_P;
    if p <> 5 then return FS57_FullTest0( S, E, pre ); fi;
    N := pre.N; idx := pre.idx; type := pre.type; Q := pre.Q; Phi := pre.Phi; F := FS76_F;
    if pre.elab then
        # the table test of FS76_FullTest, then (N3)
        c := FS57_FullTest0( S, E, pre );
        if c = fail then return fail; fi;
        t := Runtime();
        tm := First( FS76_AutSMatrices( S, E, N ), x -> not IsOne( x ) );
        if not FS57_N3( S, E, N, type, tm ) then
            FS57_Counts.n3 := FS57_Counts.n3 + 1; FS76_Counts.kept := FS76_Counts.kept - 1;
            FS76_Timers.aut := FS76_Timers.aut + Runtime() - t; return fail;
        fi;
        FS76_Timers.aut := FS76_Timers.aut + Runtime() - t;
        return c;
    fi;
    t := Runtime();
    FS76_Counts.frattini := FS76_Counts.frattini + 1;
    # (N1), the part which does not need Aut(E)
    n1 := FS57_UseN1 and type = "5^2" and Size( E ) = 5^5;
    if n1 then
        if Size( Phi ) <> 5 or Size( Center( E ) ) <> 5 or Exponent( E ) <> 5 then
            FS57_Counts.n1 := FS57_Counts.n1 + 1; FS76_Timers.chain := FS76_Timers.chain + Runtime() - t; return fail;
        fi;
        pcgsQ := ModuloPcgs( E, Phi );
        Tm := List( ModuloPcgs( N, E ), x -> FS76_FrattiniMatrix( pcgsQ, g -> g^x ) );
        row := FS76_TableRow( 4, "5^2", Tm );
        if row = false then
            FS57_Counts.n1 := FS57_Counts.n1 + 1; FS76_Timers.chain := FS76_Timers.chain + Runtime() - t; return fail;
        fi;
    fi;
    # the chain of characteristic subgroups of FS76_FullTest
    charsE := FS76_CharList( E );
    pairs := FS76_CoveringPairs( E, charsE );
    C := FS76_StabilityKernel( N, pairs, E );
    if not IsSubset( E, C ) then FS76_Timers.chain := FS76_Timers.chain + Runtime() - t; return fail; fi;
    # (N2) the finer chain
    rich := FS57_CharListRich( E );
    C := FS76_StabilityKernel( N, FS76_CoveringPairs( E, rich ), E );
    FS76_Timers.chain := FS76_Timers.chain + Runtime() - t; t := Runtime();
    if not IsSubset( E, C ) then FS57_Counts.rich := FS57_Counts.rich + 1; return fail; fi;
    # (N3)
    if type = "C5" then
        pcgsQ := ModuloPcgs( E, Phi );
        tm := FS76_FrattiniMatrix( pcgsQ, g -> g^( First( GeneratorsOfGroup( N ), x -> not x in E ) ) );
    elif type = "5^2" and n1 then
        tm := First( Tm, x -> not IsOne( x ) );
    else
        tm := fail;
    fi;
    if tm <> fail and not FS57_N3( S, E, N, type, tm ) then
        FS57_Counts.n3 := FS57_Counts.n3 + 1; FS76_Timers.aut := FS76_Timers.aut + Runtime() - t; return fail;
    fi;
    FS76_Timers.aut := FS76_Timers.aut + Runtime() - t; t := Runtime();
    FS76_Counts.chain := FS76_Counts.chain + 1;
    FS57_Counts.reachaut := FS57_Counts.reachaut + 1;
    # Aut(E) is not a p-group (autpgrp), and the simple section forced by
    # a non-cyclic Out_S(E) must fit into Out(E)
    if HasFSAutRec( E ) then a := FSAutRec( E ); else a := AutomorphismGroupPGroup( E, "Over" ); SetFSAutRec( E, a ); fi;
    asize := a.size;
    FS76_Timers.aut := FS76_Timers.aut + Runtime() - t; t := Runtime();
    if asize = p^LogInt( asize, p ) then return fail; fi;     # Aut(E) is a p-group
    if asize mod FS76_RequiredDivisor( type ) <> 0 then return fail; fi;
    FS76_Counts.aut := FS76_Counts.aut + 1;
    # the exact radical test and the solubility of Aut(E), as in FS76_FullTest
    rt := FS76_RadicalTestGL( E, N, Phi, a );
    if not rt[1] then FS76_Timers.radical := FS76_Timers.radical + Runtime() - t; return fail; fi;
    if Q <> fail and not IsCyclic( Q ) and IsSolvableGroup( rt[2] ) then FS76_Timers.radical := FS76_Timers.radical + Runtime() - t; return fail; fi;
    # (N1), the part with the image M of Aut(E) in GL(E/Phi(E))
    if n1 then
        one := IdentityMat( 4, F );
        mats := Filtered( GeneratorsOfGroup( rt[2] ), m -> m <> one );
        if Length( mats ) = 0 or not MTX.IsIrreducible( GModuleByMats( mats, F ) ) or Size( rt[2] ) mod 7800 <> 0 then
            FS57_Counts.n1aut := FS57_Counts.n1aut + 1; FS76_Timers.radical := FS76_Timers.radical + Runtime() - t; return fail;
        fi;
    fi;
    # (N5) and the sharper form of (N3) with the closures inside Aut(E)
    if FS57_UseN5 and type = "C5" then
        SetFSAutRec( E, a );
        info := FS57_ClosureInfoOf( S, E, N );
        if info <> fail and ( info.nclosures = 0 or FS57_AutOrder( S, N ) mod info.min2 <> 0 ) then
            FS57_Counts.n5 := FS57_Counts.n5 + 1; FS76_Timers.radical := FS76_Timers.radical + Runtime() - t; return fail;
        fi;
    fi;
    FS76_Timers.radical := FS76_Timers.radical + Runtime() - t;
    FS76_Counts.kept := FS76_Counts.kept + 1;
    # (the component chars is used by the rule (R3) of FS76_Cheap: the list of FS76_CharList, as before)
    return rec( E := E, order := Size( E ), index := idx, type := type, autorder := asize,
                elab := false, abelian := IsAbelian( E ), rank := RankPGroup( E ), chars := charsE, aut := a );
end;
