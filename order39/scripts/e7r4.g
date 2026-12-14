#############################################################################
##
##  e7r4.g   Automizer candidates for an elementary abelian P of order 3^7
##           with T = Aut_S(P) elementary abelian of order 9, every element
##           of T# of Jordan type J3 + J3 + J1 (rank 4, rank of (t-1)^2 = 2)
##           and dim C_P(T) = 3 (p9.89815; validation/p9_89815/notes.md;
##           14 December 2026).
##
##  The package's enumeration stops here (|GL_7(3)| is above perfectBound),
##  and the U-test (scripts/utest.g) cannot decide the group, since the
##  other classes have large bounds.  Let A <= GL(V), V = P = GF(3)^7, have T
##  as a Sylow 3-subgroup and a strongly 3-embedded subgroup, K = O^{3'}(A).
##  By validation/p9_89815/notes.md (the argument of
##  validation/incomplete_r6c3/README.md, Steps 1, 2, 5, without the rank
##  conditions), K has exactly one non-trivial composition factor M on V,
##  and in every case that the ranks allow, A leaves invariant a hyperplane
##  H of V containing [V, T] (H = [V, K], or the preimage of the socle of
##  V/C_V(K)).  The image of A in GL(H) has the Sylow 3-subgroup T|_H = 3^2,
##  a strongly 3-embedded subgroup and is not 3-soluble, so it is
##  GL_6(3)-conjugate to a candidate of the GL_6(3) table of
##  ../order38/data/gl6_3x3_table.g (non-3-soluble subgroups of GL_6(3) with
##  Sylow 3^2 and a strongly 3-embedded subgroup; FS38_GLTables[6]).  In a
##  basis (basis of H, c) the stabilizer of H is U : (GL(H) x GL(V/H)), U =
##  Hom(V/H, H) elementary abelian of order 3^6, and A meets U trivially
##  (O_3(A) = 1).  So A is a complement to U in U Abar, where Abar is the
##  image in the Levi group: Abar = {diag(a, chi(a))} for a character chi of
##  the table candidate, or the candidate x GL_1(3).  The complements are
##  lifted as in FS_RadicalCandidates (package lib/closures.gi): the lifts of
##  T up to U-conjugacy under the preimage of N_Levi(Tbar).  When C_V(T) is
##  not contained in H, c is chosen in C_V(T), T lies in the Levi group, and
##  the only complement containing T is Abar itself (up to C_U(T)).
##
##  FS39_E7R4Candidates( S, P ) returns the candidates as lists of
##  automorphisms of P (each group containing Aut_S(P) as a Sylow
##  3-subgroup), or fail if P is not of this kind.  FS39_USE_E7R4 (default
##  false) switches it on.  To be read after ../order38/scripts/reduce.g.
##
if not IsBound( FS39_USE_E7R4 ) then FS39_USE_E7R4 := false; fi;
# progress lines on stdout when true
if not IsBound( FS39_E7R4_VERBOSE ) then FS39_E7R4_VERBOSE := false; fi;
FS39_E7R4Diag := rec();

# block diagonal diag( a, l ) for a 6 x 6 matrix a and a scalar l
FS39_E7R4Block := function( a, l )
    local F3, m, i;
    F3 := GF( 3 );
    m := List( [ 1 .. 7 ], i -> ListWithIdenticalEntries( 7, Zero( F3 ) ) );
    for i in [ 1 .. 6 ] do m[i]{[ 1 .. 6 ]} := a[i]; od;
    m[7][7] := l;
    return ImmutableMatrix( F3, m );
end;

# the candidates of the GL_6(3) table (FS38_GLTables[6]) for T = <THg>, conjugated so that they contain <THg> as a
# Sylow 3-subgroup: a list of lists of generating matrices, and the row used (or [] and fail)
FS39_E7R4TableCandidates := function( THg )
    local r, gmat;
    for r in FS38_GLTables[6] do
        if not IsList( r.cands ) or Size( Group( r.Tmats ) ) <> 9 then continue; fi;
        gmat := FS38_ModuleConjugator( r.Tmats, THg );
        if gmat = fail then continue; fi;
        if IsBound( r.closures ) then Error( "e7r4: a closure row of the GL_6(3) table" ); fi;
        return [ List( r.cands, H -> List( H, m -> gmat^-1 * m * gmat ) ), r ];
    od;
    return [ [], fail ];
end;

