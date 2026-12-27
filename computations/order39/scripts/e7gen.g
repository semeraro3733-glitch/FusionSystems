#############################################################################
##
##  e7gen.g   Automizer candidates for an elementary abelian E of order 3^7,
##            normal in S with |S : E| = 9, T = Aut_S(E) elementary abelian
##            of order 9 with rank(t - 1) <= 3 for every t in T#,
##            dim C_E(T) = 4, and |Aut(S)|_{3'} a power of 2 (p9.131054:
##            every element of T# of Jordan type J3 + J2 + 2 J1;
##            validation/p9_131054_e7/notes.md; 25 December 2026).
##
##  The package's enumeration stops here (|GL_7(3)| is above perfectBound).
##  Let A <= GL(V), V = E, have T as a Sylow 3-subgroup, a strongly
##  3-embedded subgroup and O_3(A) = 1, and let K = O^{3'}(A).  By the
##  notes, in every case either
##   (L) A leaves invariant a line l contained in C_V(T); or
##   (M) V = V0 + M' (direct sum of A-modules), V0 = C_V(K) of dimension 2
##       on which A acts irreducibly, M' = [V, K] of dimension 5 on which K
##       acts as M11, and A = K x Q with Q a 2-subgroup of GL(V0) x <-1_M'>.
##  Case (L) is the case of an invariant hyperplane containing [V*, T*] for
##  the dual module V* (T* = { (t^-1)^tr }), done with the method of
##  scripts/e7r4.g on V* and dualized back.  Case (M) uses the GL_5(3) table
##  (FS38_GLTables[5]) for the M11 subgroup and the 2-subgroups of
##  GL_2(3) x C_2 with irreducible projection to GL_2(3).
##
##  The general lift of e7r4.g (c not in C_V(T)) is done here with a
##  canonical label for each U-class of complements to U in U Tbar (the
##  class in H^1(Tbar, U), by sifting the cocycle values on the generators
##  of Tbar modulo the coboundaries), so each complement class of U in
##  U Abar is matched against the transversal by one lookup instead of a
##  RepresentativeAction for every transversal element (FS39_E7GEN_LABELS;
##  false: the loop of e7r4.g, for validation).
##
##  FS39_E7GenCandidates( S, P ) returns the candidates as lists of
##  automorphisms of P, or fail if P is not of this kind.  FS39_USE_E7GEN
##  (default false) switches it on.  FS39_E7GEN_CACHE (a file name, or fail)
##  is read if it exists and written otherwise: the candidate matrices with
##  the exponents of the basis (Pcgs(P) when written) and the matrices of
##  Aut_S(P); when read, the basis must span P, the matrices are moved to the
##  basis Pcgs(P), and Aut_S(P) must agree.
##  To be read after scripts/stage2.g (it reads scripts/e7r4.g).
##
##  25 December 2026, 17:22 UTC: U Abar is made from its generators with its
##  known order instead of by ClosureGroup (about 8 times faster on the Levi
##  candidates of p9.131054; validation/p9_131054_e7/notes.md).
##
if not IsBound( FS39_E7R4Block ) then Read( FS39_Path( "scripts/e7r4.g" ) ); fi;
if not IsBound( FS39_USE_E7GEN ) then FS39_USE_E7GEN := false; fi;
if not IsBound( FS39_E7GEN_VERBOSE ) then FS39_E7GEN_VERBOSE := false; fi;
if not IsBound( FS39_E7GEN_LABELS ) then FS39_E7GEN_LABELS := true; fi;
if not IsBound( FS39_E7GEN_CACHE ) then FS39_E7GEN_CACHE := fail; fi;
FS39_E7GenDiag := rec();
FS39_E7GenCacheData := fail;

# (a^-1)^tr: the matrix of the dual action
FS39_E7GenDual := m -> ImmutableMatrix( GF( 3 ), TransposedMat( m^-1 ) );

