#############################################################################
##
##  utest.g   A test after the setup of Stage 2: the central subgroup U of
##            r7c3_notes.md for an arbitrary group S.
##
##  Let F be a saturated fusion system on S, E_F the set of its essential
##  subgroups, and for E in E_F let K_E = O^{3'}(Aut_F(E)).  Then
##
##      U = Z(S) meet (meet over E in E_F of C_E(K_E))
##
##  is normal in F.  Proof: U <= Z(S) lies in every essential subgroup (they
##  are centric), and it is Aut_F(S)-invariant (E_F is Aut_F(S)-invariant and
##  K_{E phi} = (K_E)^phi).  By downward induction on |E|, Aut_F(E) preserves
##  U for every E in E_F.  Indeed Aut_F(E) = K_E N_{Aut_F(E)}(Aut_S(E))
##  (Frattini), K_E centralizes U, and the elements of the normalizer extend
##  to F-automorphisms of N_S(E) (E is fully normalized).  By the
##  Alperin-Goldschmidt theorem those are composites of restrictions of
##  elements of Aut_F(S) and of Aut_F(R) for essential R with
##  |R| >= |N_S(E)| > |E|, which preserve U by induction.  So U is normal in F
##  [AKO, Proposition I.4.5], and O_3(F) = 1 forces U = 1.
##
##  Bound.  Let E be essential, S-conjugate to a class representative P.
##  Then Z(S) <= C_{Z(E)}(T) with T = Aut_S(E) <= K_E, and C_E(K_E) =
##  C_{Z(E)}(K_E) (Inn(E) <= K_E acts trivially on Z(E)).  In the abelian
##  group C_{Z(E)}(T),
##      |Z(S) : Z(S) meet C_E(K_E)| <= |C_{Z(E)}(T) : C_{Z(E)}(K_E)|,
##  and the right side is invariant under conjugation of K_E by elements of
##  Aut(E) normalizing T.  The automizer candidates of the package are given
##  up to such conjugation.  They are t-closures K containing T, or automizers
##  A containing T as a Sylow subgroup, one for each Aut(P)-class; by Sylow,
##  Aut(P)-conjugacy of groups containing T as a Sylow subgroup is
##  N(T)-conjugacy.  For an automizer A, K_E <= A gives an upper bound.
##  So with
##      c(P) = max over the candidates H of log_3 |C_{Z(P)}(T) : C_{Z(P)}(H)|
##  (0 if P has no candidate), the S-conjugates of P remove at most c(P)
##  from log_3 |U|.  The bound is the same for all members of an S-class
##  (S centralizes Z(S)) and of an Aut(S)-class (Aut(S) preserves Z(S)).
##  Hence, if
##      log_3 |Z(S)| > sum over the S-classes of proto-essential subgroups of c,
##  then U <> 1 for every saturated F on S, and no F has O_3(F) = 1.
##  (|A meet B| >= |A||B|/|G| for subgroups A, B of an abelian group G, so the
##  bound holds for any abelian Z(S).)  The test needs complete automizer
##  enumerations: with an incomplete one it is not applied.
##
##  (From 19 November 2026.)
##

# the fixed points of the automorphism phi of P on the abelian characteristic subgroup Z
FS39_FixedPointsAbelian := function( Z, phi )
    local gens, hom;
    gens := GeneratorsOfGroup( Z );
    if Length( gens ) = 0 then return Z; fi;
    hom := GroupHomomorphismByImagesNC( Z, Z, gens, List( gens, g -> ImagesRepresentative( phi, g ) / g ) );
    return Kernel( hom );
end;

