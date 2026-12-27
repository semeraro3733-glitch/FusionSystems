# Candidate data for the generic U-level filter (tier 1, linear algebra) for the descendants S = Qs/U of order 3^9
# with |P_2(S)| = 9 of a parent Q of order 3^7 and p-class 2 (8 December 2026), with a prototype of the tier-1 tests
# checked against the group-theoretic values and against r3zlib.g (CandCheck) on random U.
#
# Notation (notes.md, "Generic filter"): M = multiplicator of the 3-covering group Qs (basis B: first a basis of the
# nucleus N, then a complement), U of codimension 2 in M with U + N = M, given by P (m x 2, rows = images of the basis
# vectors in Z = M/U = GF(3)^2, U = left kernel of P).  A candidate Eb <= Q gives E = Eh/U (Eh = preimage of Eb).
#   Gamma(c) = ( [c^, e_j^] )_j in M^r for c in C_Q(Eb), e_1..e_r generators of Eb modulo Phi(Eb) (a homomorphism
#     on C_Q(Eb), trivial on Phi(C_Q(Eb)));  Z(E)/Z = { c in Z(Eb) : pi_U Gamma(c) = 0 };
#   kappa(w) = (w^)^3 in M for w in Omega_1(Z(Eb)) (a homomorphism);
#     Omega_1(Z(E))/Z = { w in Omega_1(Z(Eb)) : pi_U Gamma(w) = 0, pi_U kappa(w) = 0 } =: W(U);
#   C_S(E) <= E iff { c in C_Q(Eb) : pi_U Gamma(c) = 0 } <= Eb;  |E/Phi(E)| = 3^(r + 2 - rk pi_U(Phi(Eh) cap M));
#   a verbal subgroup w(E) = w(Eh)U/U: w(E) = Z iff w(Eh) <= M and rk pi_U(w(Eh)) = 2, and
#     |w(E) cap Omega_1(Z(E))| = |w(Eb) cap W(U)| * 3^rk pi_U(w(Eh) cap M);
#   for E normal in S: Omega_1(Z(E)) <= Z(S) iff W(U) <= Z(Q) and pi_U Gamma_Q = 0 on W(U) (Gamma_Q with the
#     generators of Q);  for T = C3 (t in Q \ Eb): (tau - 1)^2 = 0 on Omega_1(Z(E)) iff W(U) <= ker (tau - 1)^2 on
#     Omega_1(Z(Eb)) and pi_U [[w^, t^], t^] = 0 for w in W(U).
# Tier-1 verdict of a candidate: drop (rank or centric fails), cert (a certificate: Z = Z(E), Omega_1(Z(E)), a verbal
# subgroup or w(E) cap Omega_1(Z(E)); (iii) for non-cyclic T with Omega_1(Z(E)) or Z(E) or a two-step chain through
# w(E) cap Omega_1(Z(E)) of factors <= 3^safe(T); for E normal in S: Mov1 (Omega_1(Z(E)) <= Z(S)) or the generic
# case GC (Aut(S) a 3-group: T abelian non-cyclic, T = C_{3^k} with dim Omega_1(Z(E)) < 3^k, or T = C3 with
# (tau - 1)^2 = 0 on Omega_1(Z(E)))), or res (left to the full test).
# Lower candidates: for x of order 3 in Q (class representatives) c_x : C_Q(x)^ -> M, c -> [c, x^], image I_x
# (basis Ib, k vectors); a subspace J of I_x of codimension 1 or 2 gives Eb = c_x^{-1}(J); for U, C_S(x) has J = U cap
# I_x (if pi_U(x^3) = 0) and {s : [s, x] in A} (A = line l of Z inside D = pi_U(Qs' cap M), pi_U(x^3) in l) has
# J = {v in I_x : pi_U(v) in l}.  J is keyed by the reduced echelon form of its annihilator in GF(3)^k (coordinates
# with respect to Ib): for U this is the row space of (Ib P)^T, resp. of the vector Ib P lperp.
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 9131; NSAMPLE := 20; SEED := 1;' validation/c3gen/cand9.g
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( NSAMPLE ) then NSAMPLE := 0; fi;
if not IsBound( SEED ) then SEED := 1; fi;
if not IsBound( TAG ) then TAG := ""; fi;
if not IsBound( OUTDIR ) then OUTDIR := FS39_Path( "validation/c3gen" ); fi;
if not IsBound( KMAX ) then KMAX := 6; fi;
if not IsBound( WRITEDATA ) then WRITEDATA := true; fi;
if not IsBound( R3RES ) then R3RES := false; fi;   # true: CandCheck (r3zlib) only on the candidates tier 1 leaves over
# Lemma X2e: REFLZ = for the 4 lines of Z (LAMZ, coordinates z = v P), whether some element of the image A_Z of
# Stab_{G_M}(U) on Z is a reflection (determinant -1) with that (-1)-eigenline; fail = unknown (X2e off).  Set per U.
REFLZ := fail;
LAMZ := [ [ 1, 0 ], [ 0, 1 ], [ 1, 1 ], [ 1, 2 ] ] * Z(3)^0;
LineOfZ := function( v ) if IsZero( v[1] ) then return 2; fi; v := v / v[1]; if IsZero( v[2] ) then return 1; elif IsOne( v[2] ) then return 3; else return 4; fi; end;
ReflLines := AZ -> List( LAMZ, v -> ForAny( AsList( AZ ), A -> DeterminantMat( A ) = -Z(3)^0 and v * A = -v ) );
OUT := Concatenation( OUTDIR, "/cand9", TAG, "_", String( PORD ), "_", String( PID ), ".out" );
PrintTo( OUT, "" );
Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg, [ "\n" ] ) ); end;
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
t0 := Runtime();
F3 := GF( 3 ); one := One( F3 );
Q := SmallGroup( PORD, PID );
n := Length( Factors( PORD ) ); d := RankPGroup( Q );
Qs := PqPCover( Q ); pc := Pcgs( Qs );
mg := pc{[ n + 1 .. Length( pc ) ]}; m := Length( mg );
Mg := SubgroupNC( Qs, mg );
N0 := PCentralSeries( Qs, 3 )[ PClassPGroup( Q ) + 1 ];
vec0 := g -> ExponentsOfPcElement( pc, g ){[ n + 1 .. Length( pc ) ]} * one;
Nb := Filtered( TriangulizedMat( List( GeneratorsOfGroup( N0 ), vec0 ) ), v -> not IsZero( v ) ); nN := Length( Nb );
Bc := BaseSteinitzVectors( IdentityMat( m, F3 ), Nb ).factorspace;
B := ImmutableMatrix( F3, Concatenation( Nb, Bc ) ); Binv := B^-1;
# coordinates of an element of M in the basis B (error if not in M)
vecM := function( g )
    local e;
    e := ExponentsOfPcElement( pc, g );
    if ForAny( [ 1 .. n ], i -> e[i] <> 0 ) then Error( "vecM: element not in M" ); fi;
    return e{[ n + 1 .. Length( pc ) ]} * one * Binv;
end;
eltM := v -> Product( [ 1 .. m ], i -> mg[i]^IntFFE( ( v * B )[i] ) );
SubBasisM := X -> Filtered( TriangulizedMat( Concatenation( [ ListWithIdenticalEntries( m, Zero( F3 ) ) ], List( Pcgs( X ), vecM ) ) ), v -> not IsZero( v ) );
RK := function( L ) if L = [] then return 0; fi; return RankMat( L ); end;
natM := NaturalHomomorphismByNormalSubgroupNC( Qs, Mg ); Qb := Image( natM );
sig := q -> PreImagesRepresentative( natM, q );
# --- positive control (9 December 2026): U of Syl_3(Alt(21)) as a descendant of 2187#9107, in the basis B ---
SALT := Image( IsomorphismPcGroup( SylowSubgroup( AlternatingGroup( 21 ), 3 ) ) );
nat2 := NaturalHomomorphismByNormalSubgroupNC( SALT, PCentralSeries( SALT, 3 )[3] );
iota := IsomorphismGroups( Qb, Image( nat2 ) );
gq := MinimalGeneratingSet( Qs );
hs := GroupHomomorphismByImages( Qs, SALT, gq, List( gq, x -> PreImagesRepresentative( nat2, Image( iota, Image( natM, x ) ) ) ) );
if hs = fail or not IsSurjective( hs ) then Error( "no homomorphism onto Syl_3(Alt(21))" ); fi;
UALTB := TriangulizedMat( BaseMat( List( GeneratorsOfGroup( Kernel( hs ) ), vecM ) ) );
Print( "U of Syl_3(Alt(21)): rank ", RankMat( UALTB ), ", supplements N: ", RankMat( Concatenation( UALTB, Nb * Binv ) ) = m, "\n" );
hFQ := NaturalHomomorphismByNormalSubgroupNC( Qb, FrattiniSubgroup( Qb ) );
qgens := List( Pcgs( Image( hFQ ) ), v -> PreImagesRepresentative( hFQ, v ) );
ZQ := Centre( Qb );
E9 := Exponent( Image( NaturalHomomorphismByNormalSubgroupNC( Qb, DerivedSubgroup( Qb ) ) ) ) >= 9;   # a C9 quotient
Gam := function( es, c ) return Concatenation( List( es, e -> vecM( Comm( sig( c ), sig( e ) ) ) ) ); end;
DM := SubBasisM( Intersection( DerivedSubgroup( Qs ), Mg ) );   # Qs' cap M: D = pi_U(DM)
Read( FS39_Path( "validation/c3gen/r3zlib.g" ) );
# GLT (notes.md 2.6): module signatures of T = 3^2 <= GL_n(3) and the admissible ones of the GL_n(3) tables (n = 4 .. 6)
Read( FS39_Path( "validation/c3gen/glsig9.g" ) );
GLSIGADM := List( [ 1 .. 6 ], k -> [] ); GLSIGADM{[ 4 .. 6 ]} := List( [ 4 .. 6 ], GLSigAdmissible );
# the group G_M (matrices in the basis B acting on row vectors) for the 2-part of Stab(U)
LoadPackage( "autpgrp", false );
AQ := AutomorphismGroupPGroup( Qb );
gensQs := pc{[ 1 .. d ]};
if Subgroup( Qs, gensQs ) <> Qs then Error( "the first d pc generators do not generate Qs" ); fi;
MatOf := function( alpha )
    local imgs, beta;
    imgs := List( gensQs, g -> PreImagesRepresentative( natM, ImagesRepresentative( alpha, ImagesRepresentative( natM, g ) ) ) );
    beta := GroupHomomorphismByImages( Qs, Qs, gensQs, imgs );
    if beta = fail then Error( "lift is not a homomorphism" ); fi;
    return ImmutableMatrix( F3, List( mg, x -> vec0( ImagesRepresentative( beta, x ) ) ) );