# block diagonal diag( a, b ) for square matrices a, b over GF(3)
FS39_E7GenBlock := function( a, b )
    local F3, n1, n2, m, i;
    F3 := GF( 3 );
    n1 := Length( a ); n2 := Length( b );
    m := List( [ 1 .. n1 + n2 ], i -> ListWithIdenticalEntries( n1 + n2, Zero( F3 ) ) );
    for i in [ 1 .. n1 ] do m[i]{[ 1 .. n1 ]} := a[i]; od;
    for i in [ 1 .. n2 ] do m[n1 + i]{[ n1 + 1 .. n1 + n2 ]} := b[i]; od;
    return ImmutableMatrix( F3, m );
end;

# The candidates A (lists of generating 7 x 7 matrices) with an A-invariant hyperplane H containing [V, T],
# T = <tgens>: the method of FS39_E7R4CandidateMatrices (scripts/e7r4.g) for any dimension of [V, T], with the
# hyperplanes up to N(T)-orbits, and the general lift by labels when FS39_E7GEN_LABELS is true.  The diagnostics
# go to the record diag.
FS39_E7GenHypMatrices := function( tgens, diag )
    local F3, one, T, Bm, Zm, fls, pts, coeffs, f, Hm, c, Q, Qi, conj, Tp, THg, tab, levis, Ag, A, res, zc,
          U, Ugens, NH, Abig, Tpg, Tbar, CA, tr, aj, reps, OK, comps, Kc, TK, j, y, K, UT, t0, diagH,
          normf, fun, ngens, orbs, keep, iso, OKp, Up, UTp, repsp, Kp, TKp, yp, nlifts, nt, Bmat, Bsp, Bb,
          labelOf, labs, idx, lab, pos, w, els, vec, diff, ngen, ncl, jl, jo, x, ncheck, perlevi;
    F3 := GF( 3 ); one := One( F3 );
    t0 := Runtime();
    T := Group( tgens );
    Bm := BaseMat( Concatenation( List( tgens, t -> t - t^0 ) ) );
    Zm := NullspaceMat( TransposedMat( Concatenation( List( tgens, t -> TransposedMat( t - t^0 ) ) ) ) );
    fls := NullspaceMat( TransposedMat( Bm ) );
    pts := Filtered( Tuples( [ 0, 1, 2 ], Length( fls ) ), v -> ForAny( v, x -> x <> 0 ) and First( v, x -> x <> 0 ) = 1 );
    normf := function( f ) local i; i := First( [ 1 .. Length( f ) ], j -> f[j] <> Zero( F3 ) ); return f / f[i]; end;
    fun := List( pts, cc -> normf( ( cc * one ) * fls ) );
    ngens := FS39_E7R4NormalizerGens( tgens );
    orbs := Orbits( Group( ngens ), fun, function( f, g ) return normf( f * TransposedMat( g^-1 ) ); end );
    keep := Set( List( orbs, o -> Minimum( List( o, f -> Position( fun, f ) ) ) ) );
    diag.orbits := List( orbs, Length );
    if FS39_E7GEN_VERBOSE then Print( "#e7gen orbits of N(T) on the ", Length( pts ), " hyperplanes containing [V, T]: ", List( orbs, Length ),
                                      ", representatives ", pts{ keep }, " (", Runtime() - t0, " ms)\n" ); fi;
    pts := pts{ keep };
    res := []; diagH := []; ncheck := 0;
    for coeffs in pts do
        f := ( coeffs * one ) * fls;
        Hm := NullspaceMat( TransposedMat( [ f ] ) );
        zc := First( Zm, z -> z * f <> Zero( F3 ) );
        if zc <> fail then
            c := zc;
        else
            c := First( IdentityMat( 7, F3 ), e -> e * f <> Zero( F3 ) );
        fi;
        Q := ImmutableMatrix( F3, Concatenation( Hm, [ c ] ) );
        Qi := Q^-1;
        conj := m -> Q * m * Qi;
        Tp := List( tgens, conj );
        if ForAny( Tp, m -> ForAny( [ 1 .. 6 ], i -> m[i][7] <> Zero( F3 ) ) ) then Error( "e7gen: H is not T-invariant" ); fi;
        THg := List( Tp, m -> m{[ 1 .. 6 ]}{[ 1 .. 6 ]} );
        tab := FS39_E7R4TableCandidates( THg );
        if FS39_E7GEN_VERBOSE then Print( "#e7gen hyperplane ", coeffs, " c in C_V(T): ", zc <> fail, ", table candidates ", Length( tab[1] ), " (", Runtime() - t0, " ms)\n" ); fi;
        nlifts := 0; ncl := 0;
        if Length( tab[1] ) = 0 then Add( diagH, [ coeffs, zc <> fail, 0, 0, 0 ] ); continue; fi;
        levis := Concatenation( List( tab[1], FS39_E7R4LeviCandidates ) );
        if zc <> fail then
            if ForAny( Tp, m -> ForAny( [ 1 .. 6 ], i -> m[7][i] <> Zero( F3 ) ) ) then Error( "e7gen: T not in the Levi group" ); fi;
            for Ag in levis do
                A := Group( Ag );
                if not IsSubset( A, Group( Tp ) ) then Error( "e7gen: T not in the Levi candidate" ); fi;
                Add( res, List( GeneratorsOfGroup( A ), m -> Qi * m * Q ) );
                nlifts := nlifts + 1;
            od;
        else
            Ugens := [];
            for j in [ 1 .. 6 ] do
                y := MutableCopyMat( IdentityMat( 7, F3 ) );
                y[7][j] := one;
                Add( Ugens, ImmutableMatrix( F3, y ) );
            od;
            U := Group( Ugens );
            NH := Normalizer( GL( 6, 3 ), Group( THg ) );
            Abig := Group( Concatenation( Ugens, List( GeneratorsOfGroup( NH ), n -> FS39_E7R4Block( n, one ) ),
                                          [ FS39_E7R4Block( IdentityMat( 6, F3 ), -one ) ] ) );
            Tpg := Group( Tp );
            Tbar := Group( List( THg, m -> FS39_E7R4Block( m, one ) ) );
            UT := ClosureGroup( U, Tbar );
            CA := Normalizer( Abig, Tpg );
            tr := RightTransversal( Abig, ClosureGroup( CA, U ) );
            aj := List( tr, a -> a );
            if FS39_E7GEN_VERBOSE then Print( "#e7gen   N_GL6(T) of order ", Size( NH ), ", transversal ", Length( aj ), ", ", Length( levis ),
                                              " Levi candidates (", Runtime() - t0, " ms)\n" ); fi;
            if FS39_E7GEN_LABELS <> false then
                # the label of a complement X to U in U Tbar, given by its elements: the values v_i (row 7, columns
                # 1 .. 6) of the elements over the generators THg[i] of Tbar, modulo the coboundaries
                # (w (THg[i] - 1))_i, w in GF(3)^6 (conjugation by the element of U with row 7 = (w, 1) maps v_i to
                # v_i - w (THg[i] - 1))
                Bmat := List( [ 1 .. 6 ], k -> Concatenation( List( THg, m -> ( m - m^0 )[k] ) ) );
                Bsp := VectorSpace( F3, Bmat, Zero( Bmat[1] ) );
                Bb := SemiEchelonBasis( Bsp );
                labelOf := function( els )
                    local v, x, m;
                    v := [];
                    for m in THg do
                        x := First( els, e -> e{[ 1 .. 6 ]}{[ 1 .. 6 ]} = m );
                        if x = fail then Error( "e7gen: no element over a generator of Tbar" ); fi;
                        Append( v, x[7]{[ 1 .. 6 ]} );
                    od;
                    return [ List( SiftedVector( Bb, v * one ), IntFFE ), v ];
                end;
                # the elements of reps[j] = Tpg^aj[j], from the conjugated generators
                labs := [];
                for j in [ 1 .. Length( aj ) ] do
                    ngen := List( Tp, m -> aj[j]^-1 * m * aj[j] );
                    els := List( Cartesian( List( ngen, x -> [ 0 .. 2 ] ) ), e -> Product( [ 1 .. Length( ngen ) ], i -> ngen[i]^e[i] ) );
                    Add( labs, labelOf( els ) );
                od;
                idx := [ 1 .. Length( aj ) ];
                vec := List( labs, x -> x[2] );
                labs := List( labs, x -> x[1] );
                SortParallel( labs, idx );
                if Length( Set( labs ) ) <> Length( labs ) then Error( "e7gen: two transversal conjugates of T in one U-class" ); fi;
                if FS39_E7GEN_VERBOSE then Print( "#e7gen   labels of the ", Length( aj ), " transversal conjugates (", Runtime() - t0, " ms)\n" ); fi;
            fi;
            reps := List( aj, a -> Tpg^a );
            for Ag in levis do
                # U Abar from its generators, with its order |U| |Abar| (Abar is block diagonal, so it meets U trivially
                # and normalizes it); ClosureGroup( U, Group( Ag ) ) took most of the time (25 December 2026: 14 of
                # 15 s for a Levi candidate of order 23040 of p9.131054, 1.5-3 s for those of order 2880)
                if not ForAll( Ag, m -> IsZero( m[7]{[ 1 .. 6 ]} ) and ForAll( [ 1 .. 6 ], i -> IsZero( m[i][7] ) ) ) then
                    Error( "e7gen: a Levi candidate is not block diagonal" );
                fi;
                OK := Group( Concatenation( Ugens, Ag ) );
                SetSize( OK, Size( U ) * Size( Group( Ag ) ) );
                iso := IsomorphismPermGroup( OK );
                OKp := Image( iso );
                Up := Image( iso, U );
                UTp := Image( iso, UT );
                comps := ComplementClassesRepresentatives( OKp, Up );
                repsp := fail;
                ncl := ncl + Length( comps );
                perlevi := nlifts;
                if FS39_E7GEN_VERBOSE then Print( "#e7gen     Levi candidate of order ", Size( Group( Ag ) ), ": ", Length( comps ), " complement classes (", Runtime() - t0, " ms)\n" ); fi;
                for Kp in comps do
                    TKp := Intersection( Kp, UTp );
                    if Size( TKp ) <> Size( Tpg ) then Error( "e7gen: no Sylow subgroup of the complement over Tbar" ); fi;
                    Kc := Group( List( GeneratorsOfGroup( Kp ), x -> PreImagesRepresentative( iso, x ) ) );
                    jl := fail; jo := [];
                    if FS39_E7GEN_LABELS <> false then
                        els := List( AsList( TKp ), x -> PreImagesRepresentative( iso, x ) );
                        lab := labelOf( els );
                        pos := PositionSorted( labs, lab[1] );
                        if pos <= Length( labs ) and labs[pos] = lab[1] then jl := idx[pos]; fi;
                    fi;
                    if FS39_E7GEN_LABELS <> true then
                        # the loop of e7r4.g: every transversal conjugate U-conjugate to TK
                        if repsp = fail then repsp := List( reps, R -> Image( iso, R ) ); fi;
                        for j in [ 1 .. Length( reps ) ] do
                            yp := RepresentativeAction( Up, TKp, repsp[j] );
                            if yp <> fail then Add( jo, [ j, PreImagesRepresentative( iso, yp ) ] ); fi;
                        od;
                    fi;
                    if FS39_E7GEN_LABELS = "check" then
                        if List( jo, x -> x[1] ) <> Filtered( [ jl ], x -> x <> fail ) then Error( "e7gen: labels and RepresentativeAction disagree" ); fi;
                        ncheck := ncheck + 1;
                    fi;
                    if FS39_E7GEN_LABELS <> false then
                        if jl = fail then continue; fi;
                        j := jl;
                        # y in U with TK^y = reps[j]: row 7 = (w, 1) with w (THg[i] - 1) = v_i(TK) - v_i(reps[j])
                        diff := ( lab[2] - vec[j] ) * one;
                        w := SolutionMat( Bmat, diff );
                        if w = fail then Error( "e7gen: labels equal but no conjugating element" ); fi;
                        y := MutableCopyMat( IdentityMat( 7, F3 ) );
                        y[7]{[ 1 .. 6 ]} := w;
                        y := ImmutableMatrix( F3, y );
                        TK := Group( els );
                        if not ForAll( GeneratorsOfGroup( TK ), x -> y^-1 * x * y in reps[j] ) then Error( "e7gen: the label lift fails" ); fi;
                        jo := [ [ j, y ] ];
                    fi;
                    for x in jo do
                        j := x[1]; y := x[2];
                        K := ( Kc^y )^( aj[j]^-1 );
                        if not IsSubset( K, Tpg ) then Error( "e7gen: T not in the lifted candidate" ); fi;
                        if Size( K ) <> Size( Group( Ag ) ) then Error( "e7gen: the lift is not a complement" ); fi;
                        Add( res, List( GeneratorsOfGroup( K ), m -> Qi * m * Q ) );
                        nlifts := nlifts + 1;
                    od;
                od;
                if FS39_E7GEN_VERBOSE then Print( "#e7gen       lifts containing T: ", nlifts - perlevi, "\n" ); fi;
            od;
            if FS39_E7GEN_VERBOSE then Print( "#e7gen   hyperplane ", coeffs, ": ", ncl, " complement classes, ", nlifts, " lifts containing T (", Runtime() - t0, " ms)\n" ); fi;
        fi;
        Add( diagH, [ coeffs, zc <> fail, Length( tab[1] ), ncl, nlifts ] );
    od;
    diag.hyperplanes := diagH;
    diag.labelchecks := ncheck;
    diag.time := Runtime() - t0;
    return res;
