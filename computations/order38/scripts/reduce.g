#############################################################################
##
##  reduce.g      Stage 1a of the search on groups of order 3^8:
##                the cheap necessary conditions (no automorphism groups).
##
##  A group S of order 3^8 can carry a saturated fusion system F with
##  O_3(F) = 1 and O^3(F) = F only if
##   (R1) |S : Z(S)| > 9                              [Parker-Semeraro, Lemma 7.1]
##   (R2) S has a "cheap proto-essential" subgroup E: by [Gautam, Thm 3.6]
##        every essential subgroup is F-conjugate to some E0 = C_S(xA/A), A a
##        term of a central series refining the lower central series with
##        A <= S', xA of order 3 in S/A, and E0 is essential in the saturated
##        subsystem SC_F(A), so it satisfies the necessary conditions below
##        (the closure of Gautam's Algorithm 3.9, closure_check.g, gives the
##        essential subgroups up to S-conjugacy); and an essential E is
##        S-centric, E < N_S(E),
##        Out_S(E) = N_S(E)/E is a Sylow 3-subgroup of a group with a strongly
##        3-embedded subgroup (so cyclic, elementary abelian, 3^{1+2}_+ or
##        Syl_3(U3(9))), |E/Phi(E)| >= |Out_S(E)|^2, and (F-radical) no
##        element of N_S(E) \ E acts trivially on all factors of a chain of
##        characteristic subgroups of E (the stability group of such a chain
##        is a normal 3-subgroup of Aut(E), which meets Out_F(E) trivially),
##        Aut(E) is not a 3-group (fingerprint tables of the few groups of
##        order <= 3^7 with this property, then autpgrp), Aut_S(E) meets
##        O_3(Aut(E)) in Inn(E), Aut(E) is insoluble unless Out_S(E) is
##        cyclic, a prime divisor condition for non-cyclic Out_S(E), and for
##        elementary abelian E of rank <= 4 the class of Aut_S(E) in GL(E)
##        must carry a candidate automizer (look-up tables).
##   (R3) no nontrivial subgroup W of S which is "visibly characteristic" in S
##        and in every candidate E (so W is normal in F, W <= O_3(F)).
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "FusionSystems", false );
LoadPackage( "sglppow", false );

# characteristic subgroups of a p-group X built from standard ones, closed
# once under intersections and products
FS38_CharList := function( X )
    local base, L, i, j, U, add;
    base := [ Center( X ), FrattiniSubgroup( X ), DerivedSubgroup( X ), Agemo( X, 3 ) ];
    L := LowerCentralSeriesOfGroup( X );
    if Length( L ) > 2 then Add( base, L[3] ); fi;
    L := UpperCentralSeriesOfGroup( X );
    if Length( L ) > 2 then Add( base, L[2] ); fi;
    Add( base, Omega( Center( X ), 3 ) );
    Add( base, Center( FrattiniSubgroup( X ) ) );
    Add( base, Centralizer( X, DerivedSubgroup( X ) ) );
    base := DuplicateFreeList( Filtered( base, U -> Size( U ) > 1 and Size( U ) < Size( X ) ) );
    add := function( U ) if Size( U ) > 1 and Size( U ) < Size( X ) and not U in base then Add( base, U ); fi; end;
    for i in [ 1 .. Length( base ) ] do
        for j in [ i + 1 .. Length( base ) ] do
            add( Intersection( base[i], base[j] ) );
            add( ClosureGroup( base[i], base[j] ) );
        od;
    od;
    return base;
end;

# the covering pairs [ D, D' ] (D < D', nothing of the list strictly between)
# of the set { 1 } u chars u { X }
FS38_CoveringPairs := function( X, chars )
    local L, pairs, i, j, k, between;
    L := Concatenation( [ TrivialSubgroup( X ) ], chars, [ X ] );
    L := DuplicateFreeList( L );
    SortBy( L, Size );
    pairs := [];
    for i in [ 1 .. Length( L ) ] do
        for j in [ i + 1 .. Length( L ) ] do
            if not IsSubset( L[j], L[i] ) then continue; fi;
            between := false;
            for k in [ i + 1 .. j - 1 ] do
                if Size( L[k] ) > Size( L[i] ) and Size( L[k] ) < Size( L[j] )
                   and IsSubset( L[k], L[i] ) and IsSubset( L[j], L[k] ) then between := true; break; fi;
            od;
            if not between then Add( pairs, [ L[i], L[j] ] ); fi;
        od;
    od;
    return pairs;
end;

# does N/E act faithfully on E/Phi(E)?  (the action factors through N/E as
# [E,E] <= Phi(E)); checked on the coset representatives of E in N
FS38_FaithfulOnFrattiniQuotient := function( N, E, Phi )
    local pcgs, n;
    pcgs := Pcgs( E );
    for n in RightTransversal( N, E ) do
        if n in E then continue; fi;
        if ForAll( pcgs, x -> x^-1 * x^n in Phi ) then return false; fi;
    od;
    return true;
end;

# the elements of N acting trivially on D'/D for every covering pair
FS38_StabilityKernel := function( N, pairs, E... )
    local C, pr, q, Q, H;
    # optional third argument E: stop as soon as the kernel lies in E (the
    # caller only tests IsSubset( E, C ))
    C := N;
    for pr in pairs do
        if Length( E ) > 0 and IsSubset( E[1], C ) then break; fi;
        # the elements of C centralising D'/D (D = pr[1] < D' = pr[2], both
        # normal in N); computed in <C, D'> since C need not contain D'
        H := ClosureGroup( C, pr[2] );
        q := NaturalHomomorphismByNormalSubgroup( H, pr[1] );
        Q := Image( q );
        C := Intersection( C, PreImage( q, Centralizer( Image( q, C ), Image( q, pr[2] ) ) ) );
        if Size( C ) = 1 then break; fi;
    od;
    return C;
end;

FS38_SylU39 := Image( IsomorphismPcGroup( SylowSubgroup( SU( 3, 9 ), 3 ) ) );

# the type of Q = N_S(E)/E, or fail if Q cannot be a Sylow 3-subgroup of a
# group with a strongly 3-embedded subgroup
FS38_SylowType := function( Q )
    local n;
    n := Size( Q );
    if n = 1 then return fail; fi;
    if IsCyclic( Q ) then return Concatenation( "C", String( n ) ); fi;
    if IsElementaryAbelian( Q ) then return Concatenation( "3^", String( LogInt( n, 3 ) ) ); fi;
    if n = 27 and Exponent( Q ) = 3 then return "3^{1+2}_+"; fi;
    if n = 729 and IsomorphismGroups( Q, FS38_SylU39 ) <> fail then return "Syl_3(U3(9))"; fi;
    return fail;