end;
GMB := List( Concatenation( AQ.glAutos, AQ.agAutos ), a -> ImmutableMatrix( F3, B * MatOf( a ) * Binv ) );
GM := Group( GMB );
IsPrimePowerInt3 := x -> x = 3^LogInt( x, 3 );
# Aut(S) -> Stab_{Aut(Q)}(U) is onto with a 3-group kernel; Stab_{Aut(Q)}(U) -> Stab_{G_M}(U) has the kernel of
# Aut(Q) -> G_M, a 3-group iff the 3'-parts of |Aut(Q)| and |G_M| agree
Part3prime := function( x ) while x mod 3 = 0 do x := x / 3; od; return x; end;
KER3 := Part3prime( AQ.size ) = Part3prime( Size( GM ) );
Say( "# parent ", PORD, "#", PID, ": d = ", d, ", m = ", m, ", n = ", nN, ", |G_M| = ", Size( GM ), ", |Aut(Q)| = ", AQ.size,
     ", kernel of Aut(Q) -> G_M a 3-group: ", KER3, " (", Runtime() - t0, " ms)" );

# ---------------------------------------------------------------------------------------------------------------------
# candidate data
VERBS := [ "F", "D", "E3", "D2", "FE", "F3", "P2", "P3" ];
VerbalSub := function( name, Eh )
    local l;
    if name = "F" then return FrattiniSubgroup( Eh ); fi;
    if name = "D" then return DerivedSubgroup( Eh ); fi;
    if name = "E3" then return Agemo( Eh, 3 ); fi;
    if name = "D2" then return CommutatorSubgroup( DerivedSubgroup( Eh ), Eh ); fi;
    if name = "FE" then return CommutatorSubgroup( FrattiniSubgroup( Eh ), Eh ); fi;
    if name = "F3" then return Agemo( FrattiniSubgroup( Eh ), 3 ); fi;
    l := PCentralSeries( Eh, 3 );
    if name = "P2" then if Length( l ) >= 3 then return l[3]; else return TrivialSubgroup( Eh ); fi; fi;
    if name = "P3" then if Length( l ) >= 4 then return l[4]; else return TrivialSubgroup( Eh ); fi; fi;
    Error( "VerbalSub" );
