#############################################################################
##
##  reduce.g      Stage 1a of the search on the groups of order p^n (p = 7,
##                n = 6): the cheap necessary conditions.  This is
##                order38/scripts/reduce.g made independent of the prime.
##
##  A group S of order p^n can carry a saturated fusion system F with
##  O_p(F) = 1 and O^p(F) = F only if
##   (R1) |S : Z(S)| > p^2                              [Parker-Semeraro, Lemma 7.1]
##   (R2) S has a "cheap proto-essential" subgroup E: by [Gautam, Thm 3.6]
##        every essential subgroup is F-conjugate to some E0 = C_S(xA/A), A a
##        term of a central series refining the lower central series with
##        A <= S', xA of order p in S/A, and E0 is essential in the saturated
##        subsystem SC_F(A), so it satisfies the necessary conditions below
##        (the closure of Gautam's Algorithm 3.9, done by
##        ProtoEssentialSubgroups in Stages 1b and 2, gives the essential
##        subgroups up to S-conjugacy); an essential E is S-centric,
##        E < N_S(E), T = Out_S(E) = N_S(E)/E is a Sylow p-subgroup of a group
##        with a strongly p-embedded subgroup, |E/Phi(E)| >= |T|^2, T acts
##        faithfully on E/Phi(E) (so T has exponent p if E has rank at most
##        p), and (F-radical) no element of N_S(E) \ E acts trivially on all
##        factors of a chain of characteristic subgroups of E, Aut(E) is not
##        a p-group, Aut_S(E) meets O_p(Aut(E)) in Inn(E), Aut(E) is insoluble
##        unless T is cyclic, a divisor condition on |Aut(E)| for non-cyclic
##        T, and for elementary abelian E the class of Aut_S(E) in GL(E) must
##        carry a candidate automizer (look-up tables, where available).
##   (R3) no nontrivial subgroup W of S which is "visibly characteristic" in S
##        and in every candidate E (so W is normal in F, W <= O_p(F)).
##
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order76/scripts/common.g" ) ); fi;

# characteristic subgroups of a p-group X built from standard ones, closed
# once under intersections and products
FS76_CharList := function( X )
    local p, base, L, i, j, U, add;
    p := FS76_P;
    base := [ Center( X ), FrattiniSubgroup( X ), DerivedSubgroup( X ), Agemo( X, p ) ];
    L := LowerCentralSeriesOfGroup( X );
    if Length( L ) > 2 then Add( base, L[3] ); fi;
    L := UpperCentralSeriesOfGroup( X );
    if Length( L ) > 2 then Add( base, L[2] ); fi;
    Add( base, Omega( Center( X ), p ) );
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
FS76_CoveringPairs := function( X, chars )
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
FS76_FaithfulOnFrattiniQuotient := function( N, E, Phi )
    local pcgs, n;
    pcgs := Pcgs( E );
    for n in RightTransversal( N, E ) do
        if n in E then continue; fi;
        if ForAll( pcgs, x -> x^-1 * x^n in Phi ) then return false; fi;
    od;
    return true;
end;

# the elements of N acting trivially on D'/D for every covering pair
FS76_StabilityKernel := function( N, pairs, E... )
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

# The type of Q = N_S(E)/E, or fail if Q cannot be a Sylow p-subgroup of a
# group with a strongly p-embedded subgroup.  By the classification of the
# groups with a strongly p-embedded subgroup [AKO, Proposition A.7] a
# non-cyclic Q is a Sylow p-subgroup of PSL_2(p^k) (elementary abelian),
# PSU_3(p^k) (order p^(3k)), Alt(2p) (p^2) or, for p <= 11, of one of
# finitely many further groups, which have Sylow p-subgroups of order at
# least p^2; so every group of order at most p^2 is admissible, and for the
# larger orders FS_IsStronglypSylow of the package decides.
FS76_SylowType := function( Q )
    local n, p;
    p := FS76_P;
    n := Size( Q );
    if n = 1 then return fail; fi;
    if IsCyclic( Q ) then return Concatenation( "C", String( n ) ); fi;
    if IsElementaryAbelian( Q ) then return Concatenation( String( p ), "^", String( LogInt( n, p ) ) ); fi;
    if not FS_IsStronglypSylow( Q ) then return fail; fi;
    if n = p^3 and Exponent( Q ) = p then return Concatenation( String( p ), "^{1+2}_+" ); fi;
    return Concatenation( "order ", String( n ) );