end;

# For non-cyclic T = Out_S(E), O^{3'}(Out_F(E)/O_{3'}(Out_F(E))) is a simple
# group determined by T up to finitely many choices, and its order divides
# |Aut(E)|.  The product of the primes dividing the order of every choice:
#   3^2: L2(9), L3(4), M11 -> 5;   3^3: L2(27) -> 7*13;   3^{1+2}_+: U3(3) -> 7;
#   3^4: L2(81) -> 5*41;  3^5: L2(243) -> 11*61;  3^6: L2(729), U3(9) -> 5*73.
FS38_RequiredDivisor := function( type )
    if type = "3^2" then return 5;
    elif type = "3^3" then return 91;
    elif type = "3^{1+2}_+" then return 7;
    elif type = "3^4" then return 205;
    elif type = "3^5" then return 671;
    elif type = "3^6" or type = "Syl_3(U3(9))" then return 365;
    fi;
    return 1;
end;

# The look-up tables for GL_n(3), n <= 4 (gltables.g): the classes of
# admissible T with at least one candidate automizer.  For an elementary
# abelian candidate E of rank n <= 4 the group Aut_S(E) <= GL_n(3) must be
# conjugate to one of them.
FS38_GLAdmissible := [];     # admissible T as subgroups of the permutation image
FS38_GLGroups := [];         # the permutation image of GL(n,3)
FS38_GLIso := [];            # the isomorphism GL(n,3) -> permutation group
FS38_GLTables := [];         # the table records with T (perm image) and cands (matrices)
FS38_GLTableTypes := [];     # the T-types covered by the table of GL(n,3)
FS38_GLAdmissibleMats := []; # generator matrices of the admissible T (for the module method, n >= 5)

# A conjugating matrix g with g^-1 T0 g = T for two subgroups T0 = <T0mats>
# and T = <Tmats> of GL(n,3) isomorphic to 3^2, or fail: T0 and T are
# conjugate iff for some generating pair (c1,c2) of T the GF(3)-modules
# given by the generators of T0 and by (c1,c2) are isomorphic (the
# backtrack conjugacy test in GL(6,3) is too slow for this).
# The Jordan signature of a unipotent matrix t: the ranks of (t-1)^j.  Two
# unipotent matrices are conjugate in GL_n(3) iff their signatures agree, and
# the signature of t^k, 3 does not divide k, is that of t; so two cyclic
# 3-subgroups <t0>, <t> of GL_n(3) are conjugate iff t0 and t have the same
# signature.
FS38_JordanSig := function( t )
    local n, u, r, j, m;
    n := Length( t ); u := t - t^0; r := []; m := u;
    for j in [ 1 .. n ] do
        Add( r, RankMat( m ) );
        if r[j] = 0 then break; fi;
        m := m * u;
    od;
    return r;
end;
# the signatures of all non-trivial elements of a 3-subgroup, as a sorted list
FS38_SigMultiset := function( T )
    local l;
    l := List( Filtered( Elements( T ), x -> not IsOne( x ) ), FS38_JordanSig );
    Sort( l );
    return l;
end;
FS38_ModuleConjugator := function( T0mats, Tmats )
    local F3, T0, T, a1, a2, M1, els, c1, c2, M2, X, s1, s2, s12, sig;
    F3 := GF( 3 );
    T0 := Group( T0mats ); T := Group( Tmats );
    if Size( T0 ) <> 9 or Size( T ) <> 9 then return fail; fi;
    # conjugate subgroups have the same multiset of Jordan signatures
    if FS38_SigMultiset( T0 ) <> FS38_SigMultiset( T ) then return fail; fi;
    a1 := First( Elements( T0 ), x -> not IsOne( x ) );
    a2 := First( Elements( T0 ), x -> not x in Group( a1 ) );
    M1 := GModuleByMats( [ a1, a2 ], F3 );
    s1 := FS38_JordanSig( a1 ); s2 := FS38_JordanSig( a2 ); s12 := FS38_JordanSig( a1 * a2 );
    els := Filtered( Elements( T ), x -> not IsOne( x ) );
    sig := List( els, FS38_JordanSig );
    for c1 in els do
        if sig[ Position( els, c1 ) ] <> s1 then continue; fi;
        for c2 in els do
            if c2 in Group( c1 ) then continue; fi;
            # a module isomorphism maps c1, c2, c1 c2 to conjugates of a1, a2, a1 a2
            if sig[ Position( els, c2 ) ] <> s2 or FS38_JordanSig( c1 * c2 ) <> s12 then continue; fi;
            M2 := GModuleByMats( [ c1, c2 ], F3 );
            X := MTX.IsomorphismModules( M1, M2 );
            if X <> fail then
                if ForAll( [ 1, 2 ], i -> X^-1 * M1.generators[i] * X = M2.generators[i] ) then return ImmutableMatrix( F3, X ); fi;
                if ForAll( [ 1, 2 ], i -> X * M1.generators[i] * X^-1 = M2.generators[i] ) then return ImmutableMatrix( F3, X^-1 ); fi;
                Error( "unexpected convention of MTX.IsomorphismModules" );
            fi;
        od;
    od;
    return fail;
end;

# (14 December 2026) The candidates with residuum A6 missing from the tables of
# GL_5(3) and GL_6(3): gl5direct.g and gl6direct.g assumed that Ext^1 of the
# trivial module by the natural module 4 of Omega_4^-(3) = A6 is
# one-dimensional, but H^1(A6, 4) has dimension 2.  The missing classes
# (order39/validation/gl_a6/gla6.g: 2 of the 5 classes of A6 in GL_5(3) with
# composition factors 4, 1 and 5 of the 9 in GL_6(3) with factors 4, 1, 1)
# have their Sylow 3-subgroup T in rows which the tables already have (GL_5:
# rows 3, 4; GL_6: rows 5, 7, 8, 9, 10), so the admissible classes of T are
# unchanged and only the candidate lists of these rows grow.  Set
# FS38_NO_A6_EXTRA := true before reading this file for the old tables.
FS38_A6ExtraRows := [];
FS38_AddA6Extra := function( n )
    local f, rows, r, row, F;
    if IsBound( FS38_NO_A6_EXTRA ) and FS38_NO_A6_EXTRA = true then return; fi;
    f := FS_Repo( "order38/data/gl56_a6_extra.g" );
    if not IsExistingFile( f ) then Error( "FS38_AddA6Extra: ", f, " is missing" ); fi;
    if not IsBound( GLA6_EXTRA ) then Read( f ); fi;
    F := GF( 3 );
    rows := ValueGlobal( "GLA6_EXTRA" ).( Concatenation( "n", String( n ) ) );
    FS38_A6ExtraRows[n] := [];
    for r in rows do
        row := FS38_GLTables[n][r.oldrow];
        if List( r.Tmats, m -> ImmutableMatrix( F, m * One( F ) ) ) <> row.Tmats then
            Error( "FS38_AddA6Extra: the group T of row ", r.oldrow, " of GL_", n, "(3) does not match" );
        fi;
        Append( row.cands, List( r.cands, c -> List( c.gens, m -> ImmutableMatrix( F, m * One( F ) ) ) ) );
        AddSet( FS38_A6ExtraRows[n], r.oldrow );
    od;