end;
CandData := function( Eb )
    local R, NEb, idx, TQ, hF, es, Eh, CQ, PhiC, hC, pcC, cs, ZEb, K, ZPhi, hZ, zs, O1, pO, Y, yv, full, BO, ws, CoordO,
          EltO, name, X, Xq, w, t, TT, I, V, hT, PhiEb, PhiEh, hE, pV, Mimg, tq, tau, mus, c, sol, TQ3, gam, TI, MT,
          EM, ln, sols, A, mu, Ka, Cz, D0, pZ, gz, vz, cb, ys, Z2, DEb, CentDim, pF, CoordF, gF, TF, YF, hN;
    R := rec( status := "dep", size := Size( Eb ), lq := LogInt( Size( Qb ) / Size( Eb ), 3 ) );
    NEb := Normalizer( Qb, Eb ); idx := Index( NEb, Eb ); R.idx := idx;
    if idx = 1 then R.status := "self"; return R; fi;
    R.type := TypeOf( NEb, Eb, idx );
    if R.type = fail then R.status := "type"; return R; fi;
    R.normal := NEb = Qb;
    hT := NaturalHomomorphismByNormalSubgroupNC( NEb, Eb ); TQ := Image( hT );
    R.Tab := IsAbelian( TQ ); R.Tcyc := IsCyclic( TQ );
    hF := NaturalHomomorphismByNormalSubgroupNC( Eb, FrattiniSubgroup( Eb ) );
    es := List( Pcgs( Image( hF ) ), v -> PreImagesRepresentative( hF, v ) ); R.r := Length( es );
    if 3^( R.r + 2 ) < idx^2 then R.status := "rank"; return R; fi;
    Eh := PreImage( natM, Eb );
    # centraliser: C = C_Q(Eb)/Phi(C_Q(Eb)), Gamma on a basis, the image ECb of Z(Eb)
    CQ := Centralizer( Qb, Eb ); PhiC := FrattiniSubgroup( CQ );
    if not IsSubset( Eb, PhiC ) then R.status := "nc"; return R; fi;
    hC := NaturalHomomorphismByNormalSubgroupNC( CQ, PhiC ); pcC := Pcgs( Image( hC ) );
    cs := List( pcC, v -> PreImagesRepresentative( hC, v ) );
    R.GC := List( cs, c -> Gam( es, c ) );
    ZEb := Centre( Eb );
    if Length( pcC ) = 0 then R.ECb := [];
    else R.ECb := Filtered( TriangulizedMat( Concatenation( [ ListWithIdenticalEntries( Length( pcC ), Zero( F3 ) ) ],
               List( Pcgs( ZEb ), z -> ExponentsOfPcElement( pcC, ImagesRepresentative( hC, z ) ) * one ) ) ), v -> not IsZero( v ) ); fi;
    if R.GC = [] then K := []; else K := NullspaceMat( R.GC ); fi;
    if K <> [] and RK( Concatenation( R.ECb, K ) ) > RK( R.ECb ) then R.status := "nc"; return R; fi;
    # Z(Eb) modulo its Frattini subgroup
    ZPhi := FrattiniSubgroup( ZEb ); R.zphi := LogInt( Size( ZPhi ), 3 );
    hZ := NaturalHomomorphismByNormalSubgroupNC( ZEb, ZPhi );
    zs := List( Pcgs( Image( hZ ) ), v -> PreImagesRepresentative( hZ, v ) );
    R.GZ := List( zs, z -> Gam( es, z ) );
    # Omega_1(Z(Eb)) with a basis through Omega_1(Z(Eb)) cap Z(Q)
    O1 := Omega( ZEb, 3, 1 ); pO := Pcgs( O1 );
    Y := Intersection( O1, ZQ );
    yv := Filtered( TriangulizedMat( Concatenation( [ ListWithIdenticalEntries( Length( pO ), Zero( F3 ) ) ],
            List( Pcgs( Y ), y -> ExponentsOfPcElement( pO, y ) * one ) ) ), v -> not IsZero( v ) );
    if yv = [] then full := IdentityMat( Length( pO ), F3 );
    else full := BaseSteinitzVectors( IdentityMat( Length( pO ), F3 ), yv ).factorspace; fi;
    BO := Concatenation( yv, full );
    if Length( BO ) <> Length( pO ) or RK( BO ) <> Length( pO ) then Error( "basis of Omega_1(Z(Eb))" ); fi;
    EltO := a -> Product( [ 1 .. Length( pO ) ], i -> pO[i]^IntFFE( ( a * BO )[i] ) );
    CoordO := g -> SolutionMat( BO, ExponentsOfPcElement( pO, g ) * one );
    ws := List( IdentityMat( Length( BO ), F3 ), EltO );
    R.kO := Length( yv ); R.om := Length( ws );
    R.GO := List( ws, w -> Gam( es, w ) );
    R.KO := List( ws, w -> vecM( sig( w )^3 ) );
    R.GQO := List( ws{[ 1 .. R.kO ]}, w -> Gam( qgens, w ) );
    # verbal subgroups
    R.verb := [];
    for name in VERBS do
        X := VerbalSub( name, Eh );
        w := rec( name := name, inM := IsSubset( Mg, X ), Wm := SubBasisM( Intersection( X, Mg ) ) );
        Xq := Intersection( Image( natM, X ), O1 );
        w.WO := Filtered( TriangulizedMat( Concatenation( [ ListWithIdenticalEntries( R.om, Zero( F3 ) ) ], List( Pcgs( Xq ), CoordO ) ) ), v -> not IsZero( v ) );
        Add( R.verb, w );
    od;
    R.Fm := R.verb[1].Wm;
    # Burnside test (drop "kPhi"): if some tau in N_S(E) \ E centralises E/Phi(E), then c_tau lies in the 3-group
    # C_Aut(E)(E/Phi(E)), normal in Aut(E), so O_3(Out_F(E)) <> 1 and E (centric) is not essential.  It suffices to
    # test one generator tau of each subgroup of order 3 of T = N_Q(Eb)/Eb with [Eb, tau] <= Phi(Eb); then
    # [e_i^, tau^] = phi_i mu_i (phi_i in Phi(Eh), mu_i in M, i = 1..r) and tau centralises E/Phi(E) iff
    # pi_U(mu_i) in pi_U(Phi(Eh) cap M) for all i.  R.KP: the lists [ mu_1 .. mu_r ] of these tau.
    R.KP := [];
    PhiEb := FrattiniSubgroup( Eb ); PhiEh := FrattiniSubgroup( Eh );
    hE := NaturalHomomorphismByNormalSubgroupNC( Eh, PhiEh ); pV := Pcgs( Image( hE ) );
    Mimg := List( IdentityMat( m, F3 ), a -> ExponentsOfPcElement( pV, ImagesRepresentative( hE, eltM( a ) ) ) * one );
    TQ3 := List( Set( List( Filtered( AsList( TQ ), g -> Order( g ) = 3 ), g -> Set( [ g, g^2 ] ) ) ), x -> x[1] );
    for tq in TQ3 do
        tau := PreImagesRepresentative( hT, tq );
        if not ForAll( es, e -> Comm( e, tau ) in PhiEb ) then continue; fi;
        mus := [];
        for t in es do
            c := Comm( sig( t ), sig( tau ) );
            sol := SolutionMat( Mimg, ExponentsOfPcElement( pV, ImagesRepresentative( hE, c ) ) * one );
            if sol = fail then Error( "kPhi: commutator not in Phi(Eh) M" ); fi;
            Add( mus, sol );
        od;
        if RK( Concatenation( R.Fm, mus ) ) = RK( R.Fm ) then R.status := "kst0"; return R; fi;
        Add( R.KP, mus );
    od;
    # chain test (drop "kO1"): if some tau in N_S(E) \ E has [E, tau] <= Omega_1(Z(E)) and [Omega_1(Z(E)), tau] = 1,
    # then c_tau lies in the stability group of the characteristic series 1 < Omega_1(Z(E)) < E, a normal 3-subgroup
    # of Aut(E), so again E (centric) is not essential.  For each tau as above with c_i = [e_i, tau] in Omega_1(Z(Eb))
    # (i = 1..r), R.KZ holds [ gam, TI, MT ]: gam = the coordinates of c_1 .. c_r in BO, TI = the matrix of tau - 1 on
    # Omega_1(Z(Eb)) (rows = images of the basis ws), MT = om M-vectors with a MT = [w_a^, tau^] for a in ker TI
    # (w_a = EltO(a); linear there since M is central).  Then with W(U) = the coordinates of Omega_1(Z(E))M/M (the
    # left kernel of L in Tier1), tau qualifies iff gam_i in W(U) (gam_i L = 0) for all i and a TI = 0,
    # pi_U(a MT) = 0 for all a in W(U).  R.KZtau: the elements tau of Qb (for the group-side check).
    R.KZ := []; R.KZtau := [];
    for tq in TQ3 do
        tau := PreImagesRepresentative( hT, tq );
        if not ForAll( es, e -> Comm( e, tau ) in O1 ) then continue; fi;
        gam := List( es, e -> CoordO( Comm( e, tau ) ) );
        TI := List( ws, w -> CoordO( w^tau ) ) - IdentityMat( R.om, F3 );
        MT := List( [ 1 .. R.om ], i -> ListWithIdenticalEntries( m, Zero( F3 ) ) );
        for c in TriangulizedMat( NullspaceMat( TI ) ) do
            MT[ PositionNonZero( c ) ] := vecM( Comm( sig( EltO( c ) ), sig( tau ) ) );
        od;
        Add( R.KZ, [ gam, TI, MT ] ); Add( R.KZtau, tau );
    od;
    # two-step chain test (drop "kO1F"): if some tau in N_S(E) \ E has [E, tau] <= Y := Omega_1(Z(E)) Phi(E) and
    # [Omega_1(Z(E)), tau] <= Phi(E), then c_tau acts trivially on E/Y and on Y/Phi(E).  These automorphisms of E form a
    # 3-group (Burnside), normal in Aut(E) since Y and Phi(E) are characteristic, so E (centric) is not essential.
    # Since Z <= Y, the first condition holds iff [Eb, tau] <= W(U) Phi(Eb).  R.OF: the images in Eb/Phi(Eb) of the
    # basis ws of Omega_1(Z(Eb)).  For each tau as above with [Eb, tau] <= Omega_1(Z(Eb)) Phi(Eb), R.KF holds
    # [ G, TF, YF ]: G = the images of [e_i, tau] in Eb/Phi(Eb) (i = 1..r); TF = TI OF, the images of [w_a, tau] in
    # Eb/Phi(Eb); YF = om M-vectors with a YF = the M-part of [w_a^, tau^] = phi mu (phi in Phi(Eh), mu in M) for a in
    # L_tau = ker TF (linear on L_tau modulo Phi(Eh) cap M; stored at the pivots of the reduced echelon basis).  Then
    # tau qualifies iff every G_i lies in the span of W(U) OF, a TF = 0 and pi_U(a YF) lies in pi_U(Phi(Eh) cap M)
    # for all a in W(U).  R.KFtau: the elements tau of Qb (for the group-side check).
    pF := Pcgs( Image( hF ) );
    CoordF := g -> ExponentsOfPcElement( pF, ImagesRepresentative( hF, g ) ) * one;
    R.OF := List( ws, CoordF );
    R.KF := []; R.KFtau := [];
    for tq in TQ3 do
        if R.om = 0 then break; fi;
        tau := PreImagesRepresentative( hT, tq );
        gF := List( es, e -> CoordF( Comm( e, tau ) ) );
        if RK( Concatenation( R.OF, gF ) ) > RK( R.OF ) then continue; fi;
        TI := List( ws, w -> CoordO( w^tau ) ) - IdentityMat( R.om, F3 );
        TF := TI * R.OF;
        YF := List( [ 1 .. R.om ], i -> ListWithIdenticalEntries( m, Zero( F3 ) ) );
        for c in TriangulizedMat( NullspaceMat( TF ) ) do
            sol := SolutionMat( Mimg, ExponentsOfPcElement( pV, ImagesRepresentative( hE, Comm( sig( EltO( c ) ), sig( tau ) ) ) ) * one );
            if sol = fail then Error( "kO1F: commutator not in Phi(Eh) M" ); fi;
            YF[ PositionNonZero( c ) ] := sol;
        od;
        Add( R.KF, [ gF, TF, YF ] ); Add( R.KFtau, tau );
    od;
    # X1 by line invariants (T = 3^2).  If E is essential and fully normalised, some 2-element alpha of
    # N_{Aut_F(E)}(Aut_S(E)) acts on T with order 4 (strongly 3-embedded subgroups with Sylow 3^2: L_2(9), L_3(4),
    # M_11 and their extensions); its extension to N_S(E) normalises E and Z and permutes the four subgroups
    # <t>E/E of order 3 of T as a fixed-point-free involution (an element of order 4 of GL_2(3) has square -1), and
    # alpha maps the action of t on each alpha-invariant section W of E on which E acts trivially to that of alpha(t).
    # So if the invariants below take some value on an odd number of lines, E is not essential (case (a) of Lemma NN).
    # Per line (R.LN, in the order of TQ3; R.LNtau the elements tau of Qb): inv0 (U-independent: centraliser
    # dimensions on Eb/Phi(Eb), Omega_1(Z(Eb)), Z(Eb), Eb/Eb', Eb'/[Eb', Eb], Z_2(Eb)/Z(Eb)) and the data for
    # E/Phi(E) (NF), Omega_1(Z(E)) (TI, MT as in R.KZ) and Z(E) (zd0, DL, GY, NY), used by Tier1.
    if R.type = "3^2" then
        CentDim := function( A0, B0, x )
            local hh;
            hh := NaturalHomomorphismByNormalSubgroupNC( ClosureGroup( A0, x ), B0 );
            return LogInt( Size( Centralizer( Image( hh, A0 ), Image( hh, x ) ) ), 3 );
        end;
        EM := Concatenation( List( es, e -> ExponentsOfPcElement( pV, ImagesRepresentative( hE, sig( e ) ) ) * one ), Mimg );
        pZ := Pcgs( Image( hZ ) ); DEb := DerivedSubgroup( Eb );
        Z2 := PreImage( NaturalHomomorphismByNormalSubgroupNC( Eb, ZEb ), Centre( Image( NaturalHomomorphismByNormalSubgroupNC( Eb, ZEb ) ) ) );
        R.LN := []; R.LNtau := [];
        for tq in TQ3 do
            tau := PreImagesRepresentative( hT, tq );
            ln := rec();
            ln.inv0 := [ CentDim( Eb, PhiEb, tau ), CentDim( O1, TrivialSubgroup( Qb ), tau ), CentDim( ZEb, TrivialSubgroup( Qb ), tau ),
                         CentDim( Eb, DEb, tau ), CentDim( DEb, CommutatorSubgroup( DEb, Eb ), tau ), CentDim( Z2, ZEb, tau ) ];
            # E/Phi(E): e_i^tau = sum_j A_ij e_j + mu_i (mod Phi(Eh)); NF = Ka mu for Ka = ker (A - 1)
            sols := List( es, e -> SolutionMat( EM, ExponentsOfPcElement( pV, ImagesRepresentative( hE, sig( e )^sig( tau ) ) ) * one ) );
            if ForAny( sols, x -> x = fail ) then Error( "X1 line data: E/Phi(E)" ); fi;
            A := List( sols, x -> x{[ 1 .. R.r ]} ); mu := List( sols, x -> x{[ R.r + 1 .. R.r + m ]} );
            Ka := NullspaceMat( A - IdentityMat( R.r, F3 ) );
            if Ka = [] then ln.NF := []; else ln.NF := Ka * mu; fi;
            # Omega_1(Z(E))
            ln.TI := List( ws, w -> CoordO( w^tau ) ) - IdentityMat( R.om, F3 );
            ln.MT := List( [ 1 .. R.om ], i -> ListWithIdenticalEntries( m, Zero( F3 ) ) );
            for c in TriangulizedMat( NullspaceMat( ln.TI ) ) do
                ln.MT[ PositionNonZero( c ) ] := vecM( Comm( sig( EltO( c ) ), sig( tau ) ) );
            od;
            # Z(E): C = C_{Z(Eb)}(tau), D0 = C cap Phi(Z(Eb)), a basis of C Phi(Z(Eb))/Phi(Z(Eb)) with lifts y_j in C
            Cz := Centralizer( ZEb, tau ); D0 := Intersection( Cz, ZPhi );
            ln.zd0 := LogInt( Size( D0 ), 3 );
            ln.DL := Filtered( TriangulizedMat( Concatenation( [ ListWithIdenticalEntries( m, Zero( F3 ) ) ],
                         List( Pcgs( D0 ), x -> vecM( Comm( sig( x ), sig( tau ) ) ) ) ) ), v -> not IsZero( v ) );
            gz := Pcgs( Cz );
            if Length( pZ ) = 0 then vz := []; else vz := List( gz, g -> ExponentsOfPcElement( pZ, ImagesRepresentative( hZ, g ) ) * one ); fi;
            if vz = [] then cb := []; else cb := Filtered( TriangulizedMat( vz ), v -> not IsZero( v ) ); fi;
            ys := List( cb, v -> Product( [ 1 .. Length( gz ) ], i -> gz[i]^IntFFE( SolutionMat( vz, v )[i] ) ) );
            ln.GY := List( ys, y -> Gam( es, y ) );
            ln.NY := List( ys, y -> vecM( Comm( sig( y ), sig( tau ) ) ) );
            Add( R.LN, ln ); Add( R.LNtau, tau );
        od;
        R.x1u := ForAny( Collected( List( R.LN, ln -> ln.inv0 ) ), x -> IsOddInt( x[2] ) );
    fi;
    # Lemma X2 (T = C3, E normal or not): YT = the matrix of tau - 1 on Omega_1(Z(Eb)), YM = the M-parts of
    # [w_a^, tau^] for a in ker YT, as TI, MT in R.KZ (they do not depend on the representative tau on W(U))
    if idx = 3 and R.om > 0 then
        tau := PreImagesRepresentative( hT, TQ3[1] );
        R.YT := List( ws, w -> CoordO( w^tau ) ) - IdentityMat( R.om, F3 );
        R.YM := List( [ 1 .. R.om ], i -> ListWithIdenticalEntries( m, Zero( F3 ) ) );
        for c in TriangulizedMat( NullspaceMat( R.YT ) ) do
            R.YM[ PositionNonZero( c ) ] := vecM( Comm( sig( EltO( c ) ), sig( tau ) ) );
        od;
        R.Ytau := tau;
    fi;
    # T = C3, E normal: tau on Omega_1(Z(Eb)), K2 = ker (tau - 1)^2, mu2 on K2
    if R.normal and idx = 3 then
        t := First( GeneratorsOfGroup( Qb ), g -> not g in Eb );
        TT := List( ws, w -> CoordO( w^t ) );
        I := IdentityMat( R.om, F3 );
        if R.om = 0 then R.K2 := []; else R.K2 := NullspaceMat( ( TT - I )^2 ); fi;
        R.MU2 := List( R.K2, a -> vecM( Comm( Comm( sig( EltO( a ) ), sig( t ) ), sig( t ) ) ) );
    fi;
    # quadratic Frobenius tests (Aut(S) a 3-group; notes.md 2.5).  QM (T = C3): the M-vectors [e_i^, tau^, tau^] for
    # the generators e_i of Eb modulo Phi(Eb) and some tau in N_Q(Eb) \ Eb ([e_i, tau, tau] = 1 in Q, which has
    # class 2); then [E, tau, tau] <= Phi(E) iff pi_U(QM) lies in pi_U(Phi(Eh) cap M).  For E not normal with
    # |Q : N_Q(Eb)| = 3: NQ = the M-vectors [n_i^, t^, t^] for generators n_i of Nb = N_Q(Eb) modulo Phi(Nb) and t in
    # Q \ Nb, NF = a basis of Phi(Nb^) cap M; then [N, t, t] <= Phi(N) for N = N_S(E) iff pi_U(NQ) lies in pi_U(NF).
    if idx = 3 then
        tau := PreImagesRepresentative( hT, TQ3[1] );
        R.QM := List( es, e -> vecM( Comm( Comm( sig( e ), sig( tau ) ), sig( tau ) ) ) ); R.QMtau := tau;
    else
        R.QM := [];
    fi;
    if not R.normal and Index( Qb, NEb ) = 3 then
        t := First( GeneratorsOfGroup( Qb ), g -> not g in NEb );
        hN := NaturalHomomorphismByNormalSubgroupNC( NEb, FrattiniSubgroup( NEb ) );
        R.NQ := List( Pcgs( Image( hN ) ), v -> vecM( Comm( Comm( sig( PreImagesRepresentative( hN, v ) ), sig( t ) ), sig( t ) ) ) );
        R.NF := SubBasisM( Intersection( FrattiniSubgroup( PreImage( natM, NEb ) ), Mg ) ); R.NQt := t;
    else
        R.NQ := []; R.NF := [];
    fi;
    # GLT (T = 3^2, 2 <= r <= 6; notes.md 2.6): for the generators t_1, t_2 of T (the pcgs of TQ, lifted to NEb),
    # sig(e_i)^sig(t_k) = prod_j sig(e_j)^(a_ij) mu_(k,i) modulo Phi(Eh) with mu_(k,i) in M; GA = the matrices (a_ij) of
    # t_k on Eb/Phi(Eb) (unique), GM = the M-vectors mu_(k,i) (unique modulo Phi(Eh) cap M).  Then t_k acts on
    # E/Phi(E) (basis: the images of sig(e_1) .. sig(e_r), then Z/pi_U(Phi(Eh) cap M)) by the rows
    # ( GA_k[i], pi_U(mu_(k,i)) mod pi_U(Phi(Eh) cap M) ) and the identity on the image of Z.
    if R.type = "3^2" and R.r >= 2 and R.r <= 6 then
        EM := Concatenation( List( es, e -> ExponentsOfPcElement( pV, ImagesRepresentative( hE, sig( e ) ) ) * one ), Mimg );
        R.GA := []; R.GM := []; R.GTtau := [];
        for tq in Pcgs( TQ ) do
            tau := PreImagesRepresentative( hT, tq ); Add( R.GTtau, tau );
            for t in es do
                sol := SolutionMat( EM, ExponentsOfPcElement( pV, ImagesRepresentative( hE, sig( t )^sig( tau ) ) ) * one );
                if sol = fail then Error( "GLT data: E/Phi(E)" ); fi;
                Add( R.GA, sol{[ 1 .. R.r ]} ); Add( R.GM, sol{[ R.r + 1 .. R.r + m ]} );
            od;
        od;
    fi;
    # U-independent certificate: a verbal subgroup inside M containing N (then w(E) = Z for every U)
    for w in R.verb do
        if w.inM and RK( Concatenation( w.Wm, Nb * Binv ) ) = RK( w.Wm ) then R.status := "V"; R.vname := w.name; return R; fi;
    od;
    return R;
