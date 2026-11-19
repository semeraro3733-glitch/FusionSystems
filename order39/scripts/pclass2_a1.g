#############################################################################
##
##  pclass2_a1.g   t-closures for a normal subgroup P of index 3 of a group S
##                 of p-class 2 which is not elementary abelian
##                 (../pclass2/notes.md, Lemmas 1, 3, 7).
##
##  Let F be a saturated fusion system on S, P an F-essential subgroup of
##  index 3, T = Out_S(P) = <t>, X = Out_F(P), K = O^{3'}(X) (the t-closure
##  of X: K = <t^K>, |K|_3 = 3, O_3(K) = 1).  Put
##      Omega = Omega_1(Z(P)) Phi(P),
##  an elementary abelian characteristic subgroup of P (Phi(P) <= Phi(S) <=
##  Z(S), so Phi(P) <= Z(P) is elementary abelian, and Omega <= Z(P)); its
##  image in V_P = P/Phi(P) is the subspace R = rad(c_P) meet ker(q_P) of
##  Lemma 7.  By Lemma 7, K acts trivially on V_P/R = P/Omega and on Phi(P).
##  The automorphisms of P acting trivially on Omega and on P/Omega form an
##  elementary abelian 3-group U (x -> x phi(x), phi in Hom(P/Omega, Omega),
##  as Omega is central and contains P' and the cubes), so K acts faithfully
##  on Omega (K meets U trivially, as O_3(K) = 1), and its image K_Omega is a
##  t-closure of t_Omega (the action of t on Omega) in GL(Omega) which fixes
##  Phi(P) pointwise.
##
##  Conversely, every element k of GL(Omega) fixing Phi(P) pointwise is the
##  restriction of automorphisms of P acting trivially on P/Omega: with
##  representatives c_1, .., c_r of a basis of P/Omega, the map fixing the
##  c_j and acting as k on Omega preserves all relations (the commutators
##  [c_i, c_j] and the cubes c_j^3 lie in Phi(P), which k fixes).  The
##  preimage of K_Omega in this group of lifts is U K_Omega, and K is a
##  complement to U in it containing t (up to conjugation).
##
##  So the closures are found as follows:
##   * the t-closures K_0 of t_Omega in GL(Omega), one per C(t_Omega)-class:
##     from the GL_m(3) tables of ../order38 (m = dim Omega <= 6; for m <= 4
##     the closures <T^H> of the candidates H of the complete tables);
##   * their C(t_Omega)-conjugates fixing Phi(P) pointwise: K_0^g with g in
##     C(t_Omega) mapping Phi(P) into C_Omega(K_0) (all such g, up to the
##     subspaces they produce);
##   * for each such K_1, the complements of U/Inn(P) in (U K_1)/Inn(P) in
##     Out(P) which contain the image of t (up to conjugation by U).
##  The result is returned as closures (rec( kind := "closures" )): the
##  package forms the candidates A = K Q with the Borel data, as for the
##  tables.  Returns fail when the method does not apply (S not of p-class
##  2, |S:P| <> 3, P elementary abelian, dim Omega > 6 without a table, or
##  a check fails), and [] when P cannot be essential (t trivial on Omega:
##  then K would act trivially on Omega and on P/Omega).
##  (From 19 November 2026.)
##

# the t-closures of the matrix tm in GL(m, 3) (one per C(tm)-class), as lists of matrices
# containing tm, from the tables of ../order38; [] if there is none, fail if not tabulated
FS39_ClosuresInGL := function( tm )
    local m, F, one, row, g, gmat, res, H, K, Tp, Tm;
    F := GF( 3 ); m := Length( tm ); one := IdentityMat( m, F );
    if m < 2 or m > 6 or not IsBound( FS38_GLTables[m] ) then return fail; fi;
    Tm := Group( [ tm ], one );
    for row in FS38_GLTables[m] do
        if Size( row.T ) <> 3 then continue; fi;
        if m >= 5 then
            if not IsBound( row.closures ) then continue; fi;
            gmat := FS38_CyclicConjugator( row.Tmats[1], tm );
            if gmat = fail then continue; fi;
            return List( row.closures, H -> Concatenation( [ tm ], List( H, M -> gmat^-1 * M * gmat ) ) );
        fi;
        Tp := Image( FS38_GLIso[m], Tm );
        g := RepresentativeAction( FS38_GLGroups[m], row.T, Tp );
        if g = fail then continue; fi;
        gmat := PreImagesRepresentative( FS38_GLIso[m], g );
        res := [];
        for H in row.cands do
            H := Group( List( H, M -> gmat^-1 * M * gmat ), one );
            if not tm in H then Error( "FS39_ClosuresInGL: t is not in the candidate" ); fi;
            K := NormalClosure( H, Tm );
            if not ForAny( res, L -> Size( L ) = Size( K ) and L = K ) then Add( res, K ); fi;
        od;
        return List( res, K -> Concatenation( [ tm ], GeneratorsOfGroup( K ) ) );
    od;
    if m <= 4 then return []; fi;     # (complete tables: T is not admissible)
    return fail;
