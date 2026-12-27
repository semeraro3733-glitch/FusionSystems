#############################################################################
##
##  pclass2_a2.g   Automizer candidates for a normal subgroup P of index 9 of a
##                 group S of p-class 2 with Out_S(P) = 3^2 (../pclass2/notes.md,
##                 Lemmas 4, 6, 8).
##
##  If P is essential in a saturated fusion system F on S, then (Lemma 8) P = N x C
##  with N = [P, D~] elementary abelian of order 81 and C = C_P(D~), where D~ lifts
##  D = O_{3'}(K), K = O^{3'}(Out_F(P)); by Lemma 4 the module [P/Phi(P), K] is a
##  natural SL_2(9)-module and K acts trivially on the rest (the proof of Lemma 6), so
##  N is central in P, T = Out_S(P) acts on N as a Sylow 3-subgroup of SL_2(9), and
##  T acts on C by inner automorphisms (the image of the perfect group K in Out(C)
##  lies in the 3-group acting trivially on C/Phi(C), so it is trivial).  Out_F(P)
##  preserves N and C (after conjugation, as it normalizes D~ modulo Inn(P)), so
##      Out_F(P) <= GL(N) x Out(C),
##  a subdirect product (Goursat) of a subgroup H of GL(N) with T as Sylow 3-subgroup
##  and a strongly 3-embedded subgroup (the look-up table of ../order38 for GL_4(3))
##  and a 3'-subgroup Y of Out(C), over isomorphic quotients H/H0 = Y/Y0 with H0
##  containing O^{3'}(H).  Any two decompositions P = N x C of this kind are
##  conjugate under a central automorphism of P commuting with Aut_S(P)
##  (Remak-Krull-Schmidt for groups with operators), so one decomposition suffices.
##
##  FS39_PClass2A2Candidates( S, P ) returns these candidates (lists of
##  automorphisms of P), [] if P has no such decomposition (then P is not
##  essential), or fail if it does not apply (S not of p-class 2, or |S : P| <> 9).
##

# the row space of a list of vectors (as a list of basis vectors in echelon form)
FS39_RowSpace := function( vecs, d )
    local m;
    if Length( vecs ) = 0 then return []; fi;
    m := MutableCopyMat( vecs );
    TriangulizeMat( m );
    return Filtered( m, v -> not IsZero( v ) );
end;