end;

for n in [ 2 .. 6 ] do
    if n <= 4 then
        f := Concatenation( FS_Repo( "order38/data/gl" ), String( n ), "_table.g" );
    else
        # for n = 5, 6 only the type T = 3^2 is tabulated (gl5direct.g, gl6direct.g)
        f := Concatenation( FS_Repo( "order38/data/gl" ), String( n ), "_3x3_table.g" );
    fi;
    if IsExistingFile( f ) then
        Read( f );
        FS38_GLIso[n] := IsomorphismPermGroup( GL( n, 3 ) );
        FS38_GLGroups[n] := Image( FS38_GLIso[n] );
        FS38_GLTables[n] := List( ValueGlobal( Concatenation( "GLTABLE_", String( n ) ) ), r -> rec( Ttype := r.Ttype,
            Tmats := List( r.Tmats, m -> ImmutableMatrix( GF( 3 ), m * One( GF( 3 ) ) ) ),
            T := Image( FS38_GLIso[n], Group( List( r.Tmats, m -> ImmutableMatrix( GF( 3 ), m * One( GF( 3 ) ) ) ) ) ),
            cands := List( r.cands, c -> List( c.gens, m -> ImmutableMatrix( GF( 3 ), m * One( GF( 3 ) ) ) ) ) ) );
        if n >= 5 then FS38_AddA6Extra( n ); fi;
        FS38_GLAdmissible[n] := List( Filtered( FS38_GLTables[n], r -> Length( r.cands ) > 0 ), r -> r.T );
        FS38_GLAdmissibleMats[n] := List( Filtered( FS38_GLTables[n], r -> Length( r.cands ) > 0 ), r -> r.Tmats );
        if n <= 4 then
            FS38_GLTableTypes[n] := fail;        # complete for all admissible types
        else
            FS38_GLTableTypes[n] := Set( List( FS38_GLTables[n], r -> r.Ttype ) );
        fi;
    fi;
    # the t-closure tables for cyclic T of order 3 (gl_c3_tables.g), n >= 5
    f := Concatenation( FS_Repo( "order38/data/gl" ), String( n ), "_c3_table.g" );
    if n >= 5 and IsExistingFile( f ) then
        Read( f );
        if not IsBound( FS38_GLTables[n] ) then
            FS38_GLIso[n] := IsomorphismPermGroup( GL( n, 3 ) );
            FS38_GLGroups[n] := Image( FS38_GLIso[n] );
            FS38_GLTables[n] := [];
            FS38_GLTableTypes[n] := [];
        fi;
        for r in ValueGlobal( Concatenation( "GLTABLE_C3_", String( n ) ) ) do
            if Length( r.incomplete ) > 0 then continue; fi;     # only complete rows are used
            Add( FS38_GLTables[n], rec( Ttype := "C3", jordan := r.jordan,
                Tmats := List( r.Tmats, m -> ImmutableMatrix( GF( 3 ), m * One( GF( 3 ) ) ) ),
                T := Image( FS38_GLIso[n], Group( List( r.Tmats, m -> ImmutableMatrix( GF( 3 ), m * One( GF( 3 ) ) ) ) ) ),
                cands := fail,
                closures := List( r.closures, c -> List( c.gens, m -> ImmutableMatrix( GF( 3 ), m * One( GF( 3 ) ) ) ) ) ) );
        od;
        FS38_GLTableTypes[n] := Union( FS38_GLTableTypes[n], Set( List( FS38_GLTables[n], r -> r.Ttype ) ) );
        FS38_GLAdmissible[n] := List( Filtered( FS38_GLTables[n], r -> ( IsBound( r.closures ) and Length( r.closures ) > 0 ) or ( IsList( r.cands ) and Length( r.cands ) > 0 ) ), r -> r.T );
        FS38_GLAdmissibleMats[n] := List( Filtered( FS38_GLTables[n], r -> ( IsBound( r.closures ) and Length( r.closures ) > 0 ) or ( IsList( r.cands ) and Length( r.cands ) > 0 ) ), r -> r.Tmats );
    fi;
od;

# the Jordan signatures of the admissible cyclic T (types C3 and C9), per n
FS38_GLJordan := [];
for n in [ 2 .. 6 ] do
    if IsBound( FS38_GLAdmissibleMats[n] ) then
        FS38_GLJordan[n] := rec( C3 := [], C9 := [] );
        for T0 in FS38_GLAdmissibleMats[n] do
            if Length( T0 ) = 1 then
                if Order( T0[1] ) = 3 then AddSet( FS38_GLJordan[n].C3, FS38_JordanSig( T0[1] ) );
                elif Order( T0[1] ) = 9 then AddSet( FS38_GLJordan[n].C9, FS38_JordanSig( T0[1] ) ); fi;
            fi;
        od;
    fi;
od;

# a conjugating matrix g with g^-1 <t0> g = <t> for cyclic T of order 3
# (t0, t unipotent: conjugate iff isomorphic as modules for <t>)
FS38_CyclicConjugator := function( t0, t )
    local M1, M2, X, s;
    for s in [ t, t^-1 ] do
        M1 := GModuleByMats( [ t0 ], GF( 3 ) ); M2 := GModuleByMats( [ s ], GF( 3 ) );
        X := MTX.IsomorphismModules( M1, M2 );
        if X = fail then continue; fi;
        X := ImmutableMatrix( GF( 3 ), X );
        if X^-1 * t0 * X = s then return X; fi;
        if X * t0 * X^-1 = s then return X^-1; fi;
    od;
    return fail;
end;

# Aut_S(E) as a matrix group on the elementary abelian group E
FS38_AutSMatrices := function( S, E, N )
    local pcgs, mats, g;
    pcgs := Pcgs( E );
    mats := [];
    for g in GeneratorsOfGroup( N ) do
        Add( mats, ImmutableMatrix( GF( 3 ), List( pcgs, x -> ExponentsOfPcElement( pcgs, x^g ) ) * One( GF( 3 ) ) ) );
    od;
    return Group( mats, IdentityMat( Length( pcgs ), GF( 3 ) ) );
end;

