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

# used by FS39_Stage2Candidates (scripts/tables27.g) when true
if not IsBound( FS39_USE_A1 ) then FS39_USE_A1 := true; fi;
# (22 November 2026) the K_1 up to G_Phi-conjugacy from the orbits of N_{C(t)}(K_0) instead of pairwise
# conjugacy tests; false gives the earlier method (for the comparison in validation/pclass2_a1_norbits/)
# (switched on by default on 22 November 2026 after the comparisons in validation/pclass2_a1_norbits/:
# 36 candidates of 7 groups with the same closures; pc2fibre.509 and 510 in seconds instead of > 2 hours)
if not IsBound( FS39_A1_NORBITS ) then FS39_A1_NORBITS := true; fi;

# the t-closures of the matrix tm in GL(m, 3) (one per C(tm)-class), as lists of matrices
# containing tm, from the tables of ../order38; [] if there is none, fail if not tabulated
FS39_ClosuresInGL := function( tm )
    local m, F, one, row, g, gmat, res, H, K, Tp, Tm, n, Ctp, reps;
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
        # the tables list the candidates up to N(T)-conjugacy: with an element n inverting tm, the
        # closures up to C(tm)-conjugacy are the K and K^n, up to C(tm)-conjugacy
        n := RepresentativeAction( FS38_GLGroups[m], ImageElm( FS38_GLIso[m], tm ), ImageElm( FS38_GLIso[m], tm^-1 ) );
        if n = fail then Error( "FS39_ClosuresInGL: no element inverting t" ); fi;
        n := PreImagesRepresentative( FS38_GLIso[m], n );
        Ctp := Centralizer( FS38_GLGroups[m], ImageElm( FS38_GLIso[m], tm ) );
        res := Concatenation( res, List( res, K -> K^n ) );
        reps := [];
        for K in res do
            if not ForAny( reps, L -> Size( L ) = Size( K ) and IsConjugate( Ctp, Image( FS38_GLIso[m], L ), Image( FS38_GLIso[m], K ) ) ) then Add( reps, K ); fi;
        od;
        return List( reps, K -> Concatenation( [ tm ], GeneratorsOfGroup( K ) ) );
    od;
    if m <= 4 then return []; fi;     # (complete tables: T is not admissible)
    return fail;
end;