end;
UPPER := [];
ipc := InducedPcgs( Pcgs( Qb ), DerivedSubgroup( Qb ) );
CHAIN := List( [ 0 .. Length( ipc ) ], i -> SubgroupNC( Qb, ipc{[ i + 1 .. Length( ipc ) ]} ) );
for A in CHAIN do
    hA := NaturalHomomorphismByNormalSubgroupNC( Qb, A ); QA := Image( hA );
    for cl in ConjugacyClasses( QA ) do
        rr := Representative( cl );
        if Order( rr ) <> 3 then continue; fi;
        Eb := PreImage( hA, Centralizer( QA, rr ) );
        if Eb = Qb or ForAny( UPPER, X -> X = Eb ) then continue; fi;
        Add( UPPER, Eb );
    od;
od;
CU := List( UPPER, CandData );
Say( "# ", Length( UPPER ), " upper candidates: ", Collected( List( CU, R -> R.status ) ), " (", Runtime() - t0, " ms)" );
# lower candidates: per x the table key -> index into CL
KeyOf := function( rows )   # rows: echelon form (list of vectors over GF(3)) -> integer
    local c, v, i, k;
    c := 0;
    for v in Reversed( rows ) do for i in Reversed( [ 1 .. Length( v ) ] ) do c := 3 * c + IntFFE( v[i] ); od; od;
    return c;
end;
X3 := Filtered( List( ConjugacyClasses( Qb ), Representative ), x -> Order( x ) = 3 );
XT := []; CL := []; CLKEY := NewDictionary( [ 1, 2 ], true ); nbig := 0;
for ix in [ 1 .. Length( X3 ) ] do
    x := X3[ix];
    Cb := Centralizer( Qb, x ); Ch := PreImage( natM, Cb ); xh := sig( x );
    gens := Pcgs( Ch ); imgs := List( gens, g -> Comm( g, xh ) );
    Ib := Filtered( TriangulizedMat( Concatenation( [ ListWithIdenticalEntries( m, Zero( F3 ) ) ], List( imgs, vecM ) ) ), v -> not IsZero( v ) );
    k := Length( Ib );
    rec1 := rec( x := x, xh := xh, Ib := Ib, k := k, cube := vecM( xh^3 ), tab := [ [], [] ] );
    Add( XT, rec1 );
    if k = 0 then continue; fi;
    if k > KMAX then nbig := nbig + 1; rec1.big := true; continue; fi;
    hom := GroupHomomorphismByImagesNC( Ch, Mg, AsList( gens ), imgs );
    for cod in [ 1, 2 ] do
        if cod > k then continue; fi;
        for Jsp in Subspaces( F3^k, k - cod ) do
            Jb := Basis( Jsp );
            if Length( Jb ) = 0 then Jg := TrivialSubgroup( Mg ); else Jg := SubgroupNC( Qs, List( Jb, a -> eltM( a * Ib ) ) ); fi;
            Eb := Image( natM, PreImage( hom, Jg ) );
            key := KeyOf( TriangulizedMat( NullspaceMat( TransposedMat( Concatenation( [ ListWithIdenticalEntries( k, Zero( F3 ) ) ], List( Jb, List ) ) ) ) ) );
            ck := List( CanonicalPcgs( InducedPcgs( Pcgs( Qb ), Eb ) ), y -> ExponentsOfPcElement( Pcgs( Qb ), y ) );
            if KnowsDictionary( CLKEY, ck ) then id := LookupDictionary( CLKEY, ck );
            else Add( CL, CandData( Eb ) ); CL[ Length( CL ) ].Eb := Eb; id := Length( CL ); AddDictionary( CLKEY, ck, id ); fi;
            Add( rec1.tab[cod], [ key, id ] );
        od;
    od;
od;
Say( "# ", Length( X3 ), " classes of x of order 3 (k distribution ", Collected( List( XT, r -> r.k ) ), ", big ", nbig, "), ",
     Length( CL ), " distinct lower candidates: ", Collected( List( CL, R -> R.status ) ), " (", Runtime() - t0, " ms)" );
for i in [ 1 .. Length( UPPER ) ] do CU[i].Eb := UPPER[i]; od;
Say( "# dep upper: ", Collected( List( Filtered( CU, R -> R.status = "dep" ), R -> [ R.size, R.idx, R.normal, R.type ] ) ) );
Say( "# dep lower: ", Collected( List( Filtered( CL, R -> R.status = "dep" ), R -> [ R.size, R.idx, R.normal, R.type ] ) ) );

# ---------------------------------------------------------------------------------------------------------------------
# tier 1 (prototype of the C code): R a candidate record, P the m x 2 matrix of U, ord3p = the 3'-part of |Aut(S)|
# (0 if unknown; Aut(S) is a 3-group iff ord3p = 1).
# Returns [ verdict, reason, values ] with values = rec( dO, dZ, centric, rank, mov, gc3 ) where computed.
# GCo (E normal in S, T = 3^2, 3^3 or 3^{1+2}_+): by the classification of the groups with a strongly 3-embedded
# subgroup, N_{Out_F(E)}(T) has an element acting on T with order 4 (A_6, L_3(4), M_11), 13 (SL_2(27)) or 8 (SU_3(3));
# it extends to Aut_F(S) (receptivity, N_phi = S), so 4, 13 or 8 divides |Aut(S)|.  Otherwise E is not essential.
GCoReq := function( R )
    if not R.normal or R.Tcyc then return 0; fi;
    if R.idx = 9 then return 4; fi;
    if R.idx = 27 then if R.Tab then return 13; else return 8; fi; fi;
    return 0;
end;
PiBl := function( v, P, r ) return Concatenation( List( [ 1 .. r ], j -> v{[ ( j - 1 ) * m + 1 .. j * m ]} * P ) ); end;
# GLT: the signature (glsig9.g) of T on E/Phi(E) from the data GA, GM; rkF = rank pi_U(Phi(Eh) cap M), and Z/pi_U(Phi(Eh)
# cap M) has the coordinates z (rkF = 0), f[2] z[1] - f[1] z[2] for the first non-zero f in pi_U(Fm) (rkF = 1), none (rkF = 2)
GLTSigU := function( R, P, rkF )
    local r, nn, mats, k, Mt, i, f, zc, z0;
    r := R.r; nn := r + 2 - rkF; mats := []; z0 := ListWithIdenticalEntries( r, Zero( F3 ) );
    if rkF = 1 then f := First( List( R.Fm, v -> v * P ), v -> not IsZero( v ) ); fi;
    zc := function( z ) if rkF = 0 then return z; elif rkF = 1 then return [ f[2] * z[1] - f[1] * z[2] ]; else return []; fi; end;
    for k in [ 1, 2 ] do
        Mt := List( [ 1 .. r ], i -> Concatenation( R.GA[ ( k - 1 ) * r + i ], zc( R.GM[ ( k - 1 ) * r + i ] * P ) ) );
        for i in [ 1 .. 2 - rkF ] do Add( Mt, Concatenation( z0, IdentityMat( 2 - rkF, F3 )[i] ) ); od;
        Add( mats, Mt - IdentityMat( nn, F3 ) );
    od;
    return GLSig( mats[1], mats[2] );