# The candidate automizers of an elementary abelian subgroup P of S from the
# tables, as lists of automorphisms of P (conjugated so that Aut_S(P) is
# their Sylow 3-subgroup); fail if the tables do not cover (rank, type).
FS38_TableCandidates := function( S, P )
    local n, N, Tmat, Tp, r, g, gmat, pcgs, res, H, mats, type;
    if not IsElementaryAbelian( P ) then return fail; fi;
    n := RankPGroup( P );
    if not IsBound( FS38_GLTables[n] ) then return fail; fi;
    N := Normalizer( S, P );
    type := FS38_SylowType( N / P );
    if type = fail then return []; fi;
    Tmat := FS38_AutSMatrices( S, P, N );
    # C_9 in GL_6(3): no admissible automiser unless t is a single Jordan
    # block J_6 (see FS38_Cheap); J_6 is not tabulated yet
    if n = 6 and type = "C9" then
        if FS38_JordanSig( First( GeneratorsOfGroup( Tmat ), x -> Order( x ) = 9 ) ) <> [ 5, 4, 3, 2, 1, 0 ] then return []; fi;
        return fail;
    fi;
    if FS38_GLTableTypes[n] <> fail and not type in FS38_GLTableTypes[n] then return fail; fi;
    Tp := Image( FS38_GLIso[n], Tmat );
    for r in FS38_GLTables[n] do
        if Size( r.T ) <> Size( Tp ) then continue; fi;
        if n >= 5 and Size( Tp ) = 3 then
            gmat := FS38_CyclicConjugator( r.Tmats[1], First( GeneratorsOfGroup( Tmat ), x -> not IsOne( x ) ) );
            if gmat = fail then continue; fi;
        elif n >= 5 then
            gmat := FS38_ModuleConjugator( r.Tmats, GeneratorsOfGroup( Tmat ) );
            if gmat = fail then continue; fi;
        else
            g := RepresentativeAction( FS38_GLGroups[n], r.T, Tp );
            if g = fail then continue; fi;
            gmat := PreImagesRepresentative( FS38_GLIso[n], g );
        fi;
        pcgs := Pcgs( P );
        res := [];
        if IsBound( r.closures ) then
            # a closure row: return the t-closures as a record (the candidates
            # K Q are formed with the Borel data by the package)
            for H in r.closures do
                mats := List( H, m -> gmat^-1 * m * gmat );
                Add( res, List( mats, m -> GroupHomomorphismByImagesNC( P, P, pcgs, List( [ 1 .. n ], i -> PcElementByExponentsNC( pcgs, List( m[i], IntFFE ) ) ) ) ) );
            od;
            return rec( kind := "closures", closures := res, extra := [] );
        fi;
        for H in r.cands do
            mats := List( H, m -> gmat^-1 * m * gmat );
            Add( res, List( mats, m -> GroupHomomorphismByImagesNC( P, P, pcgs, List( [ 1 .. n ], i -> PcElementByExponentsNC( pcgs, List( m[i], IntFFE ) ) ) ) ) );
        od;
        return res;
    od;
    return [];      # T is not conjugate to an admissible class
end;

# the fingerprints of the groups of order 3^3..3^7 whose automorphism group
# is not a 3-group (fingerprints.g); a candidate of such an order which is
# not elementary abelian must have one of these fingerprints
if IsExistingFile( FS_Repo( "order38/data/fingerprints.g" ) ) then
    Read( FS_Repo( "order38/data/fingerprints.g" ) );
    FS38_FingerprintSets := List( [ 1 .. 7 ], k -> fail );
    FS38_FingerprintSets1 := List( [ 1 .. 7 ], k -> fail );
    FS38_FingerprintSets2 := List( [ 1 .. 7 ], k -> fail );
    FS38_FingerprintSetsB := List( [ 1 .. 7 ], k -> fail );
    for n in [ 3 .. 7 ] do
        FS38_FingerprintSets[n] := Set( List( FINGERPRINTS[n], x -> x[1]{[ 1 .. 12 ]} ) );
        FS38_FingerprintSets1[n] := Set( List( FINGERPRINTS[n], x -> x[1]{[ 1, 2, 3, 4, 6 ]} ) );
        FS38_FingerprintSets2[n] := Set( List( FINGERPRINTS[n], x -> x[1]{[ 1 .. 11 ]} ) );
        FS38_FingerprintSetsB[n] := Set( List( FINGERPRINTS[n], x -> Concatenation( x[1]{[ 1 .. 11 ]}, [ x[1][13] ] ) ) );
    od;
else
    FS38_FingerprintSets := fail;
fi;
# the fingerprint in three levels: level 1 = [ |E|, |Z|, |Phi|, |E'|, class ],
# level 2 adds exponent, abelian invariants, lower and upper central series,
# |Agemo|, |Omega(Z)|, level 3 adds the class sizes by element order
FS38_Fingerprint1 := function( E )
    return [ Size( E ), Size( Center( E ) ), Size( FrattiniSubgroup( E ) ), Size( DerivedSubgroup( E ) ), NilpotencyClassOfGroup( E ) ];
end;
FS38_Fingerprint2 := function( E, fp1 )
    return [ fp1[1], fp1[2], fp1[3], fp1[4], Exponent( E ), fp1[5], AbelianInvariants( E ), List( LowerCentralSeriesOfGroup( E ), Size ),
             List( UpperCentralSeriesOfGroup( E ), Size ), Size( Agemo( E, 3 ) ), Size( Omega( Center( E ), 3 ) ) ];
end;
# For a group E of class 2 with |E/Z(E)| <= 3^4: the distribution of the
# ranks of the commutator maps y -> [x,y], i.e. of the class sizes (fail
# for other groups); much cheaper than the conjugacy classes
FS38_Breadth := function( E )
    local Z, q, Q, gens, pcZ, res, y, x, vecs;
    if NilpotencyClassOfGroup( E ) <> 2 then return fail; fi;
    Z := Center( E );
    if Index( E, Z ) > 81 then return fail; fi;
    q := NaturalHomomorphismByNormalSubgroup( E, Z ); Q := Image( q );
    gens := GeneratorsOfGroup( E );
    pcZ := Pcgs( DerivedSubgroup( E ) );
    res := [];
    for y in Q do
        if IsOne( y ) then continue; fi;
        x := PreImagesRepresentative( q, y );
        vecs := List( gens, g -> ExponentsOfPcElement( pcZ, Comm( x, g ) ) ) * One( GF( 3 ) );
        Add( res, RankMat( vecs ) );
    od;
    return Collected( res );