end;

# For non-cyclic T = Out_S(E), O^{p'}(Out_F(E)/O_{p'}(Out_F(E))) is a simple
# group determined by T up to finitely many choices, and its order divides
# |Aut(E)|.  A number dividing the p'-part of the order of every choice:
#   p = 7, T = 7^2:  L2(49) (order 2^4 3 5^2 7^2) and Alt(14), whose orders
#                    are both divisible by 2^4 3 5^2 = 1200;
#   p = 5, T = 5^2:  L2(25), Alt(10), 2F4(2)', Fi22: 2^3 3 = 24 divides all;
#   p = 3: see order38/scripts/reduce.g.
FS76_RequiredDivisor := function( type )
    if FS76_P = 7 and type = "7^2" then return 1200; fi;
    if FS76_P = 5 and type = "5^2" then return 24; fi;
    if FS76_P = 3 then
        if type = "3^2" then return 5;
        elif type = "3^3" then return 91;
        elif type = "3^{1+2}_+" then return 7;
        elif type = "3^4" then return 205;
        elif type = "3^5" then return 671;
        fi;
    fi;
    return 1;
end;

#############################################################################
##  The look-up tables for GL_n(p):
##   - closure_tables.g:  the t-closures for cyclic T of order p (rows with
##     jordan, Tmats, closures),
##   - noncyclic_tables.g: the candidates for T = p^2 (rows with Ttype,
##     Tmats, cands).
##  FS76_GLTables[n] is the list of rows; FS76_GLTableTypes[n] the set of
##  the T-types covered completely by the table of GL_n(p).
FS76_GLTables := [];
FS76_GLTableTypes := [];
FS76_GLTableComplete := [];     # for cyclic T: is there a row for every Jordan type?
FS76_ReadTables := function()
    local n, f, name, r, mat, type;
    mat := m -> ImmutableMatrix( FS76_F, m * One( FS76_F ) );
    for n in [ 2 .. FS76_N - 1 ] do
        FS76_GLTables[n] := []; FS76_GLTableTypes[n] := [];
        # cyclic T of order p: used only if every row is complete
        f := FS76_TablePath( Concatenation( "gl", String( n ), "_c", FS76_PName, "_table.g" ) );
        name := Concatenation( "GLTABLE_C", FS76_PName, "_", String( n ) );
        FS76_GLTableComplete[n] := false;
        if IsExistingFile( f ) then
            Read( f );
            # the complete rows are used; the table is complete if it has a
            # complete row for every Jordan type
            for r in ValueGlobal( name ) do
                if Length( r.incomplete ) > 0 then continue; fi;
                Add( FS76_GLTables[n], rec( Ttype := r.Ttype, jordan := r.jordan, Tmats := List( r.Tmats, mat ),
                     closures := List( r.closures, c -> List( c.gens, mat ) ) ) );
            od;
            if Length( FS76_GLTables[n] ) > 0 then AddSet( FS76_GLTableTypes[n], Concatenation( "C", FS76_PName ) ); fi;
            FS76_GLTableComplete[n] := Length( FS76_GLTables[n] ) = Number( Partitions( n ), l -> Maximum( l ) <= FS76_P and Maximum( l ) > 1 );
        fi;
        # T = p^2
        f := FS76_TablePath( Concatenation( "gl", String( n ), "_", FS76_PName, "x", FS76_PName, "_table.g" ) );
        name := Concatenation( "GLTABLE_", FS76_PName, "x", FS76_PName, "_", String( n ) );
        if IsExistingFile( f ) then
            Read( f );
            for r in ValueGlobal( name ) do
                Add( FS76_GLTables[n], rec( Ttype := r.Ttype, Tmats := List( r.Tmats, mat ),
                     pairs := List( r.pairs, pr -> List( pr, mat ) ), sig := fail,
                     cands := List( r.cands, c -> List( c.gens, mat ) ) ) );
            od;
            AddSet( FS76_GLTableTypes[n], Concatenation( FS76_PName, "^2" ) );
        fi;
    od;