# the Levi candidates Abar for a table candidate A1 (generators A1g): A1 x GL_1(3) and the graphs of the characters
# A1 -> GL_1(3) (as lists of generating 7 x 7 matrices)
FS39_E7R4LeviCandidates := function( A1g )
    local F3, A1, hom, Ab, res, N, chi;
    F3 := GF( 3 );
    A1 := Group( A1g );
    res := [ Concatenation( List( A1g, a -> FS39_E7R4Block( a, One( F3 ) ) ), [ FS39_E7R4Block( IdentityMat( 6, F3 ), -One( F3 ) ) ] ) ];
    # the subgroups of index at most 2 containing the derived subgroup: kernels of the characters
    hom := NaturalHomomorphismByNormalSubgroup( A1, DerivedSubgroup( A1 ) );
    Ab := Image( hom );
    for N in Filtered( NormalSubgroups( Ab ), N -> Index( Ab, N ) <= 2 ) do
        chi := a -> One( F3 ) * ( -1 )^( Number( [ 1 ], x -> not ImagesRepresentative( hom, a ) in N ) );
        Add( res, List( A1g, a -> FS39_E7R4Block( a, chi( a ) ) ) );
    od;
    return res;
end;

# the candidates for T = <tgens> (7 x 7 matrices over GF(3), row convention), as lists of generating matrices
FS39_E7R4CandidateMatrices := function( tgens )
    local F3, one, T, Bm, Zm, fls, pts, coeffs, f, Hm, c, Q, Qi, conj, Tp, THg, tab, levis, A1g, Ag, A, res, zc,
          U, Ugens, NH, Abig, Tpg, Tbar, CA, tr, aj, reps, OK, comps, Kc, TK, j, y, K, UT, nhyp, t0, diagH;
    F3 := GF( 3 ); one := One( F3 );
    t0 := Runtime();
    T := Group( tgens );
    # B = [V, T] (rows), Z = C_V(T) (rows)
    Bm := BaseMat( Concatenation( List( tgens, t -> t - t^0 ) ) );
    Zm := NullspaceMat( TransposedMat( Concatenation( List( tgens, t -> TransposedMat( t - t^0 ) ) ) ) );
    # the functionals vanishing on B (rows f with Bm * f^T = 0) and the hyperplanes H = ker f containing B
    fls := NullspaceMat( TransposedMat( Bm ) );
    pts := Filtered( Tuples( [ 0, 1, 2 ], Length( fls ) ), v -> ForAny( v, x -> x <> 0 ) and First( v, x -> x <> 0 ) = 1 );
    res := []; diagH := [];
    for coeffs in pts do
        f := ( coeffs * one ) * fls;
        Hm := NullspaceMat( TransposedMat( [ f ] ) );
        # a complement vector c: in C_V(T) if possible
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
        if ForAny( Tp, m -> ForAny( [ 1 .. 6 ], i -> m[i][7] <> Zero( F3 ) ) ) then Error( "e7r4: H is not T-invariant" ); fi;
        THg := List( Tp, m -> m{[ 1 .. 6 ]}{[ 1 .. 6 ]} );
        tab := FS39_E7R4TableCandidates( THg );
        if FS39_E7R4_VERBOSE then Print( "#e7r4 hyperplane ", coeffs, " c in C_V(T): ", zc <> fail, ", table candidates ", Length( tab[1] ), " (", Runtime() - t0, " ms)\n" ); fi;
        Add( diagH, [ coeffs, zc <> fail, Length( tab[1] ), List( Filtered( AsList( Group( THg ) ), x -> not IsOne( x ) ), FS38_JordanSig ) ] );
        if Length( tab[1] ) = 0 then continue; fi;
        levis := Concatenation( List( tab[1], FS39_E7R4LeviCandidates ) );
        if zc <> fail then
            # T lies in the Levi group (c in C_V(T)): the candidates are the Levi candidates themselves
            if ForAny( Tp, m -> ForAny( [ 1 .. 6 ], i -> m[7][i] <> Zero( F3 ) ) ) then Error( "e7r4: T not in the Levi group" ); fi;
            for Ag in levis do
                A := Group( Ag );
                if not IsSubset( A, Group( Tp ) ) then Error( "e7r4: T not in the Levi candidate" ); fi;
                Add( res, List( GeneratorsOfGroup( A ), m -> Qi * m * Q ) );
            od;
        else
            # the general lift (as in FS_RadicalCandidates)
            Ugens := [];
            for j in [ 1 .. 6 ] do
                y := MutableCopyMat( IdentityMat( 7, F3 ) );
                y[7][j] := one;
                Add( Ugens, ImmutableMatrix( F3, y ) );
            od;
            U := Group( Ugens );
            NH := Normalizer( GL( 6, 3 ), Group( THg ) );
            if FS39_E7R4_VERBOSE then Print( "#e7r4   N_GL6(T) of order ", Size( NH ), " (", Runtime() - t0, " ms)\n" ); fi;
            Abig := Group( Concatenation( Ugens, List( GeneratorsOfGroup( NH ), n -> FS39_E7R4Block( n, one ) ),
                                          [ FS39_E7R4Block( IdentityMat( 6, F3 ), -one ) ] ) );
            Tpg := Group( Tp );
            Tbar := Group( List( THg, m -> FS39_E7R4Block( m, one ) ) );
            UT := ClosureGroup( U, Tbar );
            CA := Normalizer( Abig, Tpg );
            tr := RightTransversal( Abig, ClosureGroup( CA, U ) );
            aj := List( tr, a -> a );
            reps := List( aj, a -> Tpg^a );
            if FS39_E7R4_VERBOSE then Print( "#e7r4   transversal ", Length( aj ), ", ", Length( levis ), " Levi candidates (", Runtime() - t0, " ms)\n" ); fi;
            for Ag in levis do
                OK := ClosureGroup( U, Group( Ag ) );
                comps := ComplementClassesRepresentatives( OK, U );
                if FS39_E7R4_VERBOSE then Print( "#e7r4     Levi candidate of order ", Size( Group( Ag ) ), ": ", Length( comps ), " complement classes (", Runtime() - t0, " ms)\n" ); fi;
                for Kc in comps do
                    TK := Intersection( Kc, UT );
                    if Size( TK ) <> 9 then Error( "e7r4: no Sylow subgroup of the complement over Tbar" ); fi;
                    for j in [ 1 .. Length( reps ) ] do
                        y := RepresentativeAction( U, TK, reps[j] );
                        if y = fail then continue; fi;
                        K := ( Kc^y )^( aj[j]^-1 );
                        if not IsSubset( K, Tpg ) then Error( "e7r4: T not in the lifted candidate" ); fi;
                        Add( res, List( GeneratorsOfGroup( K ), m -> Qi * m * Q ) );
                    od;
                od;
            od;
        fi;
    od;
    FS39_E7R4Diag.hyperplanes := diagH;
    FS39_E7R4Diag.time := Runtime() - t0;
    # remove duplicates (equal groups)
    A := [];
    for Ag in res do
        K := Group( Ag );
        if not ForAny( A, X -> Size( X ) = Size( K ) and X = K ) then Add( A, K ); fi;
    od;
    for K in A do
        if not IsSubset( K, T ) or Size( SylowSubgroup( K, 3 ) ) <> 9 then Error( "e7r4: T is not a Sylow subgroup of a candidate" ); fi;
    od;
    FS39_E7R4Diag.candidates := List( A, K -> [ Size( K ), StructureDescription( K ) ] );
    return List( A, K -> GeneratorsOfGroup( K ) );