end;
FS38_Fingerprint := function( E )
    local fp;
    fp := FS38_Fingerprint2( E, FS38_Fingerprint1( E ) );
    Add( fp, Collected( List( ConjugacyClasses( E ), c -> [ Order( Representative( c ) ), Size( c ) ] ) ) );
    Add( fp, FS38_Breadth( E ) );
    return fp;
end;
# the (order-independent) test: does E have the fingerprint of a group with Aut(E) not a 3-group?
FS38_FingerprintTest := function( E )
    local k, fp1, fp2, br;
    k := LogInt( Size( E ), 3 );
    if FS38_FingerprintSets = fail or k < 3 then return true; fi;
    fp1 := FS38_Fingerprint1( E );
    if not fp1 in FS38_FingerprintSets1[k] then return false; fi;
    fp2 := FS38_Fingerprint2( E, fp1 );
    if not fp2 in FS38_FingerprintSets2[k] then return false; fi;
    if fp1[5] = 2 and Size( E ) / fp1[2] <= 81 then
        br := FS38_Breadth( E );
        if not Concatenation( fp2, [ br ] ) in FS38_FingerprintSetsB[k] then return false; fi;
    fi;
    Add( fp2, Collected( List( ConjugacyClasses( E ), c -> [ Order( Representative( c ) ), Size( c ) ] ) ) );
    return fp2 in FS38_FingerprintSets[k];
end;

# counters: candidates entering each stage
FS38_Counts := rec( cands := 0, pre := 0, classes := 0, type := 0, fingerprint := 0, frattini := 0, chain := 0, elab := 0, aut := 0, radical := 0, kept := 0 );

# timers for the stages of FS38_Cheap (ms)
FS38_Timers := rec( cands := 0, pre := 0, classes := 0, type := 0, frattini := 0, chain := 0, aut := 0, radical := 0, charS := 0 );
FS38_AutSizeCache := rec();      # |Aut(E)| by library number, |E| <= 3^6
# the matrix on E/Phi(E) (with respect to the modulo pcgs pcgsQ) of the map
# f, an automorphism of E or the conjugation by an element of N_S(E)
FS38_FrattiniMatrix := function( pcgsQ, f )
    return ImmutableMatrix( GF( 3 ), List( pcgsQ, g -> ExponentsOfPcElement( pcgsQ, f( g ) ) * One( GF( 3 ) ) ) );
end;
# The radical test Aut_S(E) meet O_3(Aut(E)) = Inn(E) through the action on
# E/Phi(E).  The kernel K of Aut(E) -> GL(E/Phi(E)) is a 3-group containing
# Inn(E), so O_3(Aut(E))/K = O_3(M) for the image M, and when N_S(E)/E acts
# faithfully on E/Phi(E) (tested before) the condition is that the image of
# N_S(E) in M meets O_3(M) trivially.  a is the record of
# AutomorphismGroupPGroup( E ) (its glAutos and agAutos generate Aut(E)).
# Returns [ ok, M ]; Aut(E) is soluble iff M is.
FS38_RadicalTestGL := function( E, N, Phi, a )
    local pcgsQ, one, mats, M, Tm, O;
    pcgsQ := ModuloPcgs( E, Phi );
    one := IdentityMat( Length( pcgsQ ), GF( 3 ) );
    mats := List( Concatenation( a.glAutos, a.agAutos ), aut -> FS38_FrattiniMatrix( pcgsQ, g -> ImagesRepresentative( aut, g ) ) );
    M := Group( Filtered( mats, m -> m <> one ), one );
    Tm := Group( List( GeneratorsOfGroup( N ), n -> FS38_FrattiniMatrix( pcgsQ, g -> g^n ) ), one );
    O := PCore( M, 3 );
    return [ Size( Intersection( Tm, O ) ) = 1, M ];
end;
# a key determining the subgroup H of S: the exponent vectors of its
# canonical pcgs with respect to the pcgs of S
FS38_SubgroupKey := function( pcgs, H )
    return List( CanonicalPcgs( InducedPcgs( pcgs, H ) ), x -> ExponentsOfPcElement( pcgs, x ) );
end;
FS38_ResetTimers := function() local n; for n in RecNames( FS38_Timers ) do FS38_Timers.( n ) := 0; od; for n in RecNames( FS38_Counts ) do FS38_Counts.( n ) := 0; od; end;

# invariants used to distinguish S-classes of subgroups
FS38_Inv := function( S, E )
    return [ Size( E ), Size( Normalizer( S, E ) ), Size( Center( E ) ), Size( FrattiniSubgroup( E ) ), Size( DerivedSubgroup( E ) ) ];
end;

# The candidates C_S(xA/A) of Gautam's theorem, one for each distinct
# subgroup: the centralizers are taken from the conjugacy classes of the
# quotients S/A (where they are stored by the class computation) and
# duplicates are removed inside the quotient before the preimage is formed.
FS38_Candidates := function( S )
    local p, ser, k, cands, i, q, Q, c, C, seenQ, x;
    p := PrimePGroup( S );
    ser := RefinedLowerCentralSeries( S );
    k := Position( ser, DerivedSubgroup( S ) );
    cands := [];
    for i in [ k + 1 .. Length( ser ) ] do          # A = S' only gives C = S
        if i = Length( ser ) then
            Q := S; q := fail;
        else
            q := NaturalHomomorphismByNormalSubgroup( S, ser[i] );
            Q := Image( q );
        fi;
        seenQ := [];
        for c in ConjugacyClasses( Q ) do
            x := Representative( c );
            if Order( x ) <> p then continue; fi;
            C := Centralizer( c );                  # stored by the class computation
            if Size( C ) = Size( Q ) then continue; fi;
            if C in seenQ then continue; fi;
            Add( seenQ, C );
            if q <> fail then C := PreImage( q, C ); fi;
            if not C in cands then Add( cands, C ); fi;
        od;
    od;
    return cands;
end;

# Stage 1a for one group.  Returns a record with components
#   status  "reject" or "survive",  reason (for rejects),
#   cands   list of records ( order, index (|N_S(E):E|), type, elab, abelian, rank, chars )
#   inv     [ |Z(S)|, class, rank, exponent, |S'|, |Phi(S)| ]
# An enlarged list of visibly characteristic subgroups of S for (R3'):
# FS38_CharList( S ), Omega_1( S ), Agemo_1( S ), and one round of
# C_S( X ), Omega_1( X ), Agemo_1( X ), Z( X ), [ X, S ] over these (each
# characteristic in S when X is), without 1 and S.
FS38_CharListPlus := function( S, base )
    local L, X, add, n;
    n := Size( S );
    L := [];
    add := function( Y ) if Size( Y ) > 1 and Size( Y ) < n and not Y in L then Add( L, Y ); fi; end;
    for X in base do add( X ); od;
    add( Omega( S, 3 ) ); add( Agemo( S, 3 ) );
    for X in ShallowCopy( L ) do
        add( Centralizer( S, X ) ); add( Omega( X, 3 ) ); add( Agemo( X, 3 ) ); add( Center( X ) ); add( CommutatorSubgroup( X, S ) );
    od;
    return L;