end;
Tier1 := function( R, P, ord3p, detok )   # detok: Stab_{G_M}(U) has determinant 1 on M/U (true, false or fail)
    local val, rkF, A, rC, rE, L, Wk, dO, dZ, w, rw, iw, s, x1, ok, sol, a, invs, ln, rF, J, BB, lam, rO, Lam, rZ, aut3, q, OFW, rOF, qE, qN;
    val := rec(); aut3 := ord3p = 1;
    if R.status in [ "self", "type", "rank", "nc", "kst0" ] then return [ "drop", R.status, val ]; fi;
    if R.status = "V" then return [ "cert", Concatenation( "V", R.vname ), val ]; fi;
    q := GCoReq( R );
    if ord3p > 0 and q > 0 and ord3p mod q <> 0 then val.gco := true; return [ "drop", "GCo", val ]; fi;
    rkF := RK( List( R.Fm, v -> v * P ) );
    val.rank := R.r + 2 - rkF >= 2 * LogInt( R.idx, 3 );
    if not val.rank then return [ "drop", "rk", val ]; fi;
    A := List( R.GC, v -> PiBl( v, P, R.r ) );
    rC := RK( A );
    if R.ECb = [] then rE := 0; else rE := RK( R.ECb * A ); fi;
    val.centric := Length( R.GC ) - rC = Length( R.ECb ) - rE;
    if not val.centric then return [ "drop", "nc", val ]; fi;
    val.kphi := false;
    for a in R.KP do
        if RK( List( Concatenation( R.Fm, a ), v -> v * P ) ) = rkF then val.kphi := true; return [ "drop", "kPhi", val ]; fi;
    od;
    L := List( [ 1 .. R.om ], i -> Concatenation( PiBl( R.GO[i], P, R.r ), R.KO[i] * P ) );
    if L = [] then Wk := []; else Wk := NullspaceMat( L ); fi;
    dO := Length( Wk ); val.dO := dO;
    dZ := Length( R.GZ ) - RK( List( R.GZ, v -> PiBl( v, P, R.r ) ) ) + R.zphi; val.dZ := dZ;
    if dO = 0 then return [ "cert", "O1Z", val ]; fi;
    if dZ = 0 then return [ "cert", "Z", val ]; fi;
    val.ko1 := false;
    for a in R.KZ do
        if ForAll( a[1], g -> IsZero( g * L ) ) and ForAll( Wk, b -> IsZero( b * a[2] ) and IsZero( ( b * a[3] ) * P ) ) then
            val.ko1 := true; return [ "drop", "kO1", val ];
        fi;
    od;
    val.ko1f := false;
    OFW := Wk * R.OF; rOF := RK( OFW );
    for a in R.KF do
        if RK( Concatenation( OFW, a[1] ) ) = rOF and ForAll( Wk, b -> IsZero( b * a[2] ) )
           and RK( List( Concatenation( R.Fm, List( Wk, b -> b * a[3] ) ), v -> v * P ) ) = rkF then
            val.ko1f := true; return [ "drop", "kO1F", val ];
        fi;
    od;
    # quadratic Frobenius tests (notes.md 2.5).  With Aut(S) a 3-group, Out_F(P) = K T_P is a Frobenius group with
    # complement T_P = C3 for every essential P with N_S(P) = S (resp. as below), and K acts trivially on every
    # characteristic section on which t acts quadratically; P > Phi(P) > P_2(P) > 1 then forces K = 1.
    # kQ: E normal, T = C3, [E, tau, tau] <= Phi(E).  X1F: E not normal, |S : N_S(E)| = 3, T = 3^2, [N, t, t] <= Phi(N)
    # (N = N_S(E) would have to be essential).  kQn: E not normal, |S : N_S(E)| = 3, T = C3, both, case (b) excluded
    # as in X2n.  val.kq, val.qn are computed whenever the data exist (checked against the group in any case).
    if R.QM <> [] then qE := RK( List( Concatenation( R.Fm, R.QM ), v -> v * P ) ) = rkF; val.kq := qE; else qE := false; fi;
    if R.NQ <> [] then qN := RK( List( Concatenation( R.NF, R.NQ ), v -> v * P ) ) = RK( List( R.NF, v -> v * P ) ); val.qn := qN; else qN := false; fi;
    if aut3 then
        if R.normal and R.idx = 3 and qE then return [ "drop", "kQ", val ]; fi;
        if not R.normal and R.idx = 9 and R.Tab and not R.Tcyc and qN then return [ "drop", "X1F", val ]; fi;
        if not R.normal and R.idx = 3 and qE and qN and ( R.r + 2 - rkF < 4 or not E9 ) then return [ "drop", "kQn", val ]; fi;
    fi;
    val.verb := [];
    for w in R.verb do
        rw := RK( List( w.Wm, v -> v * P ) );
        if Wk = [] or w.WO = [] then iw := 0; else iw := Length( Wk ) + Length( w.WO ) - RK( Concatenation( Wk, w.WO ) ); fi;
        Add( val.verb, [ w.name, w.inM, rw, iw ] );
        if w.inM and rw = 2 then return [ "cert", w.name, val ]; fi;
        if rw = 2 and iw = 0 then return [ "cert", Concatenation( w.name, "^O1Z" ), val ]; fi;
    od;
    if not R.Tcyc then
        s := SafeDim( R.type );
        if 2 + dO <= s then return [ "cert", "iiiO", val ]; fi;
        if 2 + dZ <= s then return [ "cert", "iiiZ", val ]; fi;
        for x1 in val.verb do
            a := x1[3] + x1[4];   # log3 |w(E) cap Omega_1(Z(E))|
            if a >= 1 and a <= s and 2 + dO - a <= s then return [ "cert", Concatenation( "iii", x1[1] ), val ]; fi;
        od;
    fi;
    if R.normal then
        val.mov := ForAll( Wk, a -> IsZero( a{[ R.kO + 1 .. R.om ]} ) ) and ForAll( Wk, a -> IsZero( PiBl( a{[ 1 .. R.kO ]} * R.GQO, P, d ) ) );
        if R.kO = 0 then val.mov := Wk = []; fi;
        if val.mov then return [ "cert", "Mov1", val ]; fi;
        if aut3 and R.Tab then
            if not R.Tcyc then return [ "cert", "GCnc", val ]; fi;
            # (no certificate for cyclic T of order >= 9: the bound dim Omega_1(Z(E)) < |T| ("GCc") is not proved,
            # see notes.md, "Lemma GC")
            if R.idx = 3 then
                if 2 + dO <= 3 then return [ "cert", "GC3", val ]; fi;
                ok := true;
                for a in Wk do
                    if R.K2 = [] then ok := false; break; fi;
                    sol := SolutionMat( R.K2, a );
                    if sol = fail or not IsZero( ( sol * R.MU2 ) * P ) then ok := false; break; fi;
                od;
                val.gc3 := ok;
                if ok then return [ "cert", "GC3t", val ]; fi;
            fi;
        fi;
    fi;
    # Lemma X2 (T = C3; notes.md, section 2.3): tau acts on W = Omega_1(Z(E)) as a transvection (rank (tau - 1) = 1;
    # it is dO - |J| + rO with J = W(U) cap ker YT and rO = rank pi_U(J YM)) with centre c.  X2c: c not in Z
    # (dO - |J| = 1).  X2d (E normal): c in Z, and every element of Stab_{G_M}(U) has determinant 1 on Z = M/U
    # (detok).  X2n (E not normal, |Q:Eb| = 9, aut3 or detok): every element of Aut_F(N_S(E)) has determinant 1 on Z.
    # For E not normal, case (b) of Lemma NN is excluded by rank(E) < 4, or for |Q:Eb| = 9 by 4 not dividing ord3p
    # (S/R = 3^2: GCo) and E9 = false (S/R = C9).
    if R.idx = 3 and IsBound( R.YT ) then
        J := [];
        if Wk <> [] then BB := Wk * R.YT; lam := NullspaceMat( BB ); if lam <> [] then J := lam * Wk; fi; fi;
        rO := RK( List( J, a -> ( a * R.YM ) * P ) );
        val.x2 := [ dO - Length( J ) + rO, dO - Length( J ) ];   # the ranks of tau - 1 on W and on W/Z
        if val.x2[1] = 1 and ( R.normal or R.r + 2 - rkF < 4 or ( R.lq = 2 and not E9 and ( aut3 or ord3p mod 4 <> 0 ) ) ) then
            if val.x2[2] = 1 then return [ "cert", "X2c", val ]; fi;
            if R.normal and detok = true then return [ "cert", "X2d", val ]; fi;
            # X2e (E normal, c in Z): the exception needs a reflection in A_Z with (-1)-eigenline <c>
            if R.normal and REFLZ <> fail then
                val.x2e := First( List( J, a -> ( a * R.YM ) * P ), v -> not IsZero( v ) );
                if not REFLZ[ LineOfZ( val.x2e ) ] then return [ "cert", "X2e", val ]; fi;
            fi;
            if not R.normal and R.lq = 2 and ( aut3 or detok = true ) then return [ "cert", "X2n", val ]; fi;
        fi;
        # X2m (E normal, tau trivial on W/Z, so [W, tau] = pi_U(J YM) <= Z): for a verbal w, V = w(E) cap W gives the
        # Mov chain 1 < V < W (certificate (ii)) if [W, tau] <= V (i.e. pi_U(J YM) lies in pi_U(w(Eh) cap M)) and
        # V <= C_W(tau) = Z(S) cap W (V maps onto I = w(Eb) cap W(U) <= J; pi_U(I YM) = 0)
        if R.normal and val.x2[2] = 0 and rO > 0 then
            for w in R.verb do
                rw := RK( List( w.Wm, v -> v * P ) );
                if rw = 0 then continue; fi;
                if RK( Concatenation( List( w.Wm, v -> v * P ), List( J, a -> ( a * R.YM ) * P ) ) ) <> rw then continue; fi;
                ok := true;
                if Wk <> [] and w.WO <> [] then
                    for a in NullspaceMat( Concatenation( Wk, w.WO ) ) do
                        if not IsZero( ( ( a{[ 1 .. dO ]} * Wk ) * R.YM ) * P ) then ok := false; break; fi;
                    od;
                fi;
                if ok then val.x2m := w.name; return [ "cert", "X2m", val ]; fi;
            od;
        fi;
    fi;
    # X1 by line invariants (T = 3^2, see CandData): E is not essential in case (a) of Lemma NN; for E not normal,
    # case (b) is excluded here only by the rank (|E/Phi(E)| < (3|T|)^2)
    if IsBound( R.LN ) then
        x1 := R.x1u;
        if not x1 then
            invs := [];
            for ln in R.LN do
                rF := RK( List( Concatenation( R.Fm, ln.NF ), v -> v * P ) ) - rkF;
                J := [];
                if Wk <> [] then
                    BB := Wk * ln.TI; lam := NullspaceMat( BB );
                    if lam <> [] then J := lam * Wk; fi;
                fi;
                rO := RK( List( J, a -> ( a * ln.MT ) * P ) );
                if ln.GY = [] then Lam := []; else Lam := NullspaceMat( List( ln.GY, v -> PiBl( v, P, R.r ) ) ); fi;
                rZ := RK( Concatenation( List( ln.DL, v -> v * P ), List( Lam, l -> ( l * ln.NY ) * P ) ) );
                Add( invs, Concatenation( ln.inv0, [ 2 - rkF + Length( ln.NF ) - rF, rF, 2 + Length( J ) - rO, rO, 2 + ln.zd0 + Length( Lam ) - rZ, rZ ] ) );
            od;
            val.x1inv := invs;
            x1 := ForAny( Collected( invs ), x -> IsOddInt( x[2] ) );
        fi;
        val.x1 := x1;
        if x1 then
            if R.normal then return [ "drop", "X1i", val ]; fi;
            if R.r + 2 - rkF < 2 + 2 * LogInt( R.idx, 3 ) then return [ "drop", "X1ia", val ]; fi;
            # X1ib (rank 6: E elementary abelian of order 3^6, |S : N_S(E)| = 3): case (b) needs R normal in S,
            # elementary abelian with Out_S(R) of order 27, so O^{3'}(Out_F(R)) = SL_2(27) or SU_3(3) (README, "Out_S(E)
            # of order 27"), and then 13 or 8 divides ord3p, as in GCo
            if R.idx = 9 and ord3p mod 13 <> 0 and ord3p mod 8 <> 0 then return [ "drop", "X1ib", val ]; fi;
        fi;
    fi;
    # A5 and GLT (T = 3^2; notes.md 2.6).  An essential E with T = 3^2 has 5 | |Aut(E)| (O^{3'}(Out_F(E)/O_{3'}) is
    # L_2(9), L_3(4) or M_11).  A5: |E| = 3^5 and rank(E) = 4, then Aut(E) has no element of order 5.  GLT: rank(E) = n
    # in [4 .. 6] and T on E/Phi(E) has the signature of no admissible T0 of the GL_n(3) tables (Out_F(E) embeds in
    # GL(E/Phi(E)) since E is radical).
    if R.idx = 9 and R.Tab and not R.Tcyc then
        if LogInt( Size( Qb ), 3 ) - R.lq + 2 = 5 and R.r + 2 - rkF = 4 then val.a5 := true; return [ "drop", "A5", val ]; fi;
        if IsBound( R.GA ) and R.r + 2 - rkF in [ 4 .. 6 ] then
            val.glsig := GLTSigU( R, P, rkF );
            if not val.glsig in GLSIGADM[ R.r + 2 - rkF ] then return [ "drop", "GLT", val ]; fi;
        fi;
    fi;
    return [ "res", "", val ];