end;

# Case (L): the candidates with an invariant line in C_V(T), as lists of generating matrices (dual of
# FS39_E7GenHypMatrices on V*)
FS39_E7GenLineMatrices := function( tgens, diag )
    local tdual, res;
    tdual := List( tgens, FS39_E7GenDual );
    res := FS39_E7GenHypMatrices( tdual, diag );
    return List( res, gens -> List( gens, FS39_E7GenDual ) );
end;

# Case (M): V = V0 + M' with A = K x Q, K = M11 on M' (GL_5(3) table) and Q a 2-subgroup of GL(V0) x <-1_M'>
# with irreducible projection to GL(V0).  The decomposition is taken up to N(T): by Krull-Schmidt two
# decompositions of V into T-modules V0 (trivial) and M' (of the type of the table row) are conjugate under
# C_GL(V)(T).
FS39_E7GenM11Matrices := function( tgens, diag )
    local F3, one, T, res, r, T0g, g, X, K0, K0s, I2, I5, G2, Qs, cl, Q, Qg, A, nrows;
    F3 := GF( 3 ); one := One( F3 );
    T := Group( tgens );
    I2 := IdentityMat( 2, F3 ); I5 := IdentityMat( 5, F3 );
    # the 2-subgroups of GL_2(3) x <-1> with irreducible projection, up to conjugacy, as 7 x 7 block matrices
    G2 := Group( Concatenation( List( GeneratorsOfGroup( GL( 2, 3 ) ), m -> FS39_E7GenBlock( m, I5 ) ), [ FS39_E7GenBlock( I2, -I5 ) ] ) );
    Qs := [];
    for cl in ConjugacyClassesSubgroups( G2 ) do
        Q := Representative( cl );
        if Size( Q ) = 1 or not IsPGroup( Q ) or PrimePGroup( Q ) <> 2 then continue; fi;
        if MTX.IsIrreducible( GModuleByMats( List( GeneratorsOfGroup( Q ), q -> q{[ 1, 2 ]}{[ 1, 2 ]} ), F3 ) ) then Add( Qs, Q ); fi;
    od;
    diag.m11Q := List( Qs, Q -> [ Size( Q ), StructureDescription( Q ) ] );
    res := []; nrows := 0;
    for r in FS38_GLTables[5] do
        if not IsList( r.cands ) or Size( Group( r.Tmats ) ) <> 9 then continue; fi;
        T0g := List( r.Tmats, m -> FS39_E7GenBlock( I2, m ) );
        g := FS38_ModuleConjugator( T0g, tgens );
        if g = fail then continue; fi;
        nrows := nrows + 1;
        K0s := [];
        for X in r.cands do
            K0 := PerfectResiduum( Group( X ) );
            if Size( K0 ) <> 7920 then continue; fi;
            if not IsSubset( K0, Group( r.Tmats ) ) then Error( "e7gen: the M11 of the table does not contain T" ); fi;
            if not ForAny( K0s, Y -> Y = K0 ) then Add( K0s, K0 ); fi;
        od;
        for K0 in K0s do
            for Q in Qs do
                A := Group( Concatenation( List( GeneratorsOfGroup( K0 ), k -> FS39_E7GenBlock( I2, k ) ), GeneratorsOfGroup( Q ) ) );
                if Size( A ) <> 7920 * Size( Q ) then Error( "e7gen: K x Q has the wrong order" ); fi;
                Add( res, List( GeneratorsOfGroup( A ), m -> g^-1 * m * g ) );
            od;
        od;
        if FS39_E7GEN_VERBOSE then Print( "#e7gen M11: a GL_5(3) table row with M11 subgroups ", Length( K0s ), ", 2-subgroups ", Length( Qs ), "\n" ); fi;
    od;
    diag.m11rows := nrows;
    return res;