end;

# is W invariant under the automorphism group recorded by
# AutomorphismGroupPGroup (generated by its glAutos and agAutos)?
FS38_IsCharUnderAut := function( a, W )
    return ForAll( Concatenation( a.glAutos, a.agAutos ), f -> ForAll( GeneratorsOfGroup( W ), w -> ImagesRepresentative( f, w ) in W ) );
end;

# the hook for a further test of a candidate before Aut(E) (see FS38_Cheap; set by
# ../order39/scripts/radical_chains.g); false: none
if not IsBound( FS38_ExtraRadicalTest ) then FS38_ExtraRadicalTest := false; fi;
# the hook for a test of the order of Aut(E) before the stability kernel (see FS38_Cheap; set by
# ../order39/scripts/stage1a_shortcuts.g); false: none
if not IsBound( FS38_ExtraOrderTest ) then FS38_ExtraOrderTest := false; fi;
# the hook for a test of the order of Aut(E) through a few cheap characteristic subgroups, before
# FS38_CharList (see FS38_Cheap; set by ../order39/scripts/stage1a_shortcuts.g); false: none
if not IsBound( FS38_ExtraEarlyOrderTest ) then FS38_ExtraEarlyOrderTest := false; fi;
# true: the centralizer test of a candidate E is made only for elementary abelian E (for the
# others it is implied by the faithful test, see FS38_Cheap; set by
# ../order39/scripts/stage1a_shortcuts.g); false: for all E, as before
if not IsBound( FS38_CENTRIC_BY_FAITHFUL ) then FS38_CENTRIC_BY_FAITHFUL := false; fi;
# true: the Frattini index test of a candidate before the type of N_S(E)/E, and the type for
# |N_S(E):E| = 9 from the generators of N_S(E) (see FS38_Cheap; set by
# ../order39/scripts/stage1a_shortcuts.g); false: as before
if not IsBound( FS38_TYPE_LATE ) then FS38_TYPE_LATE := false; fi;
FS38_Cheap := function( S )
    local Z, cands, seen, seenkeys, pcgsS, g, E, N, q, Q, type, Phi, pairs, C, res, charsE,
          charS, W, result, pre, a, t, elab, n, T, idx, t1, ok, asize, idE, key, rt;
    Z := Center( S );
    if Index( S, Z ) <= 9 then return rec( status := "reject", reason := "|S:Z(S)| <= 9" ); fi;
    t := Runtime();
    cands := FS38_Candidates( S );
    FS38_Timers.cands := FS38_Timers.cands + Runtime() - t;
    FS38_Counts.cands := FS38_Counts.cands + Length( cands );
    seen := []; seenkeys := []; res := []; pcgsS := Pcgs( S );
    for E in cands do
        t := Runtime();
        if Size( E ) <= 3 or IsCyclic( E ) then continue; fi;
        elab := IsElementaryAbelian( E );
        FS38_Timers.pre := FS38_Timers.pre + Runtime() - t; t := Runtime();
        FS38_Counts.pre := FS38_Counts.pre + 1;
        N := Normalizer( S, E );
        if N = E then FS38_Timers.type := FS38_Timers.type + Runtime() - t; continue; fi;
        idx := Index( N, E );
        # (order 3^9, from 24 November 2026, with FS38_TYPE_LATE: as |E : Phi(E)| <= |E|, the
        # Frattini index test below cannot pass when |E| < idx^2, which for |S| = 3^9 excludes every
        # idx >= 81 and leaves only |E| = 729 for idx = 27; such candidates are rejected here,
        # before the quotient N/E is formed.  For idx = 9 the type is read off the generators of N.
        # All these tests only reject, so the outcome is the same with fewer quotients N/E.  (From
        # 09:45 UTC; between 06:45 and 09:45 UTC the full Frattini index test was made here for
        # every idx > 3, which also costs Phi(E) for candidates the type test rejects.)
        if FS38_TYPE_LATE and idx > 3 and Size( E ) < idx^2 then
            FS38_Timers.type := FS38_Timers.type + Runtime() - t; continue;
        fi;
        # the Sylow type of N/E: for |N:E| <= 9 every type is admissible
        # (C3, C9, 3^2), so the quotient is only formed for larger index
        if idx = 3 then
            type := "C3"; Q := fail;
        elif FS38_TYPE_LATE and idx = 9 then
            # N/E has order 9, so it is abelian, and cyclic iff the cube of some generator of N
            # lies outside E
            Q := fail;
            if ForAny( GeneratorsOfGroup( N ), g -> not g^3 in E ) then type := "C9"; else type := "3^2"; fi;
        else
            q := NaturalHomomorphismByNormalSubgroup( N, E );
            Q := Image( q );
            type := FS38_SylowType( Q );
        fi;
        FS38_Timers.type := FS38_Timers.type + Runtime() - t; t := Runtime();
        if type = fail then continue; fi;
        FS38_Counts.type := FS38_Counts.type + 1;
        Phi := FrattiniSubgroup( E );
        if Index( E, Phi ) < idx^2 then FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue; fi;
        # E must be S-centric.  If E is not elementary abelian, this follows from the faithful test
        # below: C_S(E) lies in N, and an element of C_S(E) outside E would act trivially on
        # E/Phi(E).  So with FS38_CENTRIC_BY_FAITHFUL (order 3^9, from 24 November 2026) the
        # centralizer is only computed for elementary abelian E; the outcome is the same.
        if ( elab or not FS38_CENTRIC_BY_FAITHFUL ) and not IsSubset( E, Centralizer( S, E ) ) then FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue; fi;
        if not elab then
            # the Frattini quotient test before the class test (cheap, selective)
            if not FS38_FaithfulOnFrattiniQuotient( N, E, Phi ) then FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue; fi;
        fi;
        FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; t := Runtime();
        # one representative per S-class from here on
        # S-conjugacy through canonical keys: every class representative
        # contributes the keys of all its S-conjugates (|S:N_S(E)| of them),
        # so the test is a set membership instead of a conjugacy test
        key := FS38_SubgroupKey( pcgsS, E );
        if key in seenkeys then FS38_Timers.classes := FS38_Timers.classes + Runtime() - t; continue; fi;
        for g in RightTransversal( S, N ) do AddSet( seenkeys, FS38_SubgroupKey( pcgsS, ConjugateSubgroup( E, g ) ) ); od;
        Add( seen, E );
        FS38_Timers.classes := FS38_Timers.classes + Runtime() - t; t := Runtime();
        FS38_Counts.classes := FS38_Counts.classes + 1;
        if elab then
            # Aut(E) = GL_n(3) is known; the table test for n <= 4
            FS38_Counts.elab := FS38_Counts.elab + 1;
            n := RankPGroup( E );
            if IsBound( FS38_GLAdmissible[n] ) and ( FS38_GLTableTypes[n] = fail or type in FS38_GLTableTypes[n] ) then
                # Aut_S(E) <= GL_n(3) must be conjugate to an admissible T of the
                # table: for cyclic T (types C3, C9) by the Jordan signature of
                # a generator, for T = 3^2 by the module method
                T := GeneratorsOfGroup( FS38_AutSMatrices( S, E, N ) );
                if type = "C3" or type = "C9" then
                    t1 := First( T, x -> Order( x ) = Int( type{[ 2 .. Length( type ) ]} ) );
                    if t1 = fail then Error( "FS38_Cheap: no generator of Aut_S(E) of the order of the cyclic type" ); fi;
                    ok := FS38_JordanSig( t1 ) in FS38_GLJordan[n].( type );
                elif type = "3^2" then
                    ok := ForAny( FS38_GLAdmissibleMats[n], T0 -> Length( T0 ) >= 2 and FS38_ModuleConjugator( T0, T ) <> fail );
                else
                    # other types (none for n <= 4; not tabulated for n >= 5)
                    T := Image( FS38_GLIso[n], Group( T ) );
                    ok := ForAny( FS38_GLAdmissible[n], T0 -> Size( T0 ) = Size( T ) and IsConjugate( FS38_GLGroups[n], T0, T ) );
                fi;
                if not ok then
                    FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue;
                fi;
            elif n = 6 and type = "C9" and FS38_JordanSig( First( GeneratorsOfGroup( FS38_AutSMatrices( S, E, N ) ), x -> Order( x ) = 9 ) ) <> [ 5, 4, 3, 2, 1, 0 ] then
                # no subgroup of GL_6(3) with cyclic Sylow 3-subgroup <t> of
                # order 9 and O_3 = 1 unless t is a single Jordan block J_6
                # (Hall-Higman B in the 3-soluble case; otherwise the group
                # involves L_2(8) or L_2(64), excluded by an element of order 7
                # acting irreducibly; see report.tex, the paragraph on C_9 in
                # GL_6(3))
                FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue;
            elif n = 5 and type = "C9" then
                # no subgroup of GL_5(3) has a cyclic Sylow 3-subgroup of
                # order 9 and a strongly 3-embedded subgroup: a 3-soluble one
                # would need a faithful action of C9 on a {2,5,11,13}-group
                # inside GL_5(3), and the only simple group with cyclic Sylow
                # 3-subgroup of order 9 whose order divides |GL_5(3)| is
                # L2(8), whose smallest faithful module over GF(3) has
                # dimension 7 (see report.tex, Section on look-up tables)
                FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue;
            elif Size( GL( n, 3 ) ) mod FS38_RequiredDivisor( type ) <> 0 then
                FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue;
            fi;
            FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t;
            FS38_Counts.kept := FS38_Counts.kept + 1;
            Add( res, rec( E := E, order := Size( E ), index := idx, type := type, autorder := Size( GL( n, 3 ) ),
                           elab := true, abelian := true, rank := n, chars := [ E ] ) );
            continue;
        fi;
        FS38_Counts.frattini := FS38_Counts.frattini + 1;
        # (R2e) first when |Aut(E)| is already cached (|E| <= 3^6): the size
        # tests are then cheaper than the chain test below and reject most
        # candidates; the tests are repeated after the chain test otherwise
        a := fail; asize := fail;
        if Size( E ) <= 729 then
            idE := IdGroup( E );
            key := Concatenation( "g", String( idE[1] ), "_", String( idE[2] ) );
            if IsBound( FS38_AutSizeCache.( key ) ) then
                asize := FS38_AutSizeCache.( key );
                if asize = 3^LogInt( asize, 3 ) then FS38_Timers.aut := FS38_Timers.aut + Runtime() - t; continue; fi;
                if asize mod FS38_RequiredDivisor( type ) <> 0 then FS38_Timers.aut := FS38_Timers.aut + Runtime() - t; continue; fi;
            fi;
        fi;
        # an optional test of the order of Aut(E) through a few cheap characteristic subgroups, before
        # FS38_CharList (order 3^9, from 24 November 2026: FS38_ExtraEarlyOrderTest of ../order39/scripts/
        # stage1a_shortcuts.g).  It only rejects candidates for which |Aut(E)| is not divisible by
        # FS38_RequiredDivisor( type ), which the order test below rejects as well, so the outcome is
        # the same.  Unbound here: no change.
        if FS38_ExtraEarlyOrderTest <> false and FS38_ExtraEarlyOrderTest( E, type ) then
            FS38_Timers.chain := FS38_Timers.chain + Runtime() - t; continue;
        fi;
        # the finer chain of characteristic subgroups
        charsE := FS38_CharList( E );
        pairs := FS38_CoveringPairs( E, charsE );
        # an optional test of the order of Aut(E) through the factors of characteristic series, before
        # the stability kernel (order 3^9, from 24 November 2026: FS38_ExtraOrderTest of ../order39/
        # scripts/stage1a_shortcuts.g).  It only rejects candidates for which |Aut(E)| is not divisible
        # by FS38_RequiredDivisor( type ), which the order test below rejects as well, so the outcome is
        # the same.  Unbound here: no change.
        if FS38_ExtraOrderTest <> false and FS38_ExtraOrderTest( E, pairs, type ) then
            FS38_Timers.chain := FS38_Timers.chain + Runtime() - t; continue;
        fi;
        C := FS38_StabilityKernel( N, pairs, E );
        FS38_Timers.chain := FS38_Timers.chain + Runtime() - t; t := Runtime();
        if not IsSubset( E, C ) then continue; fi;
        # an optional further test of the same kind before the automorphism group is computed
        # (order 3^9, from 23 November 2026: FS38_ExtraRadicalTest of ../order39/scripts/
        # radical_chains.g, the stability groups of more characteristic series of E).  It only
        # rejects candidates which the radical test below rejects as well, so the outcome is the
        # same; it saves the automorphism group of most of them.  Unbound here: no change.
        if FS38_ExtraRadicalTest <> false then
            if FS38_ExtraRadicalTest( N, E, charsE ) then FS38_Timers.chain := FS38_Timers.chain + Runtime() - t; continue; fi;
            FS38_Timers.chain := FS38_Timers.chain + Runtime() - t; t := Runtime();
        fi;
        FS38_Counts.chain := FS38_Counts.chain + 1;
        # (R2e) Aut(E) is not a 3-group (autpgrp), and the simple section
        # forced by a non-cyclic Out_S(E) must fit into Out(E).  |Aut(E)|
        # depends only on the isomorphism type of E; for |E| <= 3^6 it is
        # cached by the library number (IdGroup is available), which saves
        # most of the automorphism group computations (few types recur)
        if asize = fail then
            a := AutomorphismGroupPGroup( E );
            asize := a.size;
            if Size( E ) <= 729 then FS38_AutSizeCache.( key ) := asize; fi;
        fi;
        FS38_Timers.aut := FS38_Timers.aut + Runtime() - t; t := Runtime();
        if asize = 3^LogInt( asize, 3 ) then continue; fi;     # Aut(E) is a 3-group
        if asize mod FS38_RequiredDivisor( type ) <> 0 then continue; fi;
        FS38_Counts.aut := FS38_Counts.aut + 1;
        # the exact radical test Aut_S(E) meet O_3(Aut(E)) = Inn(E), and
        # Aut(E) insoluble unless Out_S(E) is cyclic [Parker-Semeraro], both
        # through the image of Aut(E) in GL(E/Phi(E)) (FS38_RadicalTestGL)
        if a = fail then a := AutomorphismGroupPGroup( E ); fi;
        rt := FS38_RadicalTestGL( E, N, Phi, a );
        if not rt[1] then FS38_Timers.radical := FS38_Timers.radical + Runtime() - t; continue; fi;
        # (N/E is cyclic iff its type, from FS38_SylowType or from the generators, starts with C)
        if type <> "C3" and type[1] <> 'C' and IsSolvableGroup( rt[2] ) then FS38_Timers.radical := FS38_Timers.radical + Runtime() - t; continue; fi;
        FS38_Timers.radical := FS38_Timers.radical + Runtime() - t;
        FS38_Counts.kept := FS38_Counts.kept + 1;
        Add( res, rec( E := E, order := Size( E ), index := idx, type := type, autorder := asize,
                       elab := false, abelian := IsAbelian( E ), rank := RankPGroup( E ), chars := charsE, aut := a ) );
    od;
    if Length( res ) = 0 then return rec( status := "reject", reason := "no candidate essential subgroup" ); fi;
    # (R3) visibly characteristic subgroups
    t := Runtime();
    charS := FS38_CharList( S );
    for W in charS do
        if ForAll( res, r -> IsSubset( r.E, W ) and W in r.chars ) then
            FS38_Timers.charS := FS38_Timers.charS + Runtime() - t;
            return rec( status := "reject", reason := Concatenation( "characteristic subgroup of order ", String( Size( W ) ), " in all candidates" ),
                        cands := res );
        fi;
    od;
    # (R3') the same with the automorphism groups of the candidates, which
    # are computed above for every non-elementary-abelian candidate: a
    # visibly characteristic subgroup W of S, contained in every candidate
    # and invariant under the generators of Aut(E) for every candidate E,
    # is normal in every saturated fusion system on S (Alperin), against
    # O_3(F) = 1.  (A proper non-trivial subgroup of an elementary abelian
    # E is never characteristic, so W = E is needed there.)  The subgroups
    # W run through the enlarged list FS38_CharListPlus.
    for W in FS38_CharListPlus( S, charS ) do
        if ForAll( res, r -> IsSubset( r.E, W ) and ( W in r.chars or ( not r.elab and FS38_IsCharUnderAut( r.aut, W ) ) ) ) then
            FS38_Timers.charS := FS38_Timers.charS + Runtime() - t;
            return rec( status := "reject", reason := Concatenation( "characteristic subgroup of order ", String( Size( W ) ), " in all candidates (automorphisms)" ),
                        cands := res );
        fi;
    od;
    FS38_Timers.charS := FS38_Timers.charS + Runtime() - t;
    # (R3a) a single candidate E, normal in S.  Every essential subgroup of
    # a saturated fusion system F on S with O_3(F) = 1 is F-conjugate to a
    # candidate [Gautam, Thm 3.6], and S-conjugate to one since the closure
    # of the candidates is the candidate list (closure_check.g: the closure
    # of {E} is {E} for all 1747 groups rejected here), hence equal to E;
    # Aut_F(S) permutes the essential
    # subgroups, so E is invariant under Aut_F(S) and under Aut_F(E), and
    # E <= O_3(F) by Alperin's theorem (with no essential subgroup at all,
    # S <= O_3(F)).  Checked after (R3), (R3') so that their reasons are kept.
    if Length( res ) = 1 and IsNormal( S, res[1].E ) then
        return rec( status := "reject", reason := "a single candidate essential subgroup, normal in S", cands := res );
    fi;
    result := rec( status := "survive", cands := res,
                   inv := [ Size( Z ), NilpotencyClassOfGroup( S ), RankPGroup( S ), Exponent( S ),
                            Size( DerivedSubgroup( S ) ), Size( FrattiniSubgroup( S ) ) ] );
    return result;