end;

FS39_E7R4Candidates := function( S, P )
    local N, Tmat, nt, CT, pcgs, res, mats;
    if not FS39_USE_E7R4 then return fail; fi;
    if Size( P ) <> 3^7 or not IsElementaryAbelian( P ) then return fail; fi;
    N := Normalizer( S, P );
    if Index( N, P ) <> 9 then return fail; fi;
    Tmat := FS38_AutSMatrices( S, P, N );
    if Size( Tmat ) <> 9 or not IsElementaryAbelian( Tmat ) then return fail; fi;
    nt := Filtered( AsList( Tmat ), g -> not IsOne( g ) );
    if ForAny( nt, g -> FS38_JordanSig( g ) <> [ 4, 2, 0 ] ) then return fail; fi;
    CT := NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( Tmat ), t -> TransposedMat( t - t^0 ) ) ) ) );
    if Length( CT ) <> 3 then return fail; fi;
    res := [];
    pcgs := Pcgs( P );
    for mats in FS39_E7R4CandidateMatrices( GeneratorsOfGroup( Tmat ) ) do
        Add( res, List( mats, m -> GroupHomomorphismByImagesNC( P, P, pcgs,
            List( [ 1 .. 7 ], i -> PcElementByExponentsNC( pcgs, List( m[i], IntFFE ) ) ) ) ) );
    od;
    Info( InfoFusionSystems, 1, "E = 3^7 with Aut_S(E) = 3^2, all of T# of type J3 + J3 + J1, dim C_E(T) = 3: ", Length( res ),
          " automizer candidates through the T-invariant hyperplanes and the GL_6(3) table (e7r4.g, ", FS39_E7R4Diag.time, " ms)" );
    return res;
end;
