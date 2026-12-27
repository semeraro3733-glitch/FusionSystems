#############################################################################
##
##  c9e5_orbits.g (14 December 2026, 10:50 UTC; conjugacy test 10:55 UTC): a second version of
##  FS39_C9E5CandidatesG6 of scripts/c9e5.g, read after it (C9E5FILE in
##  validation/p9_29515/stage2_c9e5.g).  The candidates in G6 are the same, up
##  to N_G6(T6)-conjugacy; three steps are done differently.
##
##  (1) Orbits.  W6 = N_G6(T6) permutes the T6-invariant lines and the
##      T6-invariant hyperplanes of U.  If w in W6 maps a line (hyperplane) L to
##      L', then Stab(L') = Stab(L)^w and T6^w = T6, so the candidates in
##      Stab(L') are the w-conjugates of those in Stab(L).  So one line and one
##      hyperplane of each W6-orbit suffice.  (Class 3, p9.89938: the orbits on
##      the 4 lines are {1}, {2,3,4} and on the 4 hyperplanes {1,3,4}, {2};
##      validation/p9_29515/dual3.out.)
##
##  (2) Duality.  tau: g -> (g^-1)^T is an automorphism of G6 = GL_1(3) x
##      GL_5(3) (block diagonal matrices).  For the hyperplane H = ker(x -> x v^T)
##      of U and g in Stab(H): (v g^-T)(h g)^T = v h^T = 0 for h in H, so
##      v g^-T lies in H^perp = <v>; thus tau(Stab(H)) = Stab(<v>), and
##      tau(T6) <= Stab(<v>).  FS_RadicalCandidates( G1, p, T ) is defined in
##      terms of the abstract pair (G1, T) (O_p(G1), the candidates of G1/O_p(G1)
##      with T O_p/O_p as a Sylow subgroup, and their lifts by complements), so
##      tau maps its result for ( Stab(<v>), tau(T6) ) onto a result for
##      ( Stab(H), T6 ).  The hyperplane stabilizers are computed this way: for
##      class 1 (p9.29515) the hyperplane took 4976 s against 13-943 s for the
##      lines, and for class 3 the first hyperplane had not finished after 80
##      minutes against about 4 minutes for each line.  Each mapped candidate is
##      checked: it stabilizes H and contains T6 as a Sylow 3-subgroup.
##
##  (3) Conjugacy test (10:55 UTC).  addc keeps one candidate of each
##      W6-conjugacy class.  In c9e5.g it calls RepresentativeAction( W6, K1, K2 )
##      on subgroups of the matrix group G6; GAP has no method for that case and
##      uses the orbit algorithm (the W6-orbit of K1 as a list of matrix groups,
##      compared by equality).  For class 3 (p9.89938) this took most of the
##      run: 166 min of CPU by 10:54 UTC, of which 17 min in
##      FS_RadicalCandidates.  Here the test is done in the faithful permutation
##      action of G6 on the 728 nonzero vectors of GF(3)^6 (an isomorphism onto
##      its image, compatible with conjugation), where RepresentativeAction on
##      permutation groups is a partition backtrack (ConjugatorPermGroup).  Two
##      W6-conjugate candidates have the same order and the same multiset of
##      orbit lengths on the vectors; only candidates with equal invariants are
##      compared.  The stored candidates go through the same test (they are
##      pairwise not conjugate, which is checked).
##
##  The diagnostics FS39_C9E5Diag.lines and .hyps get the orbit lengths as a
##  fifth entry; FS39_C9E5Diag.dedup has the number of conjugacy tests and
##  their time; the stored diag string says "orbits+duality".
##
FS39_C9E5CandidatesG6 := function( G6, T6, opts )
    local F3, one, cands, W6, addc, mods, M0, T0, g, M, N, c, CU, lines, v, G1, UT, comp, hyps, H, t0, e, X, tc,
          tau, Tp, orbs, o, pos, w, cH, K, vecs, hom, W6p, permc, inv, cp, nd;
    F3 := GF( 3 );
    one := One( F3 );
    cands := [];
    W6 := Normalizer( G6, T6 );
    # the W6-conjugacy test in the permutation action on the nonzero vectors (see (3) above)
    vecs := List( Filtered( AsList( FullRowSpace( F3, 6 ) ), x -> not IsZero( x ) ), x -> ImmutableVector( F3, x ) );
    hom := ActionHomomorphism( G6, vecs, OnRight );
    W6p := Group( List( GeneratorsOfGroup( W6 ), x -> ImagesRepresentative( hom, x ) ), () );
    if Size( W6p ) <> Size( W6 ) then Error( "c9e5: the action on the vectors is not faithful on W6" ); fi;
    permc := function( K )
        local Kp;
        Kp := Group( List( GeneratorsOfGroup( K ), x -> ImagesRepresentative( hom, x ) ), () );
        if Size( Kp ) <> Size( K ) then Error( "c9e5: the action on the vectors is not faithful on a candidate" ); fi;
        return Kp;
    end;
    inv := Kp -> [ Size( Kp ), Collected( List( Orbits( Kp, [ 1 .. Length( vecs ) ] ), Length ) ) ];
    cp := [];       # [ image in the permutation group, invariants ] for the entries of cands
    FS39_C9E5Diag.dedup := [ 0, 0 ];
    addc := function( list, src )
        local c, Kp, iv, i, found, t1;
        for c in list do
            if not IsSubset( c, T6 ) or FS_PPart( Size( c ), 3 ) <> 9 then Error( "c9e5: wrong candidate" ); fi;
            t1 := Runtime();
            Kp := permc( c );
            iv := inv( Kp );
            found := false;
            for i in [ 1 .. Length( cp ) ] do
                if cp[i][2] = iv then
                    FS39_C9E5Diag.dedup[1] := FS39_C9E5Diag.dedup[1] + 1;
                    if RepresentativeAction( W6p, cp[i][1], Kp ) <> fail then found := true; break; fi;
                fi;
            od;
            FS39_C9E5Diag.dedup[2] := FS39_C9E5Diag.dedup[2] + Runtime() - t1;
            if found then continue; fi;
            Add( cands, [ c, src ] );
            Add( cp, [ Kp, iv ] );
        od;
    end;
    # a stored computation for a conjugate of T6 (as in c9e5.g)
    tc := Runtime();
    for e in FS39_C9E5CacheList() do
        X := FS39_C9E5ConjugateT( Group( List( e.T, m -> ImmutableMatrix( F3, m * one ) ) ), T6 );
        if X <> fail then
            for c in e.cands do
                g := Group( List( c.gens, m -> ImmutableMatrix( F3, m * one )^X ), IdentityMat( 6, F3 ) );
                if Size( g ) <> c.order then Error( "c9e5: wrong order of a stored candidate" ); fi;
                addc( [ g ], Concatenation( c.src, " (stored for ", e.name, ")" ) );
            od;
            if Length( cands ) <> Length( e.cands ) then Error( "c9e5: stored candidates not distinct" ); fi;
            FS39_C9E5Diag.cache := [ e.name, Length( cands ), Runtime() - tc ];
            Info( InfoFusionSystems, 1, "c9e5.g: the ", Length( cands ), " candidates in G6 from the computation for ", e.name,
                  " (T6 conjugate, ", Runtime() - tc, " ms)" );
            return cands;
        fi;
    od;
    # (a) M11 (as in c9e5.g)
    FS39_C9E5Diag.m11 := [];
    for mods in FS39_M11Modules5() do
        t0 := Runtime();
        M0 := Group( List( mods, m -> FS39_C9E5Block( one, m ) ) );
        if Size( M0 ) <> 7920 then Error( "c9e5: M11 expected" ); fi;
        T0 := SylowSubgroup( M0, 3 );
        g := FS39_C9E5ConjugateT( T0, T6 );
        if g = fail then
            Add( FS39_C9E5Diag.m11, [ "T not conjugate to a Sylow subgroup of this M11", Runtime() - t0 ] );
            continue;
        fi;
        M := M0^g;
        N := FS39_C9E5NormalizerM11( M );
        c := FS_CandidatesInGroup( N, 3, T6, false, opts );
        Add( FS39_C9E5Diag.m11, [ Size( N ), Length( c ), Runtime() - t0 ] );
        addc( c, "M11" );
    od;
    # (b) one T6-invariant line of U in each W6-orbit
    CU := NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( T6 ), t -> TransposedMat( t - t^0 ) ) ) ) );
    lines := Filtered( NormedRowVectors( VectorSpace( F3, CU, Zero( CU[1] ) ) ), x -> IsZero( x[1] ) );
    orbs := Orbits( W6, lines, OnLines );
    if Sum( orbs, Length ) <> Length( lines ) then Error( "c9e5: W6 does not permute the T6-invariant lines" ); fi;
    FS39_C9E5Diag.lines := [];
    for o in orbs do
        pos := Minimum( List( o, x -> Position( lines, x ) ) );
        v := lines[pos];
        t0 := Runtime();
        G1 := Stabilizer( G6, v, OnLines );
        c := FS_RadicalCandidates( G1, 3, T6, opts );
        if c = fail then Error( "c9e5: O_3 of a line stabilizer is trivial" ); fi;
        Add( FS39_C9E5Diag.lines, [ v, Size( G1 ), Length( c ), Runtime() - t0, Length( o ) ] );
        addc( c, "line" );
    od;
    # (c) [U, T6], the hyperplanes of U containing it, one in each W6-orbit, by duality
    UT := Concatenation( List( GeneratorsOfGroup( T6 ), t -> List( [ 2 .. 6 ], i -> IdentityMat( 6, F3 )[i] * ( t - t^0 ) ) ) );
    UT := Filtered( UT, x -> not IsZero( x ) );
    if Length( UT ) > 0 then UT := BaseMat( UT ); fi;
    if Length( UT ) = 0 then
        comp := IdentityMat( 5, F3 );
    else
        comp := NullspaceMat( TransposedMat( List( UT, x -> x{[ 2 .. 6 ]} ) ) );
    fi;
    if Length( comp ) = 0 then comp := []; else comp := NormedRowVectors( VectorSpace( F3, comp ) ); fi;
    hyps := [];
    for v in comp do
        H := List( NullspaceMat( TransposedMat( [ v ] ) ), x -> Concatenation( [ Zero( F3 ) ], x ) );
        H := MutableCopyMat( H );
        TriangulizeMat( H );
        Add( hyps, ImmutableMatrix( F3, H ) );
    od;
    tau := x -> ImmutableMatrix( F3, TransposedMat( x^-1 ) );
    Tp := Group( List( GeneratorsOfGroup( T6 ), tau ), One( G6 ) );
    orbs := Orbits( W6, hyps, OnSubspacesByCanonicalBasis );
    if Sum( orbs, Length ) <> Length( hyps ) then Error( "c9e5: W6 does not permute the T6-invariant hyperplanes" ); fi;
    FS39_C9E5Diag.hyps := [];
    for o in orbs do
        pos := Minimum( List( o, x -> Position( hyps, x ) ) );
        H := hyps[pos];
        w := ImmutableVector( F3, Concatenation( [ Zero( F3 ) ], comp[pos] ) );
        t0 := Runtime();
        G1 := Stabilizer( G6, w, OnLines );        # = tau( Stab( H ) )
        c := FS_RadicalCandidates( G1, 3, Tp, opts );
        if c = fail then Error( "c9e5: O_3 of a hyperplane stabilizer is trivial" ); fi;
        cH := List( c, K -> Group( List( GeneratorsOfGroup( K ), tau ), One( G6 ) ) );
        for K in cH do
            if not IsSubset( K, T6 ) or FS_PPart( Size( K ), 3 ) <> 9
               or ForAny( GeneratorsOfGroup( K ), x -> OnSubspacesByCanonicalBasis( H, x ) <> H ) then
                Error( "c9e5: a candidate obtained by duality does not stabilize H or does not contain T6 as a Sylow subgroup" );
            fi;
        od;
        Add( FS39_C9E5Diag.hyps, [ Size( G1 ), Length( cH ), Runtime() - t0, Length( o ) ] );
        addc( cH, "hyperplane" );
    od;
    FS39_C9E5CacheSave( T6, cands, Concatenation( "orbits+duality; m11 ", String( FS39_C9E5Diag.m11 ), " lines ",
                        String( List( FS39_C9E5Diag.lines, x -> x{[ 2 .. 5 ]} ) ), " hyps ", String( FS39_C9E5Diag.hyps ), " dedup ", String( FS39_C9E5Diag.dedup ) ) );
    return cands;
end;
