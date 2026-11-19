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

# the test for the setup record d of FS_AllFusionSystemsSetup and the records pec of the calls of
# ProtoEssentialAutomizerCandidates (scripts/stage2.g); returns fail (not applicable) or a record
# with the bounds
FS39_UTest := function( S, d, pec )
    local z, cs, i, P, c, m, total, W, w;
    if not IsBound( d.proto ) or not IsBound( d.classcands ) then return fail; fi;
    if ForAny( pec, x -> x.incomplete ) then return fail; fi;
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
        c := FS39_UCodim( S, P, d.classcands[i] );
        if c = fail then return fail; fi;
        m := Number( d.proto.label, l -> l = i );
        Add( cs, [ Size( P ), m, c ] );
        total := total + m * c;
    od;
    return rec( logZ := z, total := total, classes := cs, logPhiMeet := w, ok := z > total,
                reason := "log_3 |Z(S)| > the sum of the bounds c over the S-classes of proto-essential subgroups" );
end;