end;

# one line of output per group
FS38_Line := function( id, r )
    local s, c;
    s := Concatenation( String( id ), ";", r.status, ";" );
    if r.status = "reject" then
        return Concatenation( s, r.reason );
    fi;
    s := Concatenation( s, String( r.inv ), ";" );
    for c in r.cands do
        s := Concatenation( s, "[", String( c.order ), ",", String( c.index ), ",", c.type, ",",
                            String( c.elab ), ",", String( c.abelian ), ",", String( c.rank ), ",", String( c.autorder ), "]" );
    od;
    return s;
end;

# process the ids  a, a+step, a+2*step, ... <= b  and append to file
FS38_Run := function( a, step, b, file, progressfile )
    local id, S, r, t, line, t0, n, out;
    t0 := Runtime(); n := 0;
    b := b - ( ( b - a ) mod step );      # GAP ranges need (b - a) divisible by step
    for id in [ a, a + step .. b ] do
        S := SmallGroup( 6561, id );
        t := Runtime();
        r := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
        if r[1] then
            line := FS38_Line( id, r[2] );
        else
            line := Concatenation( String( id ), ";error;", String( r[2] ) );
        fi;
        # unformatted output (no line wrapping), one line per group
        out := OutputTextFile( file, true ); SetPrintFormattingStatus( out, false );
        AppendTo( out, line, ";", Runtime() - t, "\n" );
        CloseStream( out );
        n := n + 1;
        if n mod 500 = 0 then
            PrintTo( progressfile, id, " ", Runtime() - t0, "\n" );
        fi;
    od;
    PrintTo( progressfile, "DONE ", b, " ", Runtime() - t0, "\n" );
end;