# c(P) for the class representative P with the candidates cands (as returned by
# ProtoEssentialAutomizerCandidates: a list of subgroups of the model containing Inn(P),
# or a record of kind "closures"), or fail for frame data
FS39_UCodim := function( S, P, cands )
    local h, Z, CT, list, m, H, C, x, phi;
    if IsRecord( cands ) then
        if IsBound( cands.kind ) and cands.kind = "closures" then
            list := Concatenation( cands.closures, cands.extra );
        else
            return fail;
        fi;
    else
        list := cands;
    fi;
    if Length( list ) = 0 then return 0; fi;
    h := FS_AutHandle( P );
    Z := Centre( P );
    CT := Intersection( Z, Centralizer( S, Normalizer( S, P ) ) );
    m := 0;
    for H in list do
        C := CT;
        for x in GeneratorsOfGroup( H ) do
            phi := FS_AsHom( h.from( x ), P );
            C := Intersection( C, FS39_FixedPointsAbelian( Z, phi ) );
            if Size( C ) = 1 then break; fi;
        od;
        m := Maximum( m, LogInt( Size( CT ) / Size( C ), 3 ) );
    od;
    return m;
end;

##  Reflection refinement (22 November 2026).  The bound above adds c(P) for
##  every S-class.  For S-classes of index 3 whose candidates act on Z(S) through
##  a reflection the S-classes can be grouped:
##
##  Lemma.  Let F be saturated on S with Z = Z(S) elementary abelian, and let
##  E_1, E_2 be essential subgroups of F, normal of index 3 in S.  For i = 1, 2
##  let t_i in S \ E_i, L_i = [Z(E_i), t_i], K_i = O^{3'}(Aut_F(E_i)), and
##  suppose that some involution tau_i in the image of K_i in GL(Z(E_i)),
##  commuting with the image of t_i, acts on Z (which is C_{Z(E_i)}(t_i)) with
##  [Z, tau_i] = L_i of order 3 and C_Z(tau_i) = C_Z(K_i).  If L_1 = L_2, then
##  C_Z(K_1) = C_Z(K_2).
##  Proof.  T_i = Aut_S(E_i) is a Sylow 3-subgroup of K_i, and J_i = C_{K_i}(Z(E_i))
##  is normal in K_i.  A preimage of tau_i in K_i normalizes T_i J_i, so by the
##  Frattini argument it lies in J_i N_{K_i}(T_i): some n_i in N_{K_i}(T_i) acts
##  on Z(E_i) as tau_i (and a suitable odd power of n_i is a 2-element doing the
##  same).  By the extension axiom (E_i is normal in S, N_{n_i} = S) n_i extends
##  to an element of Aut_F(S), which acts on Z <= Z(E_i) as tau_i.  So r_1, r_2
##  (the actions of tau_1, tau_2 on Z) lie in the image of Aut_F(S) in GL(Z),
##  which is a 3'-group (Inn(S) acts trivially on Z, and Out_F(S) is a
##  3'-group).  Each r_i is the identity on Z/L_i = Z/L (Z = C_Z(tau_i) x L), and
##  inverts L, so r_1 r_2 is the identity on Z/L and on L: unipotent, of order
##  1 or 3, hence 1.  So r_1 = r_2, and C_Z(K_1) = C_Z(tau_1) = C_Z(tau_2) =
##  C_Z(K_2).
##
##  The hypothesis on tau_i only involves S, E_i, t_i and K_i up to conjugation by
##  elements of Aut(E_i) normalizing T_i (which preserve Z = C_{Z(E_i)}(T_i) and
##  L_i = [Z(E_i), T_i]), so it is checked for the candidate closures of the class
##  representatives (the closures of the package are O^{3'}(Aut_F(E)) up to such
##  conjugation), and it holds then for every member of the Aut(S)-class.  The
##  line L_E = [Z(E), t] does not depend on the choice of t in S \ E.
##  Consequence: U = intersection of the C_Z(K_E) over the essential E, and the
##  essential subgroups of such "reflection" classes with the same line L
##  contribute one hyperplane of Z together; so
##      log_3 |U| >= log_3 |Z| - (number of distinct lines L over the S-classes
##                  of reflection type) - (sum of c over the other S-classes),
##  and U <> 1 for every saturated F on S if the right side is positive.