end;
FS76_ReadTables();

# The Jordan signature of a unipotent matrix t: the ranks of (t-1)^j.  Two
# unipotent matrices are conjugate in GL_n(p) iff their signatures agree, and
# the signature of t^k, p not dividing k, is that of t; so two cyclic
# subgroups <t0>, <t> of order p of GL_n(p) are conjugate iff t0 and t have
# the same signature.
FS76_JordanSig := function( t )
    local n, u, r, j, m;
    n := Length( t ); u := t - t^0; r := []; m := u;
    for j in [ 1 .. n ] do
        Add( r, RankMat( m ) );
        if r[j] = 0 then break; fi;
        m := m * u;
    od;
    return r;
end;
# the sizes of the Jordan blocks from the signature
FS76_JordanBlocks := function( t )
    local r, n, k, res, j, m;
    r := Concatenation( [ Length( t ) ], FS76_JordanSig( t ), [ 0, 0 ] );
    # r[j+1] = rank (t-1)^j; the number of blocks of size >= j is r[j] - r[j+1]
    res := [];
    for j in [ 1 .. Length( r ) - 2 ] do
        m := ( r[j] - r[j+1] ) - ( r[j+1] - r[j+2] );      # blocks of size exactly j
        for k in [ 1 .. m ] do Add( res, j ); od;
    od;
    return Reversed( res );
end;
# the signatures of all non-trivial elements of a p-subgroup, as a sorted list
FS76_SigMultiset := function( T )
    local l;
    l := List( Filtered( Elements( T ), x -> not IsOne( x ) ), FS76_JordanSig );
    Sort( l );
    return l;
end;
# the non-trivial elements a^i b^j of the group generated by two commuting
# matrices a, b of order p
FS76_PairElements := function( a, b )
    local p, res, i, j, x, y;
    p := FS76_P; res := [];
    x := a^0;
    for i in [ 0 .. p - 1 ] do
        y := x;
        for j in [ 0 .. p - 1 ] do
            if i + j > 0 then Add( res, y ); fi;
            y := y * b;
        od;
        x := x * a;
    od;
    return res;
end;

# A conjugating matrix g with g^-1 T0 g = T for the subgroup T0 = p^2 of a
# table row and the subgroup T = <c1,c2> = p^2 of GL(n,p) (c1, c2 commuting
# of order p), or fail.  If g^-1 T0 g = T then (g c1 g^-1, g c2 g^-1) is a
# generating pair of T0, hence conjugate under N(T0) to one of the pairs
# (a1,a2) of the row (representatives of the orbits of N(T0) on the
# generating pairs of T0), and then the GF(p)-modules given by (a1,a2) and
# by (c1,c2) are isomorphic; conversely an isomorphism of these modules
# conjugates T0 to T.
FS76_ModuleConjugator := function( row, Tmats )
    local F, p, c1, c2, M1, M2, X, pr, sig;
    F := FS76_F; p := FS76_P;
    if Length( Tmats ) <> 2 then return fail; fi;
    c1 := Tmats[1]; c2 := Tmats[2];
    # conjugate subgroups have the same multiset of Jordan signatures
    if row.sig = fail then
        row.sig := List( FS76_PairElements( row.Tmats[1], row.Tmats[2] ), FS76_JordanSig ); Sort( row.sig );
    fi;
    sig := List( FS76_PairElements( c1, c2 ), FS76_JordanSig ); Sort( sig );
    if row.sig <> sig then return fail; fi;
    M2 := GModuleByMats( [ c1, c2 ], F );
    for pr in row.pairs do
        M1 := GModuleByMats( pr, F );
        X := MTX.IsomorphismModules( M1, M2 );
        if X <> fail then
            if ForAll( [ 1, 2 ], i -> X^-1 * M1.generators[i] * X = M2.generators[i] ) then return ImmutableMatrix( F, X ); fi;
            if ForAll( [ 1, 2 ], i -> X * M1.generators[i] * X^-1 = M2.generators[i] ) then return ImmutableMatrix( F, X^-1 ); fi;
            Error( "unexpected convention of MTX.IsomorphismModules" );
        fi;
    od;
    return fail;