end;
# the lower candidates for U (P): list of [ id, origin ]
LowerOf := function( P )
    local res, Dp, xr, Px, cub, key, lam, lp, v, tr;
    res := [];
    Dp := RK( List( DM, v -> v * P ) );
    for xr in XT do
        if xr.k = 0 then continue; fi;
        if IsBound( xr.big ) then Add( res, [ "big", "x" ] ); continue; fi;
        Px := xr.Ib * P; cub := xr.cube * P;
        if IsZero( cub ) then
            tr := Filtered( TriangulizedMat( TransposedMat( Px ) ), v -> not IsZero( v ) );
            if tr <> [] then
                key := KeyOf( tr );
                Add( res, [ First( xr.tab[ Length( tr ) ], e -> e[1] = key )[2], "l" ] );
            fi;
        fi;
        for lam in [ [ 1, 0 ], [ 0, 1 ], [ 1, 1 ], [ 1, 2 ] ] * one do
            if Dp < 2 and ( Dp = 0 or RK( Concatenation( List( DM, v -> v * P ), [ lam ] ) ) > Dp ) then continue; fi;
            lp := [ lam[2], -lam[1] ];   # annihilates the line <lam>
            if not IsZero( cub * lp ) then continue; fi;
            v := Px * lp;
            if IsZero( v ) then continue; fi;
            key := KeyOf( TriangulizedMat( [ v ] ) );
            Add( res, [ First( xr.tab[1], e -> e[1] = key )[2], "a" ] );
        od;
    od;
    return res;
end;

# ---------------------------------------------------------------------------------------------------------------------
# the data file for the C filter (filt9.c): candidates 0 .. ncu - 1 upper, then the lower ones; vectors as digit strings
Dig := v -> Concatenation( List( v, x -> String( IntFFE( x ) ) ) );
DigL := function( l ) if l = [] then return ""; fi; return JoinStringsWithSeparator( List( l, Dig ), " " ); end;
STAT := rec( self := 0, type := 0, rank := 0, nc := 0, kst0 := 0, V := 1, dep := 2 );
if WRITEDATA then
    DATA := Concatenation( OUTDIR, "/cand9", TAG, "_", String( PORD ), "_", String( PID ), ".dat" );
    PrintTo( DATA, "" );
    DS := OutputTextFile( DATA, true ); SetPrintFormattingStatus( DS, false );
    # last field E9: Q has a cyclic quotient of order 9 (exp(Q/Q') >= 9), for case (b) of Lemma NN in X2n
    AppendTo( DS, "H ", PORD, " ", PID, " ", m, " ", nN, " ", d, " ", Length( CU ), " ", Length( CL ), " ", Length( XT ), " ", Length( DM ),
              " ", Number( [ E9 ], IdFunc ), "\n" );
    AppendTo( DS, "DM ", DigL( DM ), "\n" );
    WriteCand := function( id, R )
        local w, safe;
        AppendTo( DS, "C ", id, " ", STAT.( R.status ) );
        if R.status <> "dep" then AppendTo( DS, "\n" ); return; fi;
        if R.Tcyc then safe := 1; else safe := SafeDim( R.type ); fi;
        AppendTo( DS, " ", Number( [ R.normal ], IdFunc ), " ", R.idx, " ", Number( [ R.Tab ], IdFunc ), " ", Number( [ R.Tcyc ], IdFunc ), " ",
                  safe, " ", R.r, " ", Length( R.GC ), " ", Length( R.ECb ), " ", Length( R.GZ ), " ", R.zphi, " ", R.om, " ", R.kO, " ",
                  Length( R.Fm ), " ", Length( R.verb ), " " );
        if IsBound( R.K2 ) then AppendTo( DS, Length( R.K2 ) ); else AppendTo( DS, "-1" ); fi;
        AppendTo( DS, " ", Length( R.KP ), " ", Length( R.KZ ) );
        if IsBound( R.LN ) then AppendTo( DS, " ", Length( R.LN ), " ", Number( [ R.x1u ], IdFunc ) ); else AppendTo( DS, " 0 0" ); fi;
        AppendTo( DS, " ", Number( [ IsBound( R.YT ) ], IdFunc ), " ", R.lq, " ", Length( R.KF ), " ", Length( R.QM ), " ", Length( R.NQ ), " ", Length( R.NF ), " ", Number( [ IsBound( R.GA ) ], IdFunc ), "\n" );   # ny (Lemma X2 data), lq = log3 |Q:Eb|, nkf (kO1F), nqm, nnq, nnf (quadratic tests), ngt (GLT)
        AppendTo( DS, "F ", DigL( R.Fm ), "\nGC ", DigL( R.GC ), "\nEC ", DigL( R.ECb ), "\nGZ ", DigL( R.GZ ), "\nGO ", DigL( R.GO ),
                  "\nKO ", DigL( R.KO ), "\nGQ ", DigL( R.GQO ), "\n" );
        for w in R.verb do
            AppendTo( DS, "V ", w.name, " ", Number( [ w.inM ], IdFunc ), " ", Length( w.Wm ), " ", Length( w.WO ), " ", DigL( w.Wm ), " ", DigL( w.WO ), "\n" );
        od;
        if IsBound( R.K2 ) then AppendTo( DS, "K2 ", DigL( R.K2 ), "\nMU ", DigL( R.MU2 ), "\n" ); fi;
        for w in R.KP do AppendTo( DS, "KP ", DigL( w ), "\n" ); od;
        for w in R.KZ do AppendTo( DS, "KG ", DigL( w[1] ), "\nKT ", DigL( w[2] ), "\nKM ", DigL( w[3] ), "\n" ); od;
        if IsBound( R.LN ) then
            for w in R.LN do
                AppendTo( DS, "LI ", JoinStringsWithSeparator( List( w.inv0, String ), " " ), " ", Length( w.NF ), " ", w.zd0, " ", Length( w.DL ), " ", Length( w.GY ), "\n" );
                AppendTo( DS, "LF ", DigL( w.NF ), "\nLT ", DigL( w.TI ), "\nLM ", DigL( w.MT ), "\nLD ", DigL( w.DL ), "\nLG ", DigL( w.GY ), "\nLY ", DigL( w.NY ), "\n" );
            od;
        fi;
        if IsBound( R.YT ) then AppendTo( DS, "YT ", DigL( R.YT ), "\nYM ", DigL( R.YM ), "\n" ); fi;
        if R.KF <> [] then
            AppendTo( DS, "FO ", DigL( R.OF ), "\n" );
            for w in R.KF do AppendTo( DS, "FG ", DigL( w[1] ), "\nFT ", DigL( w[2] ), "\nFY ", DigL( w[3] ), "\n" ); od;
        fi;
        if R.QM <> [] then AppendTo( DS, "QM ", DigL( R.QM ), "\n" ); fi;
        if R.NQ <> [] then AppendTo( DS, "NQ ", DigL( R.NQ ), "\nNF ", DigL( R.NF ), "\n" ); fi;
        if IsBound( R.GA ) then AppendTo( DS, "GA ", DigL( R.GA ), "\nGM ", DigL( R.GM ), "\n" ); fi;
    end;
    for i in [ 1 .. Length( CU ) ] do WriteCand( i - 1, CU[i] ); od;
    for i in [ 1 .. Length( CL ) ] do WriteCand( Length( CU ) + i - 1, CL[i] ); od;
    for ix in [ 1 .. Length( XT ) ] do
        xr := XT[ix];
        AppendTo( DS, "X ", ix - 1, " ", xr.k, " ", Number( [ IsBound( xr.big ) ], IdFunc ), " ", Dig( xr.cube ), " ", DigL( xr.Ib ), "\n" );
        for cod in [ 1, 2 ] do
            AppendTo( DS, "T ", Length( xr.tab[cod] ) );
            for e in xr.tab[cod] do AppendTo( DS, " ", e[1], " ", Length( CU ) + e[2] - 1 ); od;
            AppendTo( DS, "\n" );
        od;
    od;
    AppendTo( DS, "E\n" );
    CloseStream( DS );
    SAMP := Concatenation( OUTDIR, "/cand9", TAG, "_", String( PORD ), "_", String( PID ), ".smp" );
    PrintTo( SAMP, "" );
    SS := OutputTextFile( SAMP, true ); SetPrintFormattingStatus( SS, false );
fi;

# ---------------------------------------------------------------------------------------------------------------------
# prototype check on random U
# some tau in N_S(E) \ E of order 3 modulo E centralises E/Phi(E) (group-theoretic value for the kPhi test)
KPhiGroup := function( Ec, NE )
    local hq, PhiE, g, tau;
    PhiE := FrattiniSubgroup( Ec );
    hq := NaturalHomomorphismByNormalSubgroupNC( NE, Ec );
    for g in Filtered( AsList( Image( hq ) ), g -> Order( g ) = 3 ) do
        tau := PreImagesRepresentative( hq, g );
        if ForAll( GeneratorsOfGroup( Ec ), e -> Comm( e, tau ) in PhiE ) then return true; fi;
    od;
    return false;
