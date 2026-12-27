#############################################################################
##
##  c3pre.g   A pre-test for groups of 3-class 3 (2 December 2026; not used: it costs as much as Stage 1a)
##
##  S of order 3^9 and 3-class 3, Phi = Phi(S) = P_1(S) (abelian), Z = P_2(S) (central, elementary abelian).
##  F a saturated fusion system on S, E an essential subgroup of F (or of the saturated subsystem SC_F(A) of
##  Gautam's theorem, which is what a candidate is).  Every a in Phi normalizes E ([E, a] <= Z <= Z(S) <= E).
##
##  (B) If Phi is not contained in E, then Z is not Aut_F(E)-invariant: the c_a (a in Phi) act trivially on E/Z
##      and on Z, so if Z were invariant they would lie in a normal 3-subgroup of Aut_F(E), hence in
##      O_3(Aut_F(E)) = Inn(E), and a would lie in E C_S(E) = E.
##  (A) If Phi <= E, then Phi and Z are not both Aut_F(E)-invariant: otherwise S/E stabilizes the invariant series
##      E >= Phi >= Z >= 1 ([E, S] <= Phi, [Phi, S] <= Z, [Z, S] = 1), so Aut_S(E) <= O_3(Aut_F(E)) = Inn(E).
##  (D) If Phi is not contained in E and |Z : Z meet Phi(E)| = 3, then |N_S(E) : E| = 3.  For V = E/Phi(E) and
##      R = Phi E / E <= Out_S(E) (elementary abelian, non-trivial as E is centric), e -> (a -> [e, a] Phi(E))
##      maps E onto a subgroup of Hom(R, Z Phi(E)/Phi(E)) with kernel the preimage of C_V(R), so
##      |V : C_V(R)| <= |R|: R is an offender on the faithful module V.  By Henke's theorem ([Henke 2010,
##      Thm 5.6], in the form of [van Beek, arXiv:2210.01013, Lemma 2.41]) L = O^{3'}(Out_F(E)) = SL_2(3^n)
##      with V/C_V(O^3(L)) natural; an offender in a Sylow subgroup T* of L must be all of T* (a non-trivial
##      subgroup A of T* has |V : C_V(A)| >= 3^n), so R = Out_S(E) = T* and [V, R] maps onto [V/C_V(O^3(L)), T*],
##      of order 3^n; as [V, R] <= Z Phi(E)/Phi(E) has order 3, n = 1.
##  Then, with the candidates C of Gautam's theorem filtered by the usual cheap conditions and by (A), (B), (D):
##  (R3 for Z and for Phi, as in the addendum, Lemma "gautamuse"(b)) if Z (or Phi) is contained in and
##  characteristic in every remaining candidate, it is normal in F, against O_3(F) = 1; if no candidate
##  remains, F has no essential subgroup.  "Characteristic" is tested through a list of visibly characteristic
##  subgroups of E.
##
##  FS39_C3Pre( S ) returns a rejection reason (a string) or fail (then the full Stage 1a decides).  It only
##  rejects groups which have no saturated fusion system with O_3(F) = 1, so it can be put in front of FS38_Cheap.
##
#############################################################################

# visibly characteristic subgroups of E
FS39_C3VisibleChars := function( E )
    local P, F, ZE, D, L;
    P := PCentralSeries( E, 3 ); F := FrattiniSubgroup( E ); ZE := Centre( E ); D := DerivedSubgroup( E );
    L := Concatenation( P, [ F, ZE, D, Intersection( ZE, F ), Intersection( ZE, D ), ClosureGroup( F, ZE ), ClosureGroup( D, ZE ),
          Centralizer( E, F ), Centralizer( E, D ), Omega( ZE, 3 ), Agemo( E, 3 ), Agemo( ZE, 3 ), CommutatorSubgroup( D, E ),
          CommutatorSubgroup( F, E ) ] );
    Append( L, UpperCentralSeries( E ) );
    return L;
end;

FS39_C3PreCounts := rec( groups := 0, nocand := 0, znormal := 0, phinormal := 0, passed := 0 );

FS39_C3Pre := function( S )
    local Z, Phi, keep, E, N, idx, PhiE, elab, L, inPhi;
    FS39_C3PreCounts.groups := FS39_C3PreCounts.groups + 1;
    if PClassPGroup( S ) <> 3 then return fail; fi;
    if Index( S, Centre( S ) ) <= 9 then return fail; fi;       # FS38_Cheap rejects these at once
    Z := PCentralSeries( S, 3 )[3];
    Phi := FrattiniSubgroup( S );
    keep := [];
    for E in FS38_Candidates( S ) do
        if Size( E ) <= 3 or IsCyclic( E ) then continue; fi;
        N := Normalizer( S, E );
        idx := Index( N, E );
        if idx = 1 then continue; fi;
        if idx > 3 and Size( E ) < idx^2 then continue; fi;
        PhiE := FrattiniSubgroup( E );
        if Index( E, PhiE ) < idx^2 then continue; fi;
        if not IsSubset( E, Centralizer( S, E ) ) then continue; fi;
        elab := IsElementaryAbelian( E );
        if not elab and not FS38_FaithfulOnFrattiniQuotient( N, E, PhiE ) then continue; fi;
        if not IsSubset( E, Z ) then Error( "FS39_C3Pre: a centric subgroup does not contain P_2(S)" ); fi;
        inPhi := IsSubset( E, Phi );
        if not inPhi and idx > 3 and Index( Z, Intersection( Z, PhiE ) ) = 3 then continue; fi;     # (D)
        L := FS39_C3VisibleChars( E );
        if not inPhi and Z in L then continue; fi;                                                  # (B)
        if inPhi and Z in L and Phi in L then continue; fi;                                         # (A)
        Add( keep, [ E, Z in L, inPhi and Phi in L ] );
    od;
    if Length( keep ) = 0 then
        FS39_C3PreCounts.nocand := FS39_C3PreCounts.nocand + 1;
        return "no candidate essential subgroup (3-class 3 pre-test)";
    fi;
    if ForAll( keep, x -> x[2] ) then
        FS39_C3PreCounts.znormal := FS39_C3PreCounts.znormal + 1;
        return "P_2(S) characteristic in all candidates (3-class 3 pre-test)";
    fi;
    if ForAll( keep, x -> x[3] ) then
        FS39_C3PreCounts.phinormal := FS39_C3PreCounts.phinormal + 1;
        return "Phi(S) characteristic in all candidates (3-class 3 pre-test)";
    fi;
    FS39_C3PreCounts.passed := FS39_C3PreCounts.passed + 1;
    return fail;
end;