end;
# a conjugating matrix g with g^-1 t0 g = t (t0, t unipotent of the same
# Jordan type), or fail
FS76_CyclicConjugator := function( t0, t )
    local M1, M2, X;
    if FS76_JordanSig( t0 ) <> FS76_JordanSig( t ) then return fail; fi;
    M1 := GModuleByMats( [ t0 ], FS76_F ); M2 := GModuleByMats( [ t ], FS76_F );
    X := MTX.IsomorphismModules( M1, M2 );
    if X = fail then return fail; fi;
    X := ImmutableMatrix( FS76_F, X );
    if X^-1 * t0 * X = t then return X; fi;
    if X * t0 * X^-1 = t then return X^-1; fi;
    Error( "unexpected convention of MTX.IsomorphismModules" );
end;

# Aut_S(E) on the elementary abelian group E: the matrices of the elements
# of a pcgs of N = N_S(E) modulo E (they generate Aut_S(E) = N/E, and for
# N/E elementary abelian of rank r they are a basis of it)
FS76_AutSMatrices := function( S, E, N )
    local pcgs;
    pcgs := Pcgs( E );
    return List( ModuloPcgs( N, E ), g -> ImmutableMatrix( FS76_F, List( pcgs, x -> ExponentsOfPcElement( pcgs, x^g ) ) * One( FS76_F ) ) );
end;
# The table row for the elementary abelian subgroup E of rank n with
# T = Aut_S(E) (generator matrices Tmat, see FS76_AutSMatrices) of the given type: returns
#   fail              the tables do not cover (n, type),
#   false             T is not conjugate to the T of a row with candidates,
#   [ row, gmat ]     with gmat^-1 T0 gmat = T for the T0 of the row.
FS76_TableRow := function( n, type, Tmat )
    local r, gmat, t;
    if not IsBound( FS76_GLTables[n] ) or not type in FS76_GLTableTypes[n] then return fail; fi;
    for r in FS76_GLTables[n] do
        if r.Ttype <> type then continue; fi;
        if IsBound( r.closures ) then
            t := First( Tmat, x -> not IsOne( x ) );
            gmat := FS76_CyclicConjugator( r.Tmats[1], t );
            if gmat = fail then continue; fi;
            if Length( r.closures ) = 0 then return false; fi;
        else
            gmat := FS76_ModuleConjugator( r, Tmat );
            if gmat = fail then continue; fi;
            if Length( r.cands ) = 0 then return false; fi;
        fi;
        return [ r, gmat ];
    od;
    # no row for this T: for cyclic T the row of its Jordan type may still be
    # missing from an unfinished table
    if type = Concatenation( "C", FS76_PName ) and not FS76_GLTableComplete[n] then return fail; fi;
    return false;
end;

# The candidate automizers of an elementary abelian subgroup P of S from the
# tables, as lists of automorphisms of P (conjugated so that Aut_S(P) is
# their Sylow p-subgroup), or the record of closures for cyclic Aut_S(P);
# fail if the tables do not cover (rank, type).
FS76_TableCandidates := function( S, P )
    local n, N, Tmat, row, r, gmat, pcgs, res, H, mats, type, toAut;
    if not IsElementaryAbelian( P ) then return fail; fi;
    n := RankPGroup( P );
    N := Normalizer( S, P );
    type := FS76_SylowType( N / P );
    if type = fail then return []; fi;
    Tmat := FS76_AutSMatrices( S, P, N );
    row := FS76_TableRow( n, type, Tmat );
    if row = fail then return fail; fi;
    if row = false then return []; fi;
    r := row[1]; gmat := row[2];
    pcgs := Pcgs( P );
    toAut := m -> GroupHomomorphismByImagesNC( P, P, pcgs, List( [ 1 .. n ], i -> PcElementByExponentsNC( pcgs, List( m[i], IntFFE ) ) ) );
    res := [];
    if IsBound( r.closures ) then
        # a closure row: the t-closures as a record (the candidates K Q are
        # formed with the Borel data by the package)
        for H in r.closures do
            Add( res, List( H, m -> toAut( gmat^-1 * m * gmat ) ) );
        od;
        return rec( kind := "closures", closures := res, extra := [] );
    fi;
    for H in r.cands do
        Add( res, List( H, m -> toAut( gmat^-1 * m * gmat ) ) );
    od;
    return res;