end;

# all candidates for T = <tgens> (lists of generating matrices), without repetitions (equal groups); each contains
# T as a Sylow 3-subgroup
FS39_E7GenCandidateMatrices := function( tgens )
    local t0, T, dl, dm, res, A, gens, K, ranks;
    t0 := Runtime();
    T := Group( tgens );
    ranks := List( Filtered( AsList( T ), x -> not IsOne( x ) ), x -> RankMat( x - x^0 ) );
    if Size( T ) <> 9 or not IsElementaryAbelian( T ) or Maximum( ranks ) > 3 then Error( "e7gen: T is not of this kind" ); fi;
    dl := rec(); dm := rec();
    res := Concatenation( FS39_E7GenLineMatrices( tgens, dl ), FS39_E7GenM11Matrices( tgens, dm ) );
    A := [];
    for gens in res do
        K := Group( gens );
        if not ForAny( A, X -> Size( X ) = Size( K ) and X = K ) then Add( A, K ); fi;
    od;
    for K in A do
        if not IsSubset( K, T ) or Size( SylowSubgroup( K, 3 ) ) <> 9 then Error( "e7gen: T is not a Sylow subgroup of a candidate" ); fi;
    od;
    FS39_E7GenDiag := rec( line := dl, m11 := dm, raw := Length( res ), time := Runtime() - t0,
                           candidates := Collected( List( A, K -> Size( K ) ) ) );
    return List( A, K -> GeneratorsOfGroup( K ) );