# for the class representative P (of index 3 in S) with the candidates cc: true if every
# candidate closure K has an involution tau as in the lemma, false otherwise (or not applicable)
FS39_ReflectionClass := function( S, P, cc )
    local F, ZP, pcgsZ, vec, span, meet, t, ZS, L, Zs, Ls, h, matOf, K, mats, rho, rt, cen, ok, tau, one, W, CK, x;
    if Index( S, P ) <> 3 then return false; fi;
    if not ( IsRecord( cc ) and IsBound( cc.kind ) and cc.kind = "closures" and Length( cc.extra ) = 0 ) then return false; fi;
    if Length( cc.closures ) = 0 then return false; fi;
    ZP := Centre( P );
    if not IsElementaryAbelian( ZP ) or Size( ZP ) = 1 then return false; fi;
    F := GF( 3 ); one := One( F );
    pcgsZ := Pcgs( ZP );
    vec := g -> ExponentsOfPcElement( pcgsZ, g ) * one;
    span := function( X ) local v; v := List( GeneratorsOfGroup( X ), vec ); v := Filtered( v, w -> not IsZero( w ) );
                          if Length( v ) = 0 then return []; fi; return BaseMat( v ); end;
    # the intersection of two row spaces given by (possibly empty) lists of vectors
    meet := function( A, B ) if Length( A ) = 0 or Length( B ) = 0 then return []; fi; return SumIntersectionMat( A, B )[2]; end;
    t := First( GeneratorsOfGroup( S ), x -> not x in P );
    ZS := Centre( S );
    L := Group( Concatenation( [ One( S ) ], List( GeneratorsOfGroup( ZP ), z -> Comm( z, t ) ) ) );
    if Size( L ) <> 3 then return false; fi;
    # Z(S) = C_{Z(P)}(t) for P of index 3
    if Size( ZS ) <> Size( Centralizer( ZP, t ) ) then return false; fi;
    Zs := span( ZS ); Ls := span( L );
    h := FS_AutHandle( P );
    matOf := phi -> List( pcgsZ, b -> vec( ImagesRepresentative( phi, b ) ) );
    rt := matOf( ConjugatorAutomorphismNC( P, t ) );
    for K in cc.closures do
        mats := List( GeneratorsOfGroup( K ), x -> matOf( FS_AsHom( h.from( x ), P ) ) );
        mats := Filtered( mats, m -> not IsOne( m ) );
        if Length( mats ) = 0 then return false; fi;
        rho := Group( mats );
        if not rt in rho and not rt^-1 in rho then return false; fi;
        cen := Centralizer( rho, rt );
        # C_{Z(S)}(rho): the fixed vectors of all generators, inside Z(S)
        CK := Zs;
        for x in mats do
            CK := meet( CK, NullspaceMat( x - x^0 ) );
        od;
        ok := false;
        for tau in Filtered( AsList( cen ), y -> Order( y ) = 2 ) do
            # the -1-eigenspace of tau on Z(S) must be L, and C_{Z(S)}(tau) = C_{Z(S)}(rho)
            W := meet( Zs, NullspaceMat( tau + tau^0 ) );
            if Length( W ) <> 1 or RankMat( Concatenation( W, Ls ) ) <> 1 then continue; fi;
            if Length( meet( Zs, NullspaceMat( tau - tau^0 ) ) ) <> Length( CK ) then continue; fi;
            ok := true; break;
        od;
        if not ok then return false; fi;
    od;
    return true;
end;