end;

# counters and timers for the stages of FS76_Cheap (ms)
FS76_Counts := rec( cands := 0, pre := 0, classes := 0, type := 0, frattini := 0, chain := 0, elab := 0, aut := 0, radical := 0, kept := 0 );
FS76_Timers := rec( cands := 0, pre := 0, classes := 0, type := 0, frattini := 0, chain := 0, aut := 0, radical := 0, charS := 0 );
FS76_ResetTimers := function() local n; for n in RecNames( FS76_Timers ) do FS76_Timers.( n ) := 0; od; for n in RecNames( FS76_Counts ) do FS76_Counts.( n ) := 0; od; end;

# the matrix on E/Phi(E) (with respect to the modulo pcgs pcgsQ) of the map
# f, an automorphism of E or the conjugation by an element of N_S(E)
FS76_FrattiniMatrix := function( pcgsQ, f )
    return ImmutableMatrix( FS76_F, List( pcgsQ, g -> ExponentsOfPcElement( pcgsQ, f( g ) ) * One( FS76_F ) ) );
end;
# The radical test Aut_S(E) meet O_p(Aut(E)) = Inn(E) through the action on
# E/Phi(E).  The kernel K of Aut(E) -> GL(E/Phi(E)) is a p-group containing
# Inn(E), so O_p(Aut(E))/K = O_p(M) for the image M, and when N_S(E)/E acts
# faithfully on E/Phi(E) (tested before) the condition is that the image of
# N_S(E) in M meets O_p(M) trivially.  a is the record of
# AutomorphismGroupPGroup( E ) (its glAutos and agAutos generate Aut(E)).
# Returns [ ok, M ]; Aut(E) is soluble iff M is.
FS76_RadicalTestGL := function( E, N, Phi, a )
    local pcgsQ, one, mats, M, Tm, O;
    pcgsQ := ModuloPcgs( E, Phi );
    one := IdentityMat( Length( pcgsQ ), FS76_F );
    mats := List( Concatenation( a.glAutos, a.agAutos ), aut -> FS76_FrattiniMatrix( pcgsQ, g -> ImagesRepresentative( aut, g ) ) );
    M := Group( Filtered( mats, m -> m <> one ), one );
    Tm := Group( List( GeneratorsOfGroup( N ), n -> FS76_FrattiniMatrix( pcgsQ, g -> g^n ) ), one );
    O := PCore( M, FS76_P );
    return [ Size( Intersection( Tm, O ) ) = 1, M ];
end;
# a key determining the subgroup H of S: the exponent vectors of its
# canonical pcgs with respect to the pcgs of S
FS76_SubgroupKey := function( pcgs, H )
    return List( CanonicalPcgs( InducedPcgs( pcgs, H ) ), x -> ExponentsOfPcElement( pcgs, x ) );
end;

# The candidates C_S(xA/A) of Gautam's theorem, one for each distinct
# subgroup: the centralizers are taken from the conjugacy classes of the
# quotients S/A (where they are stored by the class computation) and
# duplicates are removed inside the quotient before the preimage is formed.
FS76_Candidates := function( S )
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

# An enlarged list of visibly characteristic subgroups of S for (R3'):
# FS76_CharList( S ), Omega_1( S ), Agemo_1( S ), and one round of
# C_S( X ), Omega_1( X ), Agemo_1( X ), Z( X ), [ X, S ] over these (each
# characteristic in S when X is), without 1 and S.
FS76_CharListPlus := function( S, base )
    local L, X, add, n, p;
    n := Size( S ); p := FS76_P;
    L := [];
    add := function( Y ) if Size( Y ) > 1 and Size( Y ) < n and not Y in L then Add( L, Y ); fi; end;
    for X in base do add( X ); od;
    add( Omega( S, p ) ); add( Agemo( S, p ) );
    for X in ShallowCopy( L ) do
        add( Centralizer( S, X ) ); add( Omega( X, p ) ); add( Agemo( X, p ) ); add( Center( X ) ); add( CommutatorSubgroup( X, S ) );
    od;
    return L;