FS39_PClass2A1Closures := function( S, P )
    local F, h, outd, pcS, t, Om, pcOm, m, phiP, phiRows, f, tm, one, K0s, iso, Ct, ctgens, PhiSp, orb, reps, i, j, x, y, g, valid, NK, nkgens, todo, oi, kk,
          Y, K0, CK, K1s, K1, key, pcV, comp, cs, r, gensP, imgsOf, mkAut, Ugens, U, Kt, G, Ubar, Gbar, tP, tb, comps, Kc, tc,
          u, res, w, v, k, a, cnt, HO, K1p, Ctm, GPhi, t00, u0, KG, iso1, rels, ns, zw, Z1, B1, B1b, H1, im, coeffs, zs, vs, ok;
    if PClassPGroup( S ) <> 2 or Size( S ) / Size( P ) <> 3 or not IsNormal( S, P ) then return fail; fi;
    if IsElementaryAbelian( P ) then return fail; fi;
    t00 := Runtime();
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
    h := FS_AutHandle( P );
    outd := FS_OutData( P );
    Info( InfoFusionSystems, 2, "pclass2_a1.g: |Out(P)| = ", Size( outd.Mbar ) );
    tP := FS_AutSubgroup( h, [ ConjugatorAutomorphismNC( P, t ) ] );
    tP := First( GeneratorsOfGroup( tP ), x -> not IsOne( x ) );
    # G_Phi = the stabilizer of Phi(P) in C(tm), and H = the restriction to Omega of C_{Aut(P)}(t),
    # a subgroup of G_Phi.  The t-closures on Omega fixing Phi(P) pointwise are the g K_0 g^-1 (row
    # convention) with g in C(tm) and PhiSp g <= C_Omega(K_0); with the transversal element r of the
    # orbit point Y = PhiSp g, g lies in G_Phi r, so they are the G_Phi-conjugates of the K_1 = r K_0
    # r^-1 for the orbit points Y <= C_Omega(K_0).  Up to conjugation by H (conjugate closures on
    # Omega give closures conjugate under C_{Aut(P)}(t)) they are the s K_1 s^-1 for s in a set of
    # representatives of the double cosets H \ G_Phi / N_{G_Phi}(K_1), K_1 up to G_Phi-conjugacy.
    Ctm := Group( ctgens, one );
    if f > 0 then GPhi := Stabilizer( Ctm, PhiSp, OnSubspacesByCanonicalBasis ); else GPhi := Ctm; fi;
    HO := Group( List( GeneratorsOfGroup( Centralizer( h.model, tP ) ), x -> ImmutableMatrix( F,
              List( pcOm, w -> ExponentsOfPcElement( pcOm, ImagesRepresentative( h.from( x ), w ) ) ) * One( F ) ) ), one );
    if not IsSubgroup( GPhi, HO ) then Error( "pclass2_a1.g: the restriction of C_Aut(P)(t) is not in G_Phi" ); fi;
    Info( InfoFusionSystems, 2, "pclass2_a1.g: |G_Phi| = ", Size( GPhi ), ", |H| = ", Size( HO ) );
    K1s := [];
    for K0 in K0s do
        CK := NullspaceMat( TransposedMat( Concatenation( List( K0, M -> TransposedMat( M - one ) ) ) ) );
        CK := List( CK, ShallowCopy );
        K1p := [];      # the K_1 for this K_0, up to G_Phi-conjugacy
        Info( InfoFusionSystems, 3, "pclass2_a1.g: K_0 of order ", Size( Group( K0, one ) ), " (", Runtime() - t00, " ms)" );
        if FS39_A1_NORBITS then
            # (22 November 2026) K1_j = r_j K_0 r_j^-1 (r_j = reps[j], Y_j = orb[j] = PhiSp r_j) and K1_k are
            # G_Phi-conjugate if and only if Y_j and Y_k lie in one orbit of N = N_{C(tm)}(K_0) acting on
            # subspaces from the right: (K1_j)^g = K1_k (g in G_Phi) means r_j^-1 g r_k in N, and then
            # Y_j n = PhiSp g r_k = Y_k for n = r_j^-1 g r_k; conversely Y_j n = Y_k (n in N) gives
            # g = r_j n r_k^-1 with PhiSp g = PhiSp, i.e. g in G_Phi.  N maps the points Y <= C_Omega(K_0)
            # among themselves.  This replaces the pairwise conjugacy tests in G_Phi, which took more than
            # an hour for pc2fibre.509 (orbit of length 36).
            valid := Filtered( [ 1 .. Length( orb ) ], j -> f = 0 or RankMat( Concatenation( CK, orb[j] ) ) = Length( CK ) );
            NK := Normalizer( Ct, Group( List( K0, M -> ImageElm( iso, M ) ) ) );
            Info( InfoFusionSystems, 3, "pclass2_a1.g: N_{C(t)}(K_0) of order ", Size( NK ), ", ", Length( valid ), " points Y <= C_Omega(K_0) (", Runtime() - t00, " ms)" );
            nkgens := List( GeneratorsOfGroup( NK ), c -> PreImagesRepresentative( iso, c ) );
            todo := ShallowCopy( valid );
            while Length( todo ) > 0 do
                j := todo[1];
                # the N-orbit of Y_j (as indices into orb)
                oi := [ j ]; i := 1;
                while i <= Length( oi ) do
                    for g in nkgens do
                        y := List( orb[oi[i]] * g, ShallowCopy ); if Length( y ) > 0 then TriangulizeMat( y ); fi;
                        kk := Position( orb, y );
                        if kk = fail then Error( "pclass2_a1.g: N_{C(t)}(K_0) leaves the orbit of Phi(P)" ); fi;
                        if not kk in oi then Add( oi, kk ); fi;
                    od;
                    i := i + 1;
                od;
                if not IsSubset( valid, oi ) then Error( "pclass2_a1.g: N_{C(t)}(K_0) does not keep C_Omega(K_0)" ); fi;
                SubtractSet( todo, oi );
                g := reps[j];
                K1 := List( K0, M -> ImmutableMatrix( F, g * M * g^-1 ) );
                if K1[1] <> tm then Error( "pclass2_a1.g: t is not the first generator" ); fi;
                if ForAny( K1, M -> f > 0 and ForAny( PhiSp, v -> v * M <> v ) ) then Error( "pclass2_a1.g: Phi(P) is not fixed pointwise" ); fi;
                Add( K1p, K1 );
            od;
        else
        for j in [ 1 .. Length( orb ) ] do
            if f > 0 and RankMat( Concatenation( CK, orb[j] ) ) > Length( CK ) then continue; fi;
            g := reps[j];
            K1 := List( K0, M -> ImmutableMatrix( F, g * M * g^-1 ) );
            if K1[1] <> tm then Error( "pclass2_a1.g: t is not the first generator" ); fi;
            if ForAny( K1, M -> f > 0 and ForAny( PhiSp, v -> v * M <> v ) ) then Error( "pclass2_a1.g: Phi(P) is not fixed pointwise" ); fi;
            if not ForAny( K1p, L -> IsConjugate( GPhi, Group( L, one ), Group( K1, one ) ) ) then Add( K1p, K1 ); fi;
        od;
        fi;
        Info( InfoFusionSystems, 2, "pclass2_a1.g: ", Length( K1p ), " closures up to G_Phi-conjugacy for a closure of order ", Size( Group( K0, one ) ), " (", Runtime() - t00, " ms)" );
        for K1 in K1p do
            if Size( HO ) = Size( GPhi ) then Add( K1s, K1 ); continue; fi;
            Info( InfoFusionSystems, 3, "pclass2_a1.g: double cosets H \\ G_Phi / N(K_1) for |K_1| = ", Size( Group( K1, one ) ), " (", Runtime() - t00, " ms)" );
            if FS39_A1_NORBITS and Index( GPhi, HO ) <= 24 then
                # (22 November 2026) the representatives of the right cosets H s of H in G_Phi meet every
                # double coset H s N(K_1) (h s n K_1 n^-1 s^-1 h^-1 = h (s K_1 s^-1) h^-1), so they give
                # every class of conjugates s K_1 s^-1 under H, possibly more than once (only more
                # closures, which the conjugacy test in Out(P) below removes); the normalizer N_{G_Phi}(K_1)
                # in G_Phi took minutes for pc2fibre.510 (|G_Phi : H| = 3)
                for g in RightTransversal( GPhi, HO ) do
                    Add( K1s, List( K1, M -> ImmutableMatrix( F, g * M * g^-1 ) ) );
                od;
            else
            for x in DoubleCosetRepsAndSizes( GPhi, HO, Normalizer( GPhi, Group( K1, one ) ) ) do
                g := x[1];
                Add( K1s, List( K1, M -> ImmutableMatrix( F, g * M * g^-1 ) ) );
            od;
            fi;
        od;
    od;
    if Length( K1s ) = 0 then
        Info( InfoFusionSystems, 1, "pclass2_a1.g: no t-closure on Omega fixes Phi(P) pointwise: P is not essential" );
        return [];
    fi;
    Info( InfoFusionSystems, 2, "pclass2_a1.g: ", Length( K1s ), " closures on Omega fixing Phi(P) pointwise, up to C_Aut(P)(t)" );
    # lifting to Aut(P): generators Omega (pcOm) and representatives c_j of a basis of P/Omega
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
    # The automorphisms A(u, k) (k on Omega, c_j -> c_j w_j for u = (w_1, .., w_r) in Omega^r) satisfy
    # A(u, k) * A(u', k') = A(u k' + u', k k') (maps composed left to right, u k' = (w_j k')_j), so
    # they form a split extension U K_1 of U = { A(u, 1) } = Omega^r by K_1 = { A(0, k) }.  Its
    # complements are { A(z(k), k) } for the 1-cocycles z: K_1 -> Omega^r (z(ab) = z(a) b + z(b)),
    # up to U-conjugacy the classes in H^1(K_1, Omega)^r; conjugation by A(v, 1) changes z by the
    # coboundary k -> v - v k.  t acts on P as A(u_0, tm) with u_0 = (c_j^-1 c_j^t)_j, and the
    # complement of z contains a U-conjugate of it iff z(tm) - u_0 lies in the image of 1 - tm
    # (componentwise); the cocycles are computed from a presentation of K_1 (linear algebra over
    # GF(3), no large group is needed).
    u0 := List( cs, c -> ExponentsOfPcElement( pcOm, c^-1 * c^t ) * One( F ) );
    if ForAny( cs, c -> not c^-1 * c^t in Om ) then Error( "pclass2_a1.g: [P,t] is not in Omega" ); fi;
    if mkAut( tm, List( cs, c -> c^-1 * c^t ) ) <> ConjugatorAutomorphismNC( P, t ) then Error( "pclass2_a1.g: wrong model of t" ); fi;
    res := []; cnt := 0;
    for K1 in K1s do
        KG := Group( K1, one );
        iso1 := IsomorphismFpGroupByGenerators( KG, K1 );
        rels := List( RelatorsOfFpGroup( Range( iso1 ) ), LetterRepAssocWord );
        ns := Length( K1 );
        # the linear map z -> z(w) (z given by its values z_1, .., z_ns on the generators, a row of length
        # ns * m) for a word w (letter representation), as an (ns m) x m matrix
        zw := function( w )
            local A, l, i, g, Mi;
            A := NullMat( ns * m, m, F );
            for l in [ 1 .. Length( w ) ] do
                i := AbsInt( w[l] );
                # the product of the matrices of the letters after position l
                g := one;
                for Mi in w{[ l + 1 .. Length( w ) ]} do
                    if Mi > 0 then g := g * K1[Mi]; else g := g * K1[-Mi]^-1; fi;
                od;
                if w[l] > 0 then
                    A{[ (i-1)*m+1 .. i*m ]} := A{[ (i-1)*m+1 .. i*m ]} + g;
                else
                    A{[ (i-1)*m+1 .. i*m ]} := A{[ (i-1)*m+1 .. i*m ]} - K1[i]^-1 * g;
                fi;
            od;
            return A;
        end;
        # Z^1(K_1, Omega): rows z (length ns m) with z * zw( rel ) = 0 for all relators
        if Length( rels ) = 0 then
            Z1 := IdentityMat( ns * m, F );
        else
            Z1 := NullspaceMat( TransposedMat( Concatenation( List( rels, r -> TransposedMat( zw( r ) ) ) ) ) );
        fi;
        # B^1: the coboundaries of the basis vectors of Omega (generator i -> v - v K1[i])
        B1 := List( one, v -> Concatenation( List( K1, k -> v - v * k ) ) );
        B1b := List( B1, ShallowCopy ); if Length( B1b ) > 0 then TriangulizeMat( B1b ); fi;
        B1b := Filtered( B1b, v -> not IsZero( v ) );
        H1 := BaseSteinitzVectors( List( Z1, ShallowCopy ), B1b ).factorspace;     # representatives of Z^1 / B^1
        # the classes for Omega^r: a tuple of r elements of the span of H1 (coefficients in GF(3))
        im := List( one, v -> v - v * tm );                                       # 1 - tm on Omega (rows)
        Info( InfoFusionSystems, 2, "pclass2_a1.g: K_1 of order ", Size( KG ), ": dim H^1(K_1, Omega) = ", Length( H1 ), ", r = ", r,
              ", ", 3^( Length( H1 ) * r ), " coefficient tuples (", Runtime() - t00, " ms)" );
        for coeffs in Tuples( AsList( F ), Length( H1 ) * r ) do
            zs := List( [ 1 .. r ], j -> Sum( [ 1 .. Length( H1 ) ], l -> coeffs[(j-1)*Length( H1 )+l] * H1[l], Zero( F ) * [ 1 .. ns * m ] ) );
            # t is generator 1: the complement contains a conjugate of A(u_0, tm) iff z_j(tm) - u0_j lies in Omega (1 - tm)
            vs := [];
            ok := true;
            for j in [ 1 .. r ] do
                v := SolutionMat( im, u0[j] - zs[j]{[ 1 .. m ]} );
                if v = fail then ok := false; break; fi;
                Add( vs, v );
            od;
            if not ok then continue; fi;
            # conjugate by A(v, 1): z(k) -> z(k) + v - v k, so that z(tm) = u_0
            zs := List( [ 1 .. r ], j -> zs[j] + Concatenation( List( K1, k -> vs[j] - vs[j] * k ) ) );
            if ForAny( [ 1 .. r ], j -> zs[j]{[ 1 .. m ]} <> u0[j] ) then Error( "pclass2_a1.g: wrong conjugation" ); fi;
            a := List( [ 1 .. ns ], i -> mkAut( K1[i], List( [ 1 .. r ], j -> PcElementByExponentsNC( pcOm, List( zs[j]{[ (i-1)*m+1 .. i*m ]}, IntFFE ) ) ) ) );
            if a[1] <> ConjugatorAutomorphismNC( P, t ) then Error( "pclass2_a1.g: the first generator is not t" ); fi;
            Add( res, Image( outd.q, ClosureGroup( h.inn, FS_AutSubgroup( h, a ) ) ) );
            cnt := cnt + 1;
        od;
    od;
    tb := ImageElm( outd.q, tP );
    if ForAny( res, K -> not tb in K ) then Error( "pclass2_a1.g: t is not in a closure" ); fi;
    # (the conjugates of K_0 fixing Phi(P) pointwise give conjugate closures in Out(P) more often
    # than not: one per C_{Out(P)}(t)-class is kept)
    Info( InfoFusionSystems, 2, "pclass2_a1.g: ", cnt, " lifts (", Runtime() - t00, " ms)" );
    res := FS_DedupConjugates( res, Centralizer( outd.Mbar, tb ) );
    Info( InfoFusionSystems, 2, "pclass2_a1.g: ", Length( res ), " closures after the conjugacy test in Out(P) (", Runtime() - t00, " ms)" );
    res := List( res, Kc -> PreImage( outd.q, Kc ) );
    Info( InfoFusionSystems, 1, "pclass2_a1.g: |P| = ", Size( P ), ", Omega = Omega_1(Z(P))Phi(P) of rank ", m, ", |Phi(P)| = 3^", f,
          ": ", Length( K0s ), " t-closures in GL(", m, ",3), ", Length( K1s ), " fixing Phi(P) pointwise, ", cnt, " lifts, ", Length( res ), " closures in Out(P) up to conjugacy" );
    return rec( kind := "closures", closures := res, extra := [] );
end;