# the refined bound of the lemma for the setup record d (as FS39_UTest); returns fail or a record
FS39_UReflTest := function( S, d, pec )
    local Z, z, other, lines, i, P, c, m, j, Pj, tj, L, cs, total;
    if not IsBound( d.proto ) or not IsBound( d.classcands ) then return fail; fi;
    if ForAny( pec, x -> x.incomplete ) then return fail; fi;
    Z := Centre( S );
    if not IsElementaryAbelian( Z ) then return fail; fi;
    z := LogInt( Size( Z ), 3 );
    other := 0; lines := []; cs := [];
    for i in [ 1 .. Length( d.proto.autreps ) ] do
        P := d.proto.autreps[i];
        c := FS39_UCodim( S, P, d.classcands[i] );
        if c = fail then return fail; fi;
        m := Number( d.proto.label, l -> l = i );
        if c = 0 then Add( cs, [ Size( P ), m, 0, "-" ] ); continue; fi;
        if c = 1 and FS39_ReflectionClass( S, P, d.classcands[i] ) then
            for j in Filtered( [ 1 .. Length( d.proto.sreps ) ], j -> d.proto.label[j] = i ) do
                Pj := d.proto.sreps[j];
                tj := First( GeneratorsOfGroup( S ), x -> not x in Pj );
                L := Group( Concatenation( [ One( S ) ], List( GeneratorsOfGroup( Centre( Pj ) ), x -> Comm( x, tj ) ) ) );
                if Size( L ) <> 3 then return fail; fi;
                if not ForAny( lines, X -> X = L ) then Add( lines, L ); fi;
            od;
            Add( cs, [ Size( P ), m, 1, "reflection" ] );
        else
            other := other + m * c;
            Add( cs, [ Size( P ), m, c, "-" ] );
        fi;
    od;
    total := other + Length( lines );
    return rec( logZ := z, lines := Length( lines ), other := other, total := total, classes := cs, ok := z > total,
                reason := "reflections (scripts/utest.g, the lemma on reflection classes): log_3 |Z(S)| > the number of lines plus the sum of c over the other S-classes" );
end;

# the reflection refinement above is used by FS39_UTest when the plain bound fails (on since
# 22 November 2026, 21:10 UTC, after the check of validation/utest_refl/: it holds for none of 17
# groups with systems, and decides pc2fibre.552, .110 and .294); set FS39_USE_UREFL := false
# before reading this file to switch it off
if not IsBound( FS39_USE_UREFL ) then FS39_USE_UREFL := true; fi;

##  For S of p-class 2 (Phi(S) <= Z(S), Phi(S) elementary abelian) there is a sharper
##  bound: K_E centralizes Phi(E) for every essential E.  Proof (pclass2/notes.md,
##  Lemmas 3 and 8): the commutator map c_E and the cube map q_E of E (class 2,
##  Phi(E) <= Phi(S) central of exponent 3) are Aut(E)-equivariant, and
##  R_0 = rad(c_E) meet ker(q_E) <= V_E = E/Phi(E) is X-invariant (X = Out_F(E)).
##  R_0 contains the image of Phi(S), hence [V_E, T], hence [V_E, K].  So K acts
##  trivially on V_E/R_0, and c_E, q_E factor through V_E/R_0; so K centralizes
##  Phi(E) = c_E(V_E, V_E) q_E(V_E) (and Inn(E) centralizes Phi(E) <= Z(E)).
##  Hence U contains the intersection of the subgroups Phi(P), P running over the
##  S-classes of proto-essential subgroups which can be essential (Phi(P) <= Z(S) is
##  the same for the S-conjugates of P).  If it is non-trivial, no saturated F on S
##  has O_3(F) = 1.