end;

# is W invariant under the automorphism group recorded by
# AutomorphismGroupPGroup (generated by its glAutos and agAutos)?
FS76_IsCharUnderAut := function( a, W )
    return ForAll( Concatenation( a.glAutos, a.agAutos ), f -> ForAll( GeneratorsOfGroup( W ), w -> ImagesRepresentative( f, w ) in W ) );
end;

#############################################################################
##
##  The tests of (R2) for one subgroup E of S, in two parts.
##
##  FS76_PreTest( S, E ): the tests which are cheaper than the S-conjugacy
##  test.  Returns fail or rec( N, idx, type, Q, Phi, elab ).
##
FS76_PreTest := function( S, E )
    local p, t, elab, N, idx, type, q, Q, Phi;
    p := FS76_P;
    t := Runtime();
    if Size( E ) <= p or IsCyclic( E ) or Size( E ) = Size( S ) then return fail; fi;
    elab := IsElementaryAbelian( E );
    FS76_Timers.pre := FS76_Timers.pre + Runtime() - t; t := Runtime();
    FS76_Counts.pre := FS76_Counts.pre + 1;
    N := Normalizer( S, E );
    if N = E then FS76_Timers.type := FS76_Timers.type + Runtime() - t; return fail; fi;
    idx := Index( N, E );
    # the Sylow type of N/E
    if idx = p then
        type := Concatenation( "C", String( p ) ); Q := fail;
    else
        q := NaturalHomomorphismByNormalSubgroup( N, E );
        Q := Image( q );
        type := FS76_SylowType( Q );
    fi;
    FS76_Timers.type := FS76_Timers.type + Runtime() - t; t := Runtime();
    if type = fail then return fail; fi;
    FS76_Counts.type := FS76_Counts.type + 1;
    Phi := FrattiniSubgroup( E );
    if Index( E, Phi ) < idx^2 then FS76_Timers.frattini := FS76_Timers.frattini + Runtime() - t; return fail; fi;
    if not IsSubset( E, Centralizer( S, E ) ) then FS76_Timers.frattini := FS76_Timers.frattini + Runtime() - t; return fail; fi;
    # N/E acts faithfully on E/Phi(E) (for elementary abelian E this is
    # centricity); a p-subgroup of GL_r(p) with r <= p has exponent p
    if not elab then
        if not FS76_FaithfulOnFrattiniQuotient( N, E, Phi ) then FS76_Timers.frattini := FS76_Timers.frattini + Runtime() - t; return fail; fi;
    fi;
    if Q <> fail and Index( E, Phi ) <= p^p and Exponent( Q ) > p then FS76_Timers.frattini := FS76_Timers.frattini + Runtime() - t; return fail; fi;
    FS76_Timers.frattini := FS76_Timers.frattini + Runtime() - t;
    return rec( N := N, idx := idx, type := type, Q := Q, Phi := Phi, elab := elab );
end;