end;

# the matrices of Aut_S(P) if P is of this kind, fail otherwise
FS39_E7GenApplies := function( S, P )
    local N, Tmat, nt, CT, au, o3;
    if Size( P ) <> 3^7 or not IsElementaryAbelian( P ) then return fail; fi;
    N := Normalizer( S, P );
    if Index( N, P ) <> 9 or Size( N ) <> Size( S ) then return fail; fi;
    Tmat := FS38_AutSMatrices( S, P, N );
    if Size( Tmat ) <> 9 or not IsElementaryAbelian( Tmat ) then return fail; fi;
    nt := Filtered( AsList( Tmat ), g -> not IsOne( g ) );
    if ForAny( nt, g -> RankMat( g - g^0 ) > 3 ) then return fail; fi;
    CT := NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( Tmat ), t -> TransposedMat( t - t^0 ) ) ) ) );
    if Length( CT ) <> 4 then return fail; fi;
    au := Size( AutomorphismGroup( S ) );
    o3 := au / 3^PValuation( au, 3 );
    if o3 <> 2^PValuation( o3, 2 ) then return fail; fi;
    return Tmat;
end;

FS39_E7GenCandidates := function( S, P )
    local Tmat, pcgs, pexps, tmats, res, mats, data, out, t0, b0, C, Ci, conv;
    if not FS39_USE_E7GEN then return fail; fi;
    Tmat := FS39_E7GenApplies( S, P );
    if Tmat = fail then return fail; fi;
    t0 := Runtime();
    pcgs := Pcgs( P );
    pexps := List( pcgs, x -> ExponentsOfPcElement( FamilyPcgs( S ), x ) );
    tmats := List( GeneratorsOfGroup( Tmat ), m -> List( m, r -> List( r, IntFFE ) ) );
    data := fail;
    if FS39_E7GEN_CACHE <> fail and IsReadableFile( FS39_E7GEN_CACHE ) then
        FS39_E7GenCacheData := fail;
        Read( FS39_E7GEN_CACHE );
        data := FS39_E7GenCacheData;
        if data = fail then Error( "e7gen: the cache ", FS39_E7GEN_CACHE, " defines no data" ); fi;
        # the basis b0 of the cache (exponents in the family pcgs of S) must span the same subgroup P; the matrices are
        # moved to the basis Pcgs( P ): with b0 = C b (rows), the matrix m of an automorphism in b0 becomes C^-1 m C
        b0 := List( data.pexps, e -> PcElementByExponentsNC( FamilyPcgs( S ), e ) );
        if SubgroupNC( S, b0 ) <> P then Error( "e7gen: the cache ", FS39_E7GEN_CACHE, " is for another subgroup" ); fi;
        C := ImmutableMatrix( GF( 3 ), List( b0, x -> ExponentsOfPcElement( pcgs, x ) * One( GF( 3 ) ) ) );
        Ci := C^-1;
        conv := m -> ImmutableMatrix( GF( 3 ), Ci * ( m * One( GF( 3 ) ) ) * C );
        if Group( List( data.tmats, conv ) ) <> Tmat then Error( "e7gen: the cache ", FS39_E7GEN_CACHE, " has another Aut_S(P)" ); fi;
        res := List( data.cands, gens -> List( gens, conv ) );
        for mats in res do
            if not IsSubset( Group( mats ), Tmat ) then Error( "e7gen: a cached candidate does not contain T" ); fi;
        od;
        FS39_E7GenDiag := rec( cache := FS39_E7GEN_CACHE, candidates := Length( res ), basischange := not IsOne( C ), diag := data.diag );
    else
        res := FS39_E7GenCandidateMatrices( GeneratorsOfGroup( Tmat ) );
        if FS39_E7GEN_CACHE <> fail then
            out := OutputTextFile( FS39_E7GEN_CACHE, false );
            SetPrintFormattingStatus( out, false );
            PrintTo( out, "# e7gen.g candidates (scripts/e7gen.g), ", Length( res ), " groups\n" );
            AppendTo( out, "FS39_E7GenCacheData := rec( pexps := ", pexps, ",\n tmats := ", tmats, ",\n diag := \"",
                      ReplacedString( String( FS39_E7GenDiag ), "\"", "'" ), "\",\n cands := [\n" );
            for mats in res do
                AppendTo( out, List( mats, m -> List( m, r -> List( r, IntFFE ) ) ), ",\n" );
            od;
            AppendTo( out, "] );\n" );
            CloseStream( out );
        fi;
    fi;
    out := [];
    for mats in res do
        Add( out, List( mats, m -> GroupHomomorphismByImagesNC( P, P, pcgs,
            List( [ 1 .. 7 ], i -> PcElementByExponentsNC( pcgs, List( m[i], IntFFE ) ) ) ) ) );
    od;
    Info( InfoFusionSystems, 1, "E = 3^7 normal with Aut_S(E) = 3^2, ranks <= 3, dim C_E(T) = 4, |Aut(S)|_3' a power of 2: ", Length( out ),
          " automizer candidates through the invariant lines in C_E(T) and M11 x Q (e7gen.g, ", Runtime() - t0, " ms)" );
    return out;
end;
