#############################################################################
##
##  stage1a_shortcuts.g   Two shortcuts in Stage 1a with the same outcome
##                        (24 November 2026).  Read after reduce.g and
##                        radical_chains.g (scripts/stage1a.g).
##
##  A timer profile of FS38_Cheap on the slow parts of r4c4 (helper C's units
##  u4479-u4481, 1.6-2.1 s per group) and of r3c4 (u737, 1.85 s per group)
##  showed two steps whose work can be saved without changing any outcome
##  (validation/stage1a_shortcuts/).
##
##  1. The centralizer test.  FS38_Cheap tests C_S(E) <= E for every candidate E
##     that passes the Frattini index test, and then, for E not elementary
##     abelian, whether N_S(E)/E acts faithfully on E/Phi(E).  The second test
##     implies the first: C_S(E) normalizes E, so it lies in N = N_S(E), and an
##     element of C_S(E) outside E would act trivially on E, hence on E/Phi(E).
##     The centralizer took 190-400 ms per group in the samples and rejected no
##     candidate.  With FS38_CENTRIC_BY_FAITHFUL it is computed only for
##     elementary abelian E (where the faithful test is not made).
##
##  2. The order of Aut(E) through characteristic series.  For a non-cyclic
##     type of N_S(E)/E, FS38_Cheap rejects E unless FS38_RequiredDivisor( type )
##     divides |Aut(E)| (a simple section of Out_F(E) forced by the type), after
##     the stability kernel of the characteristic subgroups and after
##     AutomorphismGroupPGroup.  A cheaper necessary condition:
##
##     Lemma.  Let 1 = E_0 < E_1 < ... < E_k = E be characteristic subgroups of a
##     finite p-group E and r a prime other than p dividing |Aut(E)|.  Then
##     d(E_i/E_(i-1)) >= ord_r(p) for some i, where d is the minimal number of
##     generators and ord_r(p) the multiplicative order of p modulo r.
##
##     Proof.  Let a in Aut(E) have order r.  If a acted trivially on every
##     factor E_i/E_(i-1), it would lie in the stability group of the series, a
##     p-group (an automorphism of order prime to p centralizing N and G/N
##     centralizes G, by induction on the length).  So a induces an automorphism
##     of order r of some factor F = E_i/E_(i-1), and of F/Phi(F) (the kernel of
##     Aut(F) -> Aut(F/Phi(F)) is a p-group, Burnside), so r divides
##     |GL(d(F), p)|, i.e. p^j = 1 mod r for some j <= d(F).
##
##     So if, for some prime r dividing FS38_RequiredDivisor( type ), there is a
##     chain from 1 to E through the covering pairs of the subgroups of
##     FS38_CharList( E ) (all characteristic) whose factors all need fewer than
##     ord_r(3) generators, then r does not divide |Aut(E)| and the order test of
##     FS38_Cheap rejects E.  FS38_ExtraOrderTest rejects it before the stability
##     kernel and the automorphism group.  (In the samples it caught 229 of 293,
##     255 of 277, 420 of 420 and 42 of 43 candidates of type 3^2 reaching the
##     chain step, none of them kept, at about 2-3 ms per group.)
##
##  3. The type of N_S(E)/E (FS38_TYPE_LATE, added at 06:45 UTC on 24 November
##     2026).  The Frattini index test |E:Phi(E)| >= |N_S(E):E|^2 is made before
##     the quotient N_S(E)/E is formed, since it only needs the index.  For
##     |N_S(E):E| = 9 the type is read off the generators of N_S(E): the quotient
##     is abelian of order 9, and cyclic iff the cube of some generator lies
##     outside E.  Both tests reject, so the kept candidates are the same; in
##     the samples the type was the same in all 978 cases
##     (validation/stage1a_shortcuts/micro.g).  The radical test now reads "N/E
##     cyclic" from the type, which starts with C exactly for the cyclic types.
##
##  FS39_USE_STAGE1A_SHORTCUTS := false (before this file is read) switches all
##  three off.
##
if not IsBound( FS39_USE_STAGE1A_SHORTCUTS ) then FS39_USE_STAGE1A_SHORTCUTS := true; fi;
FS38_CENTRIC_BY_FAITHFUL := FS39_USE_STAGE1A_SHORTCUTS;
FS38_TYPE_LATE := FS39_USE_STAGE1A_SHORTCUTS;
FS39_OC_Counts := rec( calls := 0, rejected := 0 );

# the multiplicative order of 3 modulo the prime r <> 3
FS39_OC_Ord3 := function( r )
    local k, x;
    k := 1; x := 3 mod r;
    while x <> 1 do x := ( x * 3 ) mod r; k := k + 1; od;
    return k;
end;

# is there a chain from 1 to E through the covering pairs (FS38_CoveringPairs: [ D, D' ], the
# subgroups of the list sorted by order, the pairs in increasing order of D) whose factors D'/D
# all need fewer than d0 generators?
FS39_OC_SmallChain := function( E, pairs, d0 )
    local reached, pr, D, D2, k;
    reached := [ ];
    for pr in pairs do
        D := pr[1]; D2 := pr[2];
        if Size( D ) > 1 and not ForAny( reached, R -> IsIdenticalObj( R, D ) ) then continue; fi;
        if ForAny( reached, R -> IsIdenticalObj( R, D2 ) ) then continue; fi;
        # d(D'/D) = log_3 |D' : Phi(D') D| <= log_3 |D' : D|
        k := Size( D2 ) / Size( D );
        if k >= 3^d0 then
            k := Size( D2 ) / Size( ClosureGroup( FrattiniSubgroup( D2 ), D ) );
            if k >= 3^d0 then continue; fi;
        fi;
        if Size( D2 ) = Size( E ) then return true; fi;
        Add( reached, D2 );
    od;
    return false;
end;

FS38_ExtraOrderTest := function( E, pairs, type )
    local m, r;
    if not FS39_USE_STAGE1A_SHORTCUTS then return false; fi;
    m := FS38_RequiredDivisor( type );
    if m = 1 then return false; fi;
    FS39_OC_Counts.calls := FS39_OC_Counts.calls + 1;
    for r in Set( Factors( m ) ) do
        if FS39_OC_SmallChain( E, pairs, FS39_OC_Ord3( r ) ) then
            FS39_OC_Counts.rejected := FS39_OC_Counts.rejected + 1;
            return true;
        fi;
    od;
    return false;
end;