##  FS76_FullTest( S, E, pre ): the remaining tests (tables for elementary
##  abelian E; the chain of characteristic subgroups, Aut(E), the radical
##  test and solubility otherwise).  Returns fail or the candidate record.
FS76_FullTest := function( S, E, pre )
    local p, t, n, glorder, row, charsE, pairs, C, a, asize, rt, N, idx, type, Q, Phi;
    p := FS76_P;
    N := pre.N; idx := pre.idx; type := pre.type; Q := pre.Q; Phi := pre.Phi;
    t := Runtime();
    if pre.elab then
        # Aut(E) = GL_n(p) is known; the table test
        FS76_Counts.elab := FS76_Counts.elab + 1;
        n := RankPGroup( E );
        glorder := Size( GL( n, p ) );
        row := FS76_TableRow( n, type, FS76_AutSMatrices( S, E, N ) );
        if row = false then
            FS76_Timers.frattini := FS76_Timers.frattini + Runtime() - t; return fail;
        elif row = fail and glorder mod FS76_RequiredDivisor( type ) <> 0 then
            FS76_Timers.frattini := FS76_Timers.frattini + Runtime() - t; return fail;
        fi;
        FS76_Timers.frattini := FS76_Timers.frattini + Runtime() - t;
        FS76_Counts.kept := FS76_Counts.kept + 1;
        return rec( E := E, order := Size( E ), index := idx, type := type, autorder := glorder,
                    elab := true, abelian := true, rank := n, chars := [ E ] );
    fi;
    FS76_Counts.frattini := FS76_Counts.frattini + 1;
    # the finer chain of characteristic subgroups
    charsE := FS76_CharList( E );
    pairs := FS76_CoveringPairs( E, charsE );
    C := FS76_StabilityKernel( N, pairs, E );
    FS76_Timers.chain := FS76_Timers.chain + Runtime() - t; t := Runtime();
    if not IsSubset( E, C ) then return fail; fi;
    FS76_Counts.chain := FS76_Counts.chain + 1;
    # Aut(E) is not a p-group (autpgrp), and the simple section forced by
    # a non-cyclic Out_S(E) must fit into Out(E)
    if HasFSAutRec( E ) then a := FSAutRec( E ); else a := AutomorphismGroupPGroup( E, "Over" ); SetFSAutRec( E, a ); fi;
    asize := a.size;
    FS76_Timers.aut := FS76_Timers.aut + Runtime() - t; t := Runtime();
    if asize = p^LogInt( asize, p ) then return fail; fi;     # Aut(E) is a p-group
    if asize mod FS76_RequiredDivisor( type ) <> 0 then return fail; fi;
    FS76_Counts.aut := FS76_Counts.aut + 1;
    # the exact radical test Aut_S(E) meet O_p(Aut(E)) = Inn(E), and
    # Aut(E) insoluble unless Out_S(E) is cyclic [Parker-Semeraro], both
    # through the image of Aut(E) in GL(E/Phi(E))
    rt := FS76_RadicalTestGL( E, N, Phi, a );
    if not rt[1] then FS76_Timers.radical := FS76_Timers.radical + Runtime() - t; return fail; fi;
    if Q <> fail and not IsCyclic( Q ) and IsSolvableGroup( rt[2] ) then FS76_Timers.radical := FS76_Timers.radical + Runtime() - t; return fail; fi;
    FS76_Timers.radical := FS76_Timers.radical + Runtime() - t;
    FS76_Counts.kept := FS76_Counts.kept + 1;
    return rec( E := E, order := Size( E ), index := idx, type := type, autorder := asize,
                elab := false, abelian := IsAbelian( E ), rank := RankPGroup( E ), chars := charsE, aut := a );
end;

##  All conditions of (R2) for a single subgroup (used for the subgroups
##  which the closure of Gautam's Algorithm 3.9 adds in Stages 1b and 2).
FS76_IsCandidate := function( S, E )
    local pre;
    pre := FS76_PreTest( S, E );
    if pre = fail then return false; fi;
    return FS76_FullTest( S, E, pre ) <> fail;
end;