# A bound for an Aut(S)-class P whose enumeration of automizer candidates is incomplete (29 November
# 2026; validation/incomplete_r6c3/, the lemma in r6c3_9302/notes.md):
#   Let E be elementary abelian of rank n <= 7, T = Out_S(E) elementary abelian of order 9 with
#   rank(t-1) <= 2 on E for all t in T#, and dim C_E(T) >= 4.  Then C_E(K) <> 0 for K = O^{3'}(A) of
#   every automizer candidate A (A with Sylow 3-subgroup T, a strongly 3-embedded subgroup and
#   O_3(A) = 1), so c(E) <= dim C_E(T) - 1.
# Returns that bound, or fail when the hypotheses do not hold.  On from 29 November 2026, about 06:50
# UTC: r6c3.51055, .51120 and .51121 (incomplete for a class 3^7 with Out_S = 3^2) are complete with
# it (total 3 < log_3 |Z(S)| = 4).
#
# The sharper bound (29 November 2026, about 09:30 UTC; validation/incomplete_r6c3/README.md, part 2):
#   With E, T as above (rank n with 4 <= n <= 7, ranks <= 2, without the condition on dim C_E(T)),
#   V = E has exactly one non-trivial composition factor M for K, and the image of K on M is A6 on
#   its module of dimension 4 (dim C_M(T) = 1) or SL(2,9) on GF(9)^2 (H^1(SL(2,9), M) = 0); the
#   modules of dimension 5 of M11 are excluded since their elements of order 3 have rank 3.  Put
#   V0 = C_V(K).  Then C_{V/V0}(T) = C_M(T), so dim C_E(T) - dim C_E(K) <= dim C_M(T) = 1 for A6,
#   and V/V0 = M for SL(2,9), so dim C_E(T) - dim C_E(K) = dim C_E(T) - n + 4 <= 2.  Hence
#     c(E) <= max( 1, min( 2, dim C_E(T) - n + 4 ) ).
# With FS39_U_INCOMPLETE2 := true (the default) FS39_UBoundIncomplete returns this bound.  It decides
# r6c3.51050 (total 3 < 4; the bound dim C_E(T) - 1 gave 5).
if not IsBound( FS39_U_INCOMPLETE ) then FS39_U_INCOMPLETE := true; fi;
if not IsBound( FS39_U_INCOMPLETE2 ) then FS39_U_INCOMPLETE2 := true; fi;
# (29 November 2026, 14:38 UTC; validation/incomplete_r6c3/README.md, part 3) The same bound when
# some elements of T# have rank 3 on E, provided that the elements of rank at most 2 generate T (two of
# the four subgroups of order 3; r6c3.52463: Jordan types J3+4J1 (rank 2) and J3+J2+2J1 (rank 3), four
# elements each).  The proof changes in three places:
#   * K is generated by the A-conjugates of the elements of rank at most 2 (they generate a normal
#     subgroup containing T).  With two non-trivial composition factors these act as transvections on
#     each, so the image of K on one of them is irreducible, generated by transvections, with Sylow
#     3-subgroups of order 9, which does not exist (McLaughlin).
#   * On the possible modules M all elements of order 3 of T have the same rank (2 for A6 in dimension
#     4 and SL(2,9), 3 for M11 in dimension 5, 4 in dimension 6), and the elements of rank at most 2 on
#     E have rank at most 2 on M; this leaves A6 and SL(2,9).  A6 on six components of dimension 1 has
#     elements of rank 4 in T.
#   * If O_{3'}(K) acts by scalars of GF(3^f), f >= 2, the ranks on M are multiples of f, even and at
#     most 3, so f = 2 and every element of T# is a GF(9)-transvection: SL(2,9) on GF(9)^2.
# The fixed-point part of the proof is unchanged.  FS39_U_INCOMPLETE3 := false switches this off.
# (29 November 2026, about 15:20 UTC; validation/incomplete_r6c3/README.md, part 4; r6c3.58234, all eight
# elements of T# of Jordan type J3+J2+2J1) The condition that the elements of rank at most 2 generate T is
# not needed: with two non-trivial composition factors every subgroup of order 3 of T acts as a
# transvection on one of them (its rank 2 or 3 is the sum of two positive ranks), so two of the four
# subgroups do so on the same factor, and they generate T; their K-conjugates generate K, whose image on
# that factor would be irreducible, generated by transvections, with Sylow 3-subgroups of order 9.  When
# every element of T# has rank 3, M can also be one of the two modules of dimension 5 of M11 (all
# elements of order 3 of rank 3): one has H^1 = 0 and dim C_M(T) = 2, so E/C_E(K) = M and
# dim C_E(T) - dim C_E(K) = dim C_E(T) - n + 5 <= 2; the other has dim C_M(T) = 1.  So then
#   c(E) <= max( 1, min( 2, dim C_E(T) - n + 5 ) ),
# and with an element of rank at most 2 the bound of part 2 stands.
if not IsBound( FS39_U_INCOMPLETE3 ) then FS39_U_INCOMPLETE3 := true; fi;
FS39_UBoundIncomplete := function( S, P )
    local N, T, CT, d, n, nt, ranks, eps;
    if not IsElementaryAbelian( P ) or Size( P ) > 3^7 then return fail; fi;
    N := Normalizer( S, P );
    if Index( N, P ) <> 9 then return fail; fi;
    T := FS38_AutSMatrices( S, P, N );
    if Size( T ) <> 9 or not IsElementaryAbelian( T ) then return fail; fi;
    nt := Filtered( AsList( T ), g -> not IsOne( g ) );
    ranks := List( nt, g -> RankMat( g - One( g ) ) );
    if Maximum( ranks ) > 2 then
        # (FS39_U_INCOMPLETE3) ranks at most 3
        if not ( FS39_U_INCOMPLETE2 and FS39_U_INCOMPLETE3 ) or Maximum( ranks ) > 3 then return fail; fi;
    fi;
    # all ranks 3: the modules of dimension 5 of M11 are possible (one more in the bound)
    if Minimum( ranks ) = 3 then eps := 1; else eps := 0; fi;
    CT := Intersection( P, Centralizer( S, N ) );
    d := LogInt( Size( CT ), 3 );
    if FS39_U_INCOMPLETE2 then
        n := LogInt( Size( P ), 3 );
        if n < 4 then return fail; fi;
        return Maximum( 1, Minimum( 2, d - n + 4 + eps ) );
    fi;
    if d < 4 then return fail; fi;
    return d - 1;