FS39_PClass2A2Candidates := function( S, P )
    local F, sgens, Phi, pcV, dV, actV, mats, TV, one, VT, CT, t, m, cmpls, Cbar, C, O, pcO, dO, ok, s, aut,
          pcQ, piO, OC, solveSection, sec, Nmat, N, nb, TN, Tp, row, g, gmat, Hs, AC, InnC, natC, OutC, Ys,
          res, H, K, H0s, H0, Y, Y0s, Y0, QH, QY, natH, natY, isos, theta, a, gensX, h, y, gensP, mkAut, autsInn,
          basisCT, comp, coeffs, i, j, k, x, inner, cand, autC, liftY, ninv, NTp, Hp, NHp, NY, AH, AY, key, keys, seen, reps, orb, th;
    if PClassPGroup( S ) <> 2 or Size( S ) / Size( P ) <> 9 or not IsNormal( S, P ) then return fail; fi;
    F := GF( 3 );
    sgens := GeneratorsOfGroup( S );
    # --- the module V_P = P/Phi(P) for T = S/P
    Phi := FrattiniSubgroup( P );
    pcV := InducedPcgs( Pcgs( S ), P ) mod InducedPcgs( Pcgs( S ), Phi );
    dV := Length( pcV );
    actV := s -> ImmutableMatrix( F, List( pcV, x -> ExponentsOfPcElement( pcV, x^s ) ) * One( F ) );
    mats := List( sgens, actV );
    one := IdentityMat( dV, F );
    TV := Group( mats, one );
    if Size( TV ) <> 9 then return []; fi;              # Out_S(P) not faithful on V_P: P is not radical
    VT := FS39_RowSpace( Concatenation( List( mats, m -> m - one ) ), dV );
    if Length( VT ) <> 2 then return []; fi;
    for t in Elements( TV ) do
        if IsOne( t ) then continue; fi;
        if not IsZero( ( t - one )^2 ) or RankMat( t - one ) <> 2 or FS39_RowSpace( Concatenation( VT, t - one ), dV ) <> VT then
            return [];
        fi;
    od;
    CT := NullspaceMat( TransposedMat( Concatenation( List( mats, m -> TransposedMat( m - one ) ) ) ) );
    # (CT = the vectors v with v (m - 1) = 0 for all m: the fixed space C_{V_P}(T))
    CT := FS39_RowSpace( List( CT, ShallowCopy ), dV );
    if Length( CT ) <> dV - 2 then return []; fi;
    # --- the complements Cbar of VT in CT; for each, C = its preimage, and a T-invariant
    #     complement N of C in Omega_1(Z(P))
    basisCT := BaseSteinitzVectors( CT, VT ).factorspace;     # a complement of VT in CT
    O := Omega( Center( P ), 3 );
    pcO := Pcgs( O ); dO := Length( pcO );
    N := fail;
    for coeffs in Tuples( AsList( F ), 2 * Length( basisCT ) ) do
        # Cbar spanned by basisCT[i] + (coefficients times the basis of VT)
        Cbar := List( [ 1 .. Length( basisCT ) ], i -> basisCT[i] + coeffs[2*i-1] * VT[1] + coeffs[2*i] * VT[2] );
        C := ClosureGroup( Phi, List( Cbar, v -> PcElementByExponents( pcV, List( v, IntFFE ) ) ) );
        # T must act on C by inner automorphisms of C
        ok := true;
        for s in sgens do
            aut := GroupHomomorphismByImagesNC( C, C, GeneratorsOfGroup( C ), List( GeneratorsOfGroup( C ), c -> c^s ) );
            if not IsInnerAutomorphism( aut ) then ok := false; break; fi;
        od;
        if not ok then continue; fi;
        # pi: O -> P/C; a T-equivariant section with image N
        pcQ := InducedPcgs( Pcgs( S ), P ) mod InducedPcgs( Pcgs( S ), C );
        if Length( pcQ ) <> 4 then continue; fi;
        piO := List( pcO, o -> ExponentsOfPcElement( pcQ, o ) * One( F ) );     # dO x 4
        if RankMat( piO ) <> 4 then continue; fi;                                  # O C <> P
        # T on O (dO x dO) and on P/C (4 x 4), row convention
        sec := fail;
        solveSection := function()
            local s0, ker, unknowns, eqs, rhs, tO, tQ, sol, hmat, l, r, c, e, M, b, Avec, kdim;
            # s0: a right inverse of piO (4 x dO with s0 * piO = identity)
            s0 := List( IdentityMat( 4, F ), v -> SolutionMat( piO, v ) );
            ker := NullspaceMat( piO );                                             # basis of O meet C (rows, length dO)
            kdim := Length( ker );
            # s = s0 + h * ker, h a 4 x kdim matrix of unknowns; equivariance: tQ * s = s * tO
            eqs := []; rhs := [];
            for c in sgens do
                tO := List( pcO, o -> ExponentsOfPcElement( pcO, o^c ) ) * One( F );
                tQ := List( pcQ, q -> ExponentsOfPcElement( pcQ, q^c ) ) * One( F );
                # tQ (s0 + h ker) - (s0 + h ker) tO = 0  <=>  tQ h ker - h ker tO = s0 tO - tQ s0
                M := s0 * tO - tQ * s0;
                for r in [ 1 .. 4 ] do
                    for l in [ 1 .. dO ] do
                        # coefficient of h[a][b] in entry (r, l) of tQ h ker - h ker tO
                        Add( eqs, List( [ 1 .. 4 * kdim ], function( idx )
                            local a, b;
                            a := QuoInt( idx - 1, kdim ) + 1; b := RemInt( idx - 1, kdim ) + 1;
                            return tQ[r][a] * ker[b][l] - ( function() if a = r then return ( ker[b] * tO )[l]; else return Zero( F ); fi; end )();
                        end ) );
                        Add( rhs, M[r][l] );
                    od;
                od;
            od;
            if kdim = 0 then
                if ForAll( rhs, IsZero ) then return s0; else return fail; fi;
            fi;
            sol := SolutionMat( TransposedMat( eqs ), rhs );
            if sol = fail then return fail; fi;
            hmat := List( [ 1 .. 4 ], a -> sol{[ ( a - 1 ) * kdim + 1 .. a * kdim ]} );
            return s0 + hmat * ker;
        end;
        sec := solveSection();
        if sec = fail then continue; fi;
        N := List( sec, v -> PcElementByExponents( pcO, List( v, IntFFE ) ) );       # a basis of N (4 elements of O)
        break;
    od;
    if N = fail then
        Info( InfoFusionSystems, 1, "pclass2_a2.g: P (order ", Size( P ), ") has no decomposition N x C: not essential" );
        return [];
    fi;
    # --- T on N (row convention, basis N) and the GL_4(3) table
    nb := N;
    TN := List( sgens, s -> ImmutableMatrix( F, List( nb, x -> ExponentsOfPcElement( pcO, x^s ) * One( F ) ) ) );
    # express in the basis nb: coordinates of the images w.r.t. nb
    ninv := List( nb, x -> ExponentsOfPcElement( pcO, x ) * One( F ) );               # 4 x dO
    TN := List( TN, m -> List( m, v -> SolutionMat( ninv, v ) ) );
    TN := List( TN, m -> ImmutableMatrix( F, m ) );
    Tp := Image( FS38_GLIso[4], Group( TN, IdentityMat( 4, F ) ) );
    Hs := fail;
    for row in FS38_GLTables[4] do
        if Size( row.T ) <> 9 or Length( row.cands ) = 0 then continue; fi;
        g := RepresentativeAction( FS38_GLGroups[4], row.T, Tp );
        if g = fail then continue; fi;
        gmat := PreImagesRepresentative( FS38_GLIso[4], g );
        Hs := List( row.cands, H -> Group( List( H, m -> gmat^-1 * m * gmat ), IdentityMat( 4, F ) ) );
        break;
    od;
    if Hs = fail then
        Info( InfoFusionSystems, 1, "pclass2_a2.g: T on N is not in the GL_4(3) table: not essential" );
        return [];
    fi;
    # --- Out(C) and its 3'-subgroups
    AC := AutomorphismGroup( C );
    InnC := InnerAutomorphismsAutomorphismGroup( AC );
    natC := NaturalHomomorphismByNormalSubgroup( AC, InnC );
    OutC := Image( natC );
    Ys := Filtered( List( ConjugacyClassesSubgroups( OutC ), Representative ), Y -> Size( Y ) mod 3 <> 0 );
    # --- automorphisms of P = N x C from (matrix on N, automorphism of C)
    gensP := Concatenation( nb, GeneratorsOfGroup( C ) );
    mkAut := function( hmat, b )
        local imgs;
        imgs := Concatenation( List( [ 1 .. 4 ], i -> Product( [ 1 .. 4 ], j -> nb[j]^IntFFE( hmat[i][j] ) ) ),
                               List( GeneratorsOfGroup( C ), c -> ImagesRepresentative( b, c ) ) );
        return GroupHomomorphismByImagesNC( P, P, gensP, imgs );
    end;
    autsInn := List( GeneratorsOfGroup( C ), c -> ConjugatorAutomorphismNC( P, c ) );
    liftY := y -> PreImagesRepresentative( natC, y );
    # --- Goursat, up to conjugation by N_{GL(N)}(T_N) x Out(C) (which preserves the
    #     decomposition and normalizes T): H runs through the table (up to N(T_N)),
    #     Y through the classes of 3'-subgroups of Out(C); the normal subgroups H0, Y0
    #     up to the normalizers of H and Y, the isomorphisms theta: H/H0 -> Y/Y0 up to
    #     the automorphisms induced by the stabilizers of H0 and Y0
    NTp := Normalizer( FS38_GLGroups[4], Tp );
    res := [];
    for H in Hs do
        Hp := Image( FS38_GLIso[4], H );
        NHp := Normalizer( NTp, Hp );
        K := NormalClosure( H, Group( TN, IdentityMat( 4, F ) ) );
        H0s := Filtered( NormalSubgroups( H ), U -> IsSubset( U, K ) );
        H0s := List( OrbitsDomain( NHp, List( H0s, U -> Image( FS38_GLIso[4], U ) ), OnPoints ), o -> PreImage( FS38_GLIso[4], o[1] ) );
        for Y in Ys do
            NY := Normalizer( OutC, Y );
            Y0s := List( OrbitsDomain( NY, NormalSubgroups( Y ), OnPoints ), o -> o[1] );
            for H0 in H0s do
                natH := NaturalHomomorphismByNormalSubgroup( H, H0 ); QH := Image( natH );
                for Y0 in Y0s do
                    if Size( H ) / Size( H0 ) <> Size( Y ) / Size( Y0 ) then continue; fi;
                    natY := NaturalHomomorphismByNormalSubgroup( Y, Y0 ); QY := Image( natY );
                    if Size( QH ) = 1 then
                        isos := [ fail ];
                    else
                        theta := IsomorphismGroups( QH, QY );
                        if theta = fail then continue; fi;
                        isos := List( AsList( AutomorphismGroup( QY ) ), a -> theta * a );
                        # the automorphisms of QH and QY induced by the stabilizers of H0 and Y0
                        AH := List( GeneratorsOfGroup( Stabilizer( NHp, Image( FS38_GLIso[4], H0 ), OnPoints ) ), n ->
                                  GroupHomomorphismByImagesNC( QH, QH, List( GeneratorsOfGroup( H ), h -> ImageElm( natH, h ) ),
                                      List( GeneratorsOfGroup( H ), h -> ImageElm( natH, h^PreImagesRepresentative( FS38_GLIso[4], n ) ) ) ) );
                        AY := List( GeneratorsOfGroup( Stabilizer( NY, Y0, OnPoints ) ), m ->
                                  GroupHomomorphismByImagesNC( QY, QY, List( GeneratorsOfGroup( Y ), y -> ImageElm( natY, y ) ),
                                      List( GeneratorsOfGroup( Y ), y -> ImageElm( natY, y^m ) ) ) );
                        # orbits on the isomorphisms: theta ~ alpha_H^-1 * theta * alpha_Y
                        key := th -> List( GeneratorsOfGroup( QH ), x -> ImageElm( th, x ) );
                        keys := List( isos, key );
                        seen := BlistList( [ 1 .. Length( isos ) ], [] );
                        reps := [];
                        for i in [ 1 .. Length( isos ) ] do
                            if seen[i] then continue; fi;
                            Add( reps, isos[i] );
                            orb := [ isos[i] ]; seen[i] := true;
                            for th in orb do
                                for a in Concatenation( List( AH, x -> InverseGeneralMapping( x ) * th ), List( AY, x -> th * x ) ) do
                                    j := Position( keys, key( a ) );
                                    if j <> fail and not seen[j] then seen[j] := true; Add( orb, isos[j] ); fi;
                                od;
                            od;
                        od;
                        isos := reps;
                    fi;
                    for theta in isos do
                        gensX := ShallowCopy( autsInn );
                        for h in GeneratorsOfGroup( H ) do
                            if theta = fail then y := One( OutC ); else y := PreImagesRepresentative( natY, ImageElm( theta, ImageElm( natH, h ) ) ); fi;
                            Add( gensX, mkAut( h, liftY( y ) ) );
                        od;
                        for y in GeneratorsOfGroup( Y0 ) do
                            Add( gensX, mkAut( IdentityMat( 4, F ), liftY( y ) ) );
                        od;
                        Add( res, gensX );
                    od;
                od;
            od;
        od;
    od;
    Info( InfoFusionSystems, 1, "pclass2_a2.g: P of order ", Size( P ), " = 3^4 x C, |C| = ", Size( C ), ", |Out(C)| = ", Size( OutC ),
          ": ", Length( Hs ), " candidates on N, ", Length( Ys ), " classes of 3'-subgroups of Out(C), ", Length( res ), " automizer candidates" );
    return res;
end;