#############################################################################
##
##  Stage 1a for one group.  Returns a record with components
##   status  "reject" or "survive",  reason (for rejects),
##   cands   list of records ( E, order, index (|N_S(E):E|), type, elab,
##           abelian, rank, autorder, chars ),
##   inv     [ |Z(S)|, class, rank, exponent, |S'|, |Phi(S)| ]
##
FS76_Cheap := function( S )
    local p, Z, cands, seenkeys, pcgsS, g, E, res, charS, W, result, t, key, pre, c;
    p := FS76_P;
    Z := Center( S );
    # (R1) |S:Z(S)| <= p^2 and |S| >= p^4: O_p(F) <> 1 for every saturated F
    # on S (see the README; the extraspecial groups of order p^3 are the
    # exception, so the condition on the order is needed for the validation
    # runs on the groups of order p^3)
    if Index( S, Z ) <= p^2 and Size( S ) >= p^4 then return rec( status := "reject", reason := Concatenation( "|S:Z(S)| <= ", String( p ), "^2" ) ); fi;
    t := Runtime();
    cands := FS76_Candidates( S );
    FS76_Timers.cands := FS76_Timers.cands + Runtime() - t;
    FS76_Counts.cands := FS76_Counts.cands + Length( cands );
    seenkeys := []; res := []; pcgsS := Pcgs( S );
    for E in cands do
        pre := FS76_PreTest( S, E );
        if pre = fail then continue; fi;
        t := Runtime();
        # one representative per S-class from here on: every class
        # representative contributes the keys of all its S-conjugates
        key := FS76_SubgroupKey( pcgsS, E );
        if key in seenkeys then FS76_Timers.classes := FS76_Timers.classes + Runtime() - t; continue; fi;
        for g in RightTransversal( S, pre.N ) do AddSet( seenkeys, FS76_SubgroupKey( pcgsS, ConjugateSubgroup( E, g ) ) ); od;
        FS76_Timers.classes := FS76_Timers.classes + Runtime() - t;
        FS76_Counts.classes := FS76_Counts.classes + 1;
        c := FS76_FullTest( S, E, pre );
        if c <> fail then Add( res, c ); fi;
    od;
    if Length( res ) = 0 then return rec( status := "reject", reason := "no candidate essential subgroup" ); fi;
    # (R3) visibly characteristic subgroups
    t := Runtime();
    charS := FS76_CharList( S );
    for W in charS do
        if ForAll( res, r -> IsSubset( r.E, W ) and W in r.chars ) then
            FS76_Timers.charS := FS76_Timers.charS + Runtime() - t;
            return rec( status := "reject", reason := Concatenation( "characteristic subgroup of order ", String( Size( W ) ), " in all candidates" ),
                        cands := res );
        fi;
    od;
    # (R3') the same with the automorphism groups of the candidates: a
    # visibly characteristic subgroup W of S, contained in every candidate
    # and invariant under the generators of Aut(E) for every candidate E,
    # is normal in every saturated fusion system on S (paper, Lemma 3.3(b)),
    # against O_p(F) = 1.  (A proper non-trivial subgroup of an elementary
    # abelian E is never characteristic, so W = E is needed there.)
    for W in FS76_CharListPlus( S, charS ) do
        if ForAll( res, r -> IsSubset( r.E, W ) and ( W in r.chars or ( not r.elab and FS76_IsCharUnderAut( r.aut, W ) ) ) ) then
            FS76_Timers.charS := FS76_Timers.charS + Runtime() - t;
            return rec( status := "reject", reason := Concatenation( "characteristic subgroup of order ", String( Size( W ) ), " in all candidates (automorphisms)" ),
                        cands := res );
        fi;
    od;
    FS76_Timers.charS := FS76_Timers.charS + Runtime() - t;
    # (The rule (R3a) of order38, a single candidate which is normal in S,
    # needs the closure of the candidate list and is applied in Stage 1b,
    # where ProtoEssentialSubgroups computes the closure.)
    result := rec( status := "survive", cands := res,
                   inv := [ Size( Z ), NilpotencyClassOfGroup( S ), RankPGroup( S ), Exponent( S ),
                            Size( DerivedSubgroup( S ) ), Size( FrattiniSubgroup( S ) ) ] );
    return result;
end;

# one line of output per group
FS76_Line := function( id, r )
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
FS76_Run := function( a, step, b, file )
    local id, S, r, t, line;
    b := b - ( ( b - a ) mod step );
    for id in [ a, a + step .. b ] do
        S := SmallGroup( FS76_ORDER, id );
        t := Runtime();
        r := CALL_WITH_CATCH( FS76_Cheap, [ S ] );
        if r[1] then
            line := FS76_Line( id, r[2] );
        else
            line := Concatenation( String( id ), ";error;", String( r[2] ) );
        fi;
        FS76_AppendLine( file, Concatenation( line, ";", String( Runtime() - t ) ) );
    od;
end;