end;
# the group-side value of the kO1 test for the elements tau (of Qb) used by CandData
KO1Group := function( Ec, taus )
    local X, t, ts;
    X := Omega( Centre( Ec ), 3, 1 );
    for t in taus do
        ts := Image( natU, sig( t ) );
        if ForAll( GeneratorsOfGroup( X ), x -> IsOne( Comm( x, ts ) ) ) and ForAll( GeneratorsOfGroup( Ec ), e -> Comm( e, ts ) in X ) then return true; fi;
    od;
    return false;
end;
# the group-side value of the kO1F test: tau acts trivially on E/Y and Y/Phi(E), Y = Omega_1(Z(E)) Phi(E)
KO1FGroup := function( Ec, taus )
    local X, PhiE, Y, t, ts;
    X := Omega( Centre( Ec ), 3, 1 ); PhiE := FrattiniSubgroup( Ec ); Y := ClosureGroup( PhiE, X );
    for t in taus do
        ts := Image( natU, sig( t ) );
        if ForAll( GeneratorsOfGroup( X ), x -> Comm( x, ts ) in PhiE ) and ForAll( GeneratorsOfGroup( Ec ), e -> Comm( e, ts ) in Y ) then return true; fi;
    od;
    return false;
end;
# the group-side values of the U-dependent line invariants of X1i (centraliser and [W, t] cap Z dimensions for
# W = E/Phi(E), Omega_1(Z(E)), Z(E)) for the elements tau (of Qb) used by CandData
X1Group := function( Ec, Zs, taus )
    local res, t, ts, hF, EF, tF, cm, line, W;
    res := [];
    for t in taus do
        ts := Image( natU, sig( t ) );
        hF := NaturalHomomorphismByNormalSubgroupNC( ClosureGroup( Ec, ts ), FrattiniSubgroup( Ec ) );
        EF := Image( hF, Ec ); tF := Image( hF, ts );
        cm := SubgroupNC( EF, List( Pcgs( EF ), x -> Comm( x, tF ) ) );
        line := [ LogInt( Size( Centralizer( EF, tF ) ), 3 ), LogInt( Size( Intersection( cm, Image( hF, Zs ) ) ), 3 ) ];
        for W in [ Omega( Centre( Ec ), 3, 1 ), Centre( Ec ) ] do
            cm := SubgroupNC( W, List( Pcgs( W ), x -> Comm( x, ts ) ) );
            Append( line, [ LogInt( Size( Centralizer( W, ts ) ), 3 ), LogInt( Size( Intersection( cm, Zs ) ), 3 ) ] );
        od;
        Add( res, line );
    od;
    return res;
end;
nmis := 0; nT1ok := 0; nr3ok := 0; nboth := 0; reasons := []; ngco := 0; nx2 := 0; nx2e := 0; nx2m := 0; nko1f := 0; nqf := 0; nglt := [ 0, 0, 0 ]; na5 := 0;
Mis := function( arg ) nmis := nmis + 1; Say( "MISMATCH ", arg ); end;
# SMPIN (optional): a sample file (as written by filt9 -R) whose U are checked instead of random ones
if IsBound( SMPIN ) then
    PIN := []; PINR := [];   # PINR: the refl mask of the sample line (enum9 -s), checked against Stab_{G_M}(U)
    txt := ReadAll( InputTextFile( FS39_Path( Concatenation( "validation/c3gen/", SMPIN ) ) ) );
    txt := ReplacedString( txt, "\\\n", "" );
    toks := SplitString( txt, " \n", " \n" );
    pos := 1;
    while pos <= Length( toks ) do
        if toks[pos] <> "S" then pos := pos + 1; continue; fi;
        pd := toks[pos+3];
        if 'r' in toks[pos+2] then Add( PINR, Int( toks[pos+2]{[ Position( toks[pos+2], 'r' ) + 1 .. Length( toks[pos+2] ) ]} ) ); else Add( PINR, fail ); fi;
        pos := pos + 5 + Int( toks[pos+4] );
        Add( PIN, List( [ 1 .. m ], i -> [ Int( [ pd[2*i-1] ] ), Int( [ pd[2*i] ] ) ] * one ) );
    od;
    NSAMPLE := Length( PIN );