end;

# the test for the setup record d of FS_AllFusionSystemsSetup and the records pec of the calls of
# ProtoEssentialAutomizerCandidates (scripts/stage2.g); returns fail (not applicable) or a record
# with the bounds
FS39_UTest := function( S, d, pec )
    local z, cs, i, P, c, m, total, W, w, res, r2, inc;
    if not IsBound( d.proto ) or not IsBound( d.classcands ) then return fail; fi;
    # the classes with an incomplete enumeration: the bound of FS39_UBoundIncomplete when
    # FS39_U_INCOMPLETE is true, otherwise the test does not apply
    inc := List( d.proto.autreps, P -> ForAny( pec, x -> x.incomplete and ( IsIdenticalObj( x.P, P ) or x.P = P ) ) );
    if ForAny( pec, x -> x.incomplete ) and not ( FS39_U_INCOMPLETE and ForAll( pec, x -> not x.incomplete or ForAny( d.proto.autreps, P -> IsIdenticalObj( x.P, P ) or x.P = P ) ) ) then return fail; fi;
    z := LogInt( Size( Centre( S ) ), 3 );
    # p-class 2: the intersection of the Frattini subgroups of the classes which can be essential
    w := 0;
    if PClassPGroup( S ) = 2 then
        W := Intersection( List( d.proto.sreps, FrattiniSubgroup ) );
        w := LogInt( Size( W ), 3 );
        if w > 0 then
            return rec( logZ := z, logPhiMeet := w, ok := true, reason := "p-class 2: the Frattini subgroups of the proto-essential subgroups meet non-trivially" );
        fi;
    fi;
    total := 0; cs := [];
    for i in [ 1 .. Length( d.proto.autreps ) ] do
        P := d.proto.autreps[i];
        if inc[i] then
            c := FS39_UBoundIncomplete( S, P );
        else
            c := FS39_UCodim( S, P, d.classcands[i] );
        fi;
        if c = fail then return fail; fi;
        m := Number( d.proto.label, l -> l = i );
        Add( cs, [ Size( P ), m, c ] );
        total := total + m * c;
    od;
    if true in inc then
        res := rec( logZ := z, total := total, classes := cs, logPhiMeet := w, ok := z > total,
                    reason := "log_3 |Z(S)| > the sum of the bounds c over the S-classes of proto-essential subgroups, with the bound of FS39_UBoundIncomplete (validation/incomplete_r6c3/) for the classes with an incomplete enumeration" );
        return res;
    fi;
    res := rec( logZ := z, total := total, classes := cs, logPhiMeet := w, ok := z > total,
                reason := "log_3 |Z(S)| > the sum of the bounds c over the S-classes of proto-essential subgroups" );
    if not res.ok and FS39_USE_UREFL then
        # the reflection refinement (the lemma above): fewer hyperplanes for the index-3 classes
        r2 := FS39_UReflTest( S, d, pec );
        if r2 <> fail and r2.ok then return r2; fi;
    fi;
    return res;
end;