end;

FS39_PClass2A1Closures := function( S, P )
    local F, h, outd, pcS, t, Om, pcOm, m, phiP, phiRows, f, tm, one, K0s, iso, Ct, ctgens, PhiSp, orb, reps, i, j, x, y, g,
          Y, K0, CK, K1s, K1, key, pcV, comp, cs, r, gensP, imgsOf, mkAut, Ugens, U, Kt, G, Ubar, Gbar, tP, tb, comps, Kc, tc,
          u, res, w, v, k, a, cnt;
    if PClassPGroup( S ) <> 2 or Size( S ) / Size( P ) <> 3 or not IsNormal( S, P ) then return fail; fi;
    if IsElementaryAbelian( P ) then return fail; fi;
    F := GF( 3 );
    Om := ClosureGroup( Omega( Centre( P ), 3 ), FrattiniSubgroup( P ) );
    if not IsElementaryAbelian( Om ) or not IsSubset( Centre( P ), Om ) then return fail; fi;
    pcOm := Pcgs( Om ); m := Length( pcOm );
    if m > 6 then return fail; fi;
    one := IdentityMat( m, F );
    t := First( GeneratorsOfGroup( S ), x -> not x in P );
    # the action of t on Omega (row convention: row i = exponents of pcOm[i]^t)
    tm := ImmutableMatrix( F, List( pcOm, x -> ExponentsOfPcElement( pcOm, x^t ) ) * One( F ) );
    if IsOne( tm ) then
        Info( InfoFusionSystems, 1, "pclass2_a1.g: t acts trivially on Omega_1(Z(P))Phi(P): P is not essential" );
        return [];
    fi;
    phiRows := List( Pcgs( FrattiniSubgroup( P ) ), x -> ExponentsOfPcElement( pcOm, x ) * One( F ) );
    PhiSp := List( phiRows, ShallowCopy ); if Length( PhiSp ) > 0 then TriangulizeMat( PhiSp ); fi;
    PhiSp := Filtered( PhiSp, v -> not IsZero( v ) );
    f := Length( PhiSp );
    K0s := FS39_ClosuresInGL( tm );
    if K0s = fail then return fail; fi;
    Info( InfoFusionSystems, 2, "pclass2_a1.g: ", Length( K0s ), " t-closures of t on Omega (rank ", m, ")" );
    if Length( K0s ) = 0 then
        Info( InfoFusionSystems, 1, "pclass2_a1.g: t on Omega (dim ", m, ") has no t-closure in GL(", m, ",3): P is not essential" );
        return [];
    fi;
    # C(tm) in GL(m,3), and the orbit of PhiSp under it, with transversal elements
    iso := FS38_GLIso[m];
    Ct := Centralizer( FS38_GLGroups[m], ImageElm( iso, tm ) );
    ctgens := List( GeneratorsOfGroup( Ct ), c -> PreImagesRepresentative( iso, c ) );
    if f = 0 then
        orb := [ [] ]; reps := [ one ];
    else
        orb := [ PhiSp ]; reps := [ one ];
        i := 1;
        while i <= Length( orb ) do
            for g in ctgens do
                y := List( orb[i] * g, ShallowCopy ); TriangulizeMat( y );
                if not y in orb then Add( orb, y ); Add( reps, reps[i] * g ); fi;
            od;
            i := i + 1;
        od;
    fi;
    Info( InfoFusionSystems, 2, "pclass2_a1.g: orbit of Phi(P) under C(t) of length ", Length( orb ) );
    # K_1 = g K_0 g^-1 for the g with PhiSp g <= C_Omega(K_0) (row convention: then K_1 fixes PhiSp pointwise)
    K1s := [];
    for K0 in K0s do
        CK := NullspaceMat( TransposedMat( Concatenation( List( K0, M -> TransposedMat( M - one ) ) ) ) );
        CK := List( CK, ShallowCopy );
        for j in [ 1 .. Length( orb ) ] do
            if f > 0 and RankMat( Concatenation( CK, orb[j] ) ) > Length( CK ) then continue; fi;
            g := reps[j];
            K1 := List( K0, M -> ImmutableMatrix( F, g * M * g^-1 ) );
            if K1[1] <> tm then Error( "pclass2_a1.g: t is not the first generator" ); fi;
            if f > 0 and ForAny( K1, M -> PhiSp * M <> PhiSp ) then Error( "pclass2_a1.g: Phi(P) is not fixed" ); fi;
            if ForAny( K1, M -> f > 0 and ForAny( PhiSp, v -> v * M <> v ) ) then Error( "pclass2_a1.g: Phi(P) is not fixed pointwise" ); fi;
            if not ForAny( K1s, L -> Group( L ) = Group( K1 ) ) then Add( K1s, K1 ); fi;
        od;
    od;
    if Length( K1s ) = 0 then
        Info( InfoFusionSystems, 1, "pclass2_a1.g: no t-closure on Omega fixes Phi(P) pointwise: P is not essential" );
        return [];
    fi;
    # lifting to Aut(P): generators Omega (pcOm) and representatives c_j of a basis of P/Omega
    Info( InfoFusionSystems, 2, "pclass2_a1.g: ", Length( K1s ), " closures on Omega fixing Phi(P) pointwise" );
    h := FS_AutHandle( P );
    outd := FS_OutData( P );
    Info( InfoFusionSystems, 2, "pclass2_a1.g: |Out(P)| = ", Size( outd.Mbar ) );
    pcV := InducedPcgs( Pcgs( S ), P ) mod InducedPcgs( Pcgs( S ), Om );
    cs := AsList( pcV );
    r := Length( cs );
    gensP := Concatenation( AsList( pcOm ), cs );
    if Size( Group( gensP ) ) <> Size( P ) then Error( "pclass2_a1.g: wrong generators" ); fi;
    # the automorphism acting as the matrix k on Omega and mapping c_j to c_j w_j
    mkAut := function( k, ws )
        local imgs, a;
        imgs := Concatenation( List( [ 1 .. m ], i -> PcElementByExponentsNC( pcOm, List( k[i], IntFFE ) ) ),
                               List( [ 1 .. r ], j -> cs[j] * ws[j] ) );
        a := GroupHomomorphismByImages( P, P, gensP, imgs );
        if a = fail or not IsBijective( a ) then Error( "pclass2_a1.g: the lift is not an automorphism" ); fi;
        return a;
    end;
    Ugens := [];
    for j in [ 1 .. r ] do
        for x in pcOm do
            Add( Ugens, mkAut( one, List( [ 1 .. r ], l -> function() if l = j then return x; else return One( P ); fi; end() ) ) );
        od;
    od;
    U := FS_AutSubgroup( h, Ugens );
    if not IsSubset( U, h.inn ) then Error( "pclass2_a1.g: Inn(P) is not in U" ); fi;
    tP := FS_AutSubgroup( h, [ ConjugatorAutomorphismNC( P, t ) ] );
    tP := First( GeneratorsOfGroup( tP ), x -> not IsOne( x ) );
    Ubar := Image( outd.q, U );
    tb := ImageElm( outd.q, tP );
    res := []; cnt := 0;
    for K1 in K1s do
        Kt := FS_AutSubgroup( h, List( K1, k -> mkAut( k, List( [ 1 .. r ], l -> One( P ) ) ) ) );
        G := ClosureGroup( U, Kt );
        if Size( G ) <> Size( U ) * Size( Group( K1 ) ) then Error( "pclass2_a1.g: |U K| is wrong" ); fi;
        if not tP in G then Error( "pclass2_a1.g: t is not in U K" ); fi;
        Gbar := Image( outd.q, G );
        comps := ComplementClassesRepresentatives( Gbar, Ubar );
        for Kc in comps do
            tc := First( AsList( Kc ), x -> x * tb^-1 in Ubar );
            if tc = fail then Error( "pclass2_a1.g: no element over t" ); fi;
            u := RepresentativeAction( Ubar, tc, tb );
            if u = fail then continue; fi;
            Kc := Kc^u;
            if not tb in Kc then Error( "pclass2_a1.g: conjugation failed" ); fi;
            Add( res, Kc );
            cnt := cnt + 1;
        od;
    od;
    # (the conjugates of K_0 fixing Phi(P) pointwise give conjugate closures in Out(P) more often
    # than not: one per C_{Out(P)}(t)-class is kept)
    res := FS_DedupConjugates( res, Centralizer( outd.Mbar, tb ) );
    res := List( res, Kc -> PreImage( outd.q, Kc ) );
    Info( InfoFusionSystems, 1, "pclass2_a1.g: |P| = ", Size( P ), ", Omega = Omega_1(Z(P))Phi(P) of rank ", m, ", |Phi(P)| = 3^", f,
          ": ", Length( K0s ), " t-closures in GL(", m, ",3), ", Length( K1s ), " fixing Phi(P) pointwise, ", cnt, " lifts, ", Length( res ), " closures in Out(P) up to conjugacy" );
    return rec( kind := "closures", closures := res, extra := [] );
end;