fi;
for k in [ 1 .. NSAMPLE ] do
    if IsBound( SMPIN ) then
        Ub := NullspaceMat( PIN[k] );
    else
        Ub := UALTB;
    fi;
    Ub := TriangulizedMat( Ub );
    P := TransposedMat( NullspaceMat( TransposedMat( Ub ) ) );
    if not IsZero( Ub * P ) or RankMat( P ) <> 2 then Error( "P" ); fi;
    # Aut(S) -> Stab_{Aut(Q)}(U) is onto with a 3-group kernel, and Stab_{Aut(Q)}(U) -> Stab_{G_M}(U) is onto with
    # kernel ker(Aut(Q) -> G_M): ord3p = 3'(|ker|) 3'(|Stab_{G_M}(U)|) is the 3'-part of |Aut(S)|; aut3 iff ord3p = 1
    StU := Stabilizer( GM, Ub, OnSubspacesByCanonicalBasis );
    ord3p := Part3prime( AQ.size / Size( GM ) ) * Part3prime( Size( StU ) );
    aut3 := ord3p = 1;
    # g in Stab_{G_M}(U) acts on Z = M/U (coordinates v P) by g P = P A_g; detok: det A_g = 1 for all g (Lemma X2d)
    prw := First( Combinations( [ 1 .. m ], 2 ), x -> RankMat( P{x} ) = 2 );
    detok := ForAll( GeneratorsOfGroup( StU ), g -> IsOne( DeterminantMat( ( g * P ){prw} * P{prw}^-1 ) ) );
    # A_Z and its reflection lines (Lemma X2e)
    AZ := Group( Concatenation( [ IdentityMat( 2, F3 ) ], List( GeneratorsOfGroup( StU ), g -> P{prw}^-1 * ( g * P ){prw} ) ) );
    REFLZ := ReflLines( AZ );
    reflmask := Sum( [ 1 .. 4 ], i -> 2^( i - 1 ) * Number( [ REFLZ[i] ], IdFunc ) );
    if IsBound( SMPIN ) and PINR[k] <> fail and PINR[k] <> 15 then
        # enum9's mask is in its coordinates z = v PIN[k]; P = PIN[k] Cb, so its line <w> is the line <w Cb> here
        Cb := PIN[k]{prw}^-1 * P{prw};
        emask := Sum( Filtered( [ 1 .. 4 ], i -> QuoInt( PINR[k], 2^( i - 1 ) ) mod 2 = 1 ), i -> 2^( LineOfZ( LAMZ[i] * Cb ) - 1 ) );
        if emask <> reflmask then Mis( k, " refl ", reflmask, " but enum9 ", PINR[k], " (here ", emask, ")" ); fi;
    fi;
    if detok <> ForAll( AsList( AZ ), A -> IsOne( DeterminantMat( A ) ) ) then Mis( k, " detok vs A_Z" ); fi;
    # the group S
    Ug := SubgroupNC( Qs, List( Ub, eltM ) );
    natU := NaturalHomomorphismByNormalSubgroupNC( Qs, Ug ); S := Image( natU );
    Zs := Image( natU, Mg ); ZS := Centre( S );
    if Size( Zs ) <> 9 or Size( PCentralSeries( S, 3 )[3] ) <> 9 then Error( "Z" ); fi;
    ASAMP := fail; AUTN := [];
    # candidate list: upper, then lower (as computed from P), checked against the group
    clist := List( [ 1 .. Length( CU ) ], i -> [ CU[i], "u", i - 1 ] );
    low := LowerOf( P );
    if ForAny( low, e -> e[1] = "big" ) then Say( k, ";BIG" ); continue; fi;
    Append( clist, List( low, e -> [ CL[ e[1] ], e[2], Length( CU ) + e[1] - 1 ] ) );
    stoks := [];
    # check the lower list against the definition (C_S(x) and {s : [s, x] in A})
    Dg := Intersection( DerivedSubgroup( S ), Zs );
    # (the codimension-0 cases J = I_x give the upper candidate C_Q(x)^/U or S and are left out, as in LowerOf)
    lowS := [];
    for xr in XT do
        if xr.k = 0 then continue; fi;
        xs := Image( natU, xr.xh );
        CQx := Image( natU, PreImage( natM, Centralizer( Qb, xr.x ) ) );
        if Order( xs ) = 3 then YY := Centralizer( S, xs ); if YY <> CQx then Add( lowS, YY ); fi; fi;
        for Ag in Filtered( AllSubgroups( Dg ), Ag -> Size( Ag ) = 3 ) do
            if xs^3 in Ag then
                hA := NaturalHomomorphismByNormalSubgroupNC( S, Ag );
                YY := PreImage( hA, Centralizer( Image( hA ), Image( hA, xs ) ) );
                if YY <> CQx then Add( lowS, YY ); fi;
            fi;
        od;
    od;
    lowP := List( low, e -> Image( natU, PreImage( natM, CL[ e[1] ].Eb ) ) );
    if Length( lowS ) <> Length( lowP ) or ForAny( lowS, YY -> not YY in lowP ) or ForAny( lowP, YY -> not YY in lowS ) then
        Mis( k, " lower list differs: ", Length( lowS ), " vs ", Length( lowP ) );
    fi;
    t1all := true; r3all := true; line := []; x2ecz := [];
    for c in clist do
        R := c[1];
        Ec := Image( natU, PreImage( natM, R.Eb ) );
        if Ec = S then continue; fi;
        t1 := Tier1( R, P, ord3p, detok );
        Add( stoks, Concatenation( String( c[3] ), ":", t1[1], ":", t1[2] ) );
        NE := Normalizer( S, Ec );
        if R3RES and t1[1] <> "res" then r3 := [ "skip", "" ]; else r3 := CandCheck( S, Ec, NE, Zs ); fi;
        if t1[1] = "res" then t1all := false; fi;
        if r3[1] = "fail" then r3all := false; fi;
        if t1[1] = "res" or r3[1] = "fail" then Add( line, Concatenation( c[2], "o", String( LogInt( Size( Ec ), 3 ) ), "i", String( Index( NE, Ec ) ),
            "n", String( NE = S ), ":", t1[1], t1[2], "/", r3[1], r3[2] ) ); fi;
        Add( reasons, t1[2] );
        # the values against the group
        v := t1[3];
        if IsBound( v.rank ) and v.rank <> ( Index( Ec, FrattiniSubgroup( Ec ) ) >= Index( NE, Ec )^2 ) then Mis( k, " rank ", R.size ); fi;
        if IsBound( v.centric ) and v.centric <> IsSubset( Ec, Centralizer( S, Ec ) ) then Mis( k, " centric ", R.size ); fi;
        if IsBound( v.kphi ) and v.kphi <> KPhiGroup( Ec, NE ) then Mis( k, " kPhi ", R.size, " ", v.kphi ); fi;
        if R.status = "kst0" and not KPhiGroup( Ec, NE ) then Mis( k, " kst0 ", R.size ); fi;
        if IsBound( v.ko1 ) and v.ko1 <> KO1Group( Ec, R.KZtau ) then Mis( k, " kO1 ", R.size, " ", v.ko1 ); fi;
        if IsBound( v.ko1f ) then
            if v.ko1f <> KO1FGroup( Ec, R.KFtau ) then Mis( k, " kO1F ", R.size, " ", v.ko1f ); fi;
            if v.ko1f then nko1f := nko1f + 1; fi;
        fi;
        if IsBound( v.kq ) then
            ts := Image( natU, sig( R.QMtau ) );
            if v.kq <> ForAll( GeneratorsOfGroup( Ec ), e -> Comm( Comm( e, ts ), ts ) in FrattiniSubgroup( Ec ) ) then Mis( k, " kQ ", R.size, " ", v.kq ); fi;
            nqf := nqf + 1;
        fi;
        if IsBound( v.qn ) then
            ts := Image( natU, sig( R.NQt ) );
            if Index( S, NE ) <> 3 or ts in NE then Mis( k, " X1F: N_S(E) or t" ); fi;
            if v.qn <> ForAll( GeneratorsOfGroup( NE ), e -> Comm( Comm( e, ts ), ts ) in FrattiniSubgroup( NE ) ) then Mis( k, " X1F/kQn ", R.size, " ", v.qn ); fi;
            nqf := nqf + 1;
        fi;
        if IsBound( v.x1inv ) and List( v.x1inv, x -> x{[ 7 .. 12 ]} ) <> X1Group( Ec, Zs, R.LNtau ) then
            Mis( k, " X1 invariants ", R.size, " ", v.x1inv, " ", X1Group( Ec, Zs, R.LNtau ) );
        fi;
        if IsBound( v.x1 ) and v.x1 and not X1Harmless( S, NE, Ec, Zs ) then Mis( k, " X1i holds but X1Harmless fails ", R.size ); fi;
        # GLT: the signature from the data against the group, and the table test of Stage 1a (FS38_ModuleConjugator) against
        # the list (soundness: admissible implies listed); nglt = [ admissible, not admissible, not admissible but listed ]
        if IsBound( v.glsig ) then
            hEc := NaturalHomomorphismByNormalSubgroupNC( Ec, FrattiniSubgroup( Ec ) ); pe := Pcgs( Image( hEc ) );
            gm := List( R.GTtau, x -> List( pe, e -> ExponentsOfPcElement( pe, ImagesRepresentative( hEc, PreImagesRepresentative( hEc, e )^Image( natU, sig( x ) ) ) ) * one ) );
            if Size( Group( gm ) ) <> 9 or GLSigOfGens( gm ) <> v.glsig then Mis( k, " GLT signature ", R.size, " ", v.glsig ); fi;
            adm := ForAny( Filtered( FS38_GLTables[ Length( pe ) ], r -> r.Ttype = "3^2" and IsList( r.cands ) and Length( r.cands ) > 0 ), r -> FS38_ModuleConjugator( r.Tmats, gm ) <> fail );
            if adm and not v.glsig in GLSIGADM[ Length( pe ) ] then Mis( k, " GLT: admissible but not listed ", R.size ); fi;
            if adm then nglt[1] := nglt[1] + 1; else nglt[2] := nglt[2] + 1; if v.glsig in GLSIGADM[ Length( pe ) ] then nglt[3] := nglt[3] + 1; fi; fi;
        fi;
        if IsBound( v.a5 ) then
            if Size( Ec ) <> 3^5 or RankPGroup( Ec ) <> 4 or AutomorphismGroupPGroup( Ec ).size mod 5 = 0 then Mis( k, " A5 ", R.size ); fi;
            na5 := na5 + 1;
        fi;
        if IsBound( v.dO ) then
            O1E := Omega( Centre( Ec ), 3, 1 );
            if v.dO <> LogInt( Size( O1E ), 3 ) - 2 then Mis( k, " dO ", v.dO, " ", Size( O1E ) ); fi;
            if v.dZ <> LogInt( Size( Centre( Ec ) ), 3 ) - 2 then Mis( k, " dZ ", v.dZ, " ", Size( Centre( Ec ) ) ); fi;
            if IsBound( v.verb ) then
                for x1 in v.verb do
                    XV := Image( natU, VerbalSub( x1[1], PreImage( natM, R.Eb ) ) );
                    if ( x1[2] and x1[3] = 2 ) <> ( XV = Zs ) then Mis( k, " verbal ", x1[1] ); fi;
                    if LogInt( Size( Intersection( XV, O1E ) ), 3 ) <> x1[3] + x1[4] then Mis( k, " verbal cap O1Z ", x1[1] ); fi;
                od;
            fi;
            if IsBound( v.mov ) and v.mov <> IsSubset( ZS, O1E ) then Mis( k, " Mov1 ", R.size ); fi;
            if IsBound( v.gc3 ) then
                tt := First( GeneratorsOfGroup( S ), g -> not g in Ec );
                if v.gc3 <> ForAll( Pcgs( O1E ), w -> IsOne( Comm( Comm( w, tt ), tt ) ) ) then Mis( k, " GC3 ", R.size ); fi;
            fi;
            if IsBound( v.x2 ) then   # the ranks of tau - 1 on Omega_1(Z(E)) and on Omega_1(Z(E))/Z
                tt := Image( natU, sig( R.Ytau ) );
                cm := SubgroupNC( O1E, List( Pcgs( O1E ), w -> Comm( w, tt ) ) );
                if v.x2 <> [ LogInt( Size( cm ), 3 ), LogInt( Size( ClosureGroup( Zs, cm ) ), 3 ) - 2 ] then Mis( k, " X2 ranks ", R.size, " ", v.x2 ); fi;
                nx2 := nx2 + 1;
                if IsBound( v.x2e ) then   # the centre c of the transvection, in the coordinates z = v P
                    cz := vecM( PreImagesRepresentative( natU, First( GeneratorsOfGroup( cm ), x -> not IsOne( x ) ) ) ) * P;
                    if LineOfZ( cz ) <> LineOfZ( v.x2e ) then Mis( k, " X2e centre ", cz, " ", v.x2e ); fi;
                    if t1[2] = "X2e" then Add( x2ecz, cz ); fi;
                fi;
                if IsBound( v.x2m ) then   # the Mov chain 1 < V < W of X2m, in the group
                    XV := Image( natU, VerbalSub( v.x2m, PreImage( natM, R.Eb ) ) );
                    VV := Intersection( XV, O1E );
                    if IsTrivial( VV ) or not IsSubset( ZS, VV ) or not IsSubset( VV, CommutatorSubgroup( O1E, S ) ) or not IsSubset( O1E, Zs ) then
                        Mis( k, " X2m chain ", v.x2m, " ", R.size );
                    else
                        nx2m := nx2m + 1;
                    fi;
                fi;
            fi;
        fi;
    od;
    # GCo rests on ord3p: compare with |Aut(S)| (autpgrp) whenever it fired or Aut(S) is not a 3-group
    if ForAny( stoks, x -> EndsWith( x, ":GCo" ) ) or not aut3 or x2ecz <> [] then
        AS := AutomorphismGroupPGroup( S );
        # X2e against Aut(S): the reflection lines of the image of Aut(S) on Z (coordinates z = v P) are REFLZ, and no
        # automorphism maps a certified centre c to -c with determinant -1
        pz := Pcgs( Zs ); Bz := List( pz, x -> vecM( PreImagesRepresentative( natU, x ) ) * P );
        AZS := Group( Concatenation( [ IdentityMat( 2, F3 ) ], List( Concatenation( AS.glAutos, AS.agAutos ),
                       a -> Bz^-1 * List( pz, x -> vecM( PreImagesRepresentative( natU, Image( a, x ) ) ) * P ) ) ) );
        if ReflLines( AZS ) <> REFLZ then Mis( k, " refl lines: A_Z ", REFLZ, ", Aut(S) ", ReflLines( AZS ) ); else nx2e := nx2e + 1; fi;
        for cz in x2ecz do
            if ForAny( AsList( AZS ), A -> DeterminantMat( A ) = -one and cz * A = -cz ) then Mis( k, " X2e: Aut(S) reflects ", cz ); fi;
        od;
        if Part3prime( AS.size ) <> ord3p then Mis( k, " ord3p ", ord3p, " but |Aut(S)| = ", AS.size ); else ngco := ngco + 1; fi;
        # detok against Aut(S): its image in G_M is Stab_{G_M}(U), so detok iff Aut(S) has determinant 1 on Z
        pz := Pcgs( Zs );
        if detok <> ForAll( Concatenation( AS.glAutos, AS.agAutos ), a -> IsOne( DeterminantMat(
                     List( pz, x -> ExponentsOfPcElement( pz, Image( a, x ) ) ) * one ) ) ) then Mis( k, " detok ", detok ); fi;
    fi;
    if WRITEDATA then
        dks := "";   # "<ord3p>d" when detok (an empty list would print as "[ ]")
        if detok = true then dks := "d"; fi;
        AppendTo( SS, "S ", k, " ", ord3p, dks, "r", reflmask, " ", Dig( Concatenation( List( P, List ) ) ), " ", Length( stoks ), " ",
                  JoinStringsWithSeparator( stoks, " " ), "\n" );
    fi;
    if t1all then nT1ok := nT1ok + 1; fi;
    if r3all then nr3ok := nr3ok + 1; fi;
    if t1all and not r3all then Say( "NOTE ", k, ": tier 1 certifies, r3z fails" ); fi;
    Say( k, ";ord3p=", ord3p, ";detok=", detok, ";T1=", t1all, ";R3Z=", r3all, ";", JoinStringsWithSeparator( line, "," ), " (", Runtime() - t0, " ms)" );
od;
if NSAMPLE > 0 then
    Say( "# GLT checks in S: admissible ", nglt[1], ", not admissible ", nglt[2], " (listed signature anyway: ", nglt[3], "), A5 checks ", na5 );
    Say( "# samples ", NSAMPLE, ": tier 1 complete ", nT1ok, ", R3Z ", nr3ok, ", mismatches ", nmis, ", |Aut(S)| checks of ord3p and detok ", ngco,
         ", X2 rank checks ", nx2, ", Aut(S) checks of the reflection lines ", nx2e, ", X2m chains checked in S ", nx2m, ", kO1F verdicts checked in S ", nko1f, ", quadratic tests checked in S ", nqf );
    Say( "# reasons: ", Collected( reasons ) );
fi;
Say( "# done (", Runtime() - t0, " ms)" );
if not IsBound( NOQUIT ) then QuitGap(); fi;
