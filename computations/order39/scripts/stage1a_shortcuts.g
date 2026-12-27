#############################################################################
##
##  stage1a_shortcuts.g   Shortcuts in Stage 1a with the same outcome
##                        (24 November 2026).  Read after reduce.g and
##                        radical_chains.g (scripts/stage1a.g).
##
##  A timer profile of FS38_Cheap on the slow parts of r4c4 (helper C's units
##  u4479-u4481, 1.6-2.1 s per group) and of r3c4 (u737, 1.85 s per group)
##  showed two steps whose work can be saved without changing any outcome
##  (validation/stage1a_shortcuts/).  Items 3 and 4 came from later profiles.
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
##  of them off (items 1-3 here, item 4 below).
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

##  4. The centralizing part of a stability kernel (FS39_KERNEL_CM, added on 24 November
##     2026).  FS38_StabilityKernel (reduce.g) and the chain search of
##     FS38_ExtraRadicalTest (radical_chains.g) both replace a subgroup C of N = N_S(E) by
##     its part centralizing a factor D'/D of two characteristic subgroups D < D' of E
##     (both normal in N), { c in C : [D', c] <= D }, which they compute in the quotient of
##     <C, D'> by D.  The same subgroup is
##        C,  if [x, c] lies in D for all generators x of D' and c of C (no quotient);
##        else C meets the preimages of the centralizers of xD in N/D for the generators x
##        of D' failing this test, CentralizerModulo( N, D, x ) (computed down the pc
##        series, again without a quotient group).
##     A centralizer of a set of elements is a subgroup, so the generators suffice.  The
##     subgroups are equal, so the outcome is the same.  FS39_KERNEL_CM := false (before
##     this file is read) switches it off.
# (on since 24 November 2026, about 14:05 UTC: 810 of 810 kernels equal in validation/stage1a_shortcuts/
# chain_profile/kernel2.txt; A/B ab5_off.txt/ab5_on.txt: 420 groups, 0 lines different, -10%)
if not IsBound( FS39_KERNEL_CM ) then FS39_KERNEL_CM := FS39_USE_STAGE1A_SHORTCUTS; fi;
FS39_KC_Counts := rec( steps := 0, skipped := 0 );

# { c in C : [D2, c] <= D }, for subgroups C <= N and D <= D2 of N with D normal in N
FS39_CentralizingPart := function( N, C, D, D2 )
    local gC, fails, x;
    FS39_KC_Counts.steps := FS39_KC_Counts.steps + 1;
    gC := GeneratorsOfGroup( C );
    fails := Filtered( GeneratorsOfGroup( D2 ), x -> ForAny( gC, c -> not Comm( x, c ) in D ) );
    if Length( fails ) = 0 then FS39_KC_Counts.skipped := FS39_KC_Counts.skipped + 1; return C; fi;
    for x in fails do C := Intersection( C, CentralizerModulo( N, D, x ) ); od;
    return C;
end;

# FS38_StabilityKernel of reduce.g with this step (the same loop, the same early exits); the
# version of reduce.g is kept as FS39_StabilityKernelQuotients and used when FS39_KERNEL_CM is
# false at the time of the call (the guard keeps it when this file is read twice)
if not IsBound( FS39_StabilityKernelQuotients ) then FS39_StabilityKernelQuotients := FS38_StabilityKernel; fi;
FS38_StabilityKernel := function( N, pairs, E... )
    local C, pr;
    if not FS39_KERNEL_CM then return CallFuncList( FS39_StabilityKernelQuotients, Concatenation( [ N, pairs ], E ) ); fi;
    C := N;
    for pr in pairs do
        if Length( E ) > 0 and IsSubset( E[1], C ) then break; fi;
        C := FS39_CentralizingPart( N, C, pr[1], pr[2] );
        if Size( C ) = 1 then break; fi;
    od;
    return C;
end;

##  5. The order test through cheap characteristic subgroups first (FS39_EARLY_ORDER, added on
##     24 November 2026).  The lemma of item 2 holds for every chain of characteristic subgroups,
##     not only for chains through the covering pairs of FS38_CharList( E ).  Before
##     FS38_CharList is computed, FS38_ExtraEarlyOrderTest looks for a chain 1 < ... < E through
##     a few cheap characteristic subgroups (the centre, the Frattini subgroup, the derived
##     subgroup, Agemo_1, the lower central series, the lower exponent-3 central series,
##     Omega_1 of the centre, the centre of the Frattini subgroup, and their pairwise
##     intersections and products), with any two members as consecutive terms, whose factors
##     all have Frattini rank below ord_r(3) for a prime r dividing FS38_RequiredDivisor( type ).
##     Such a chain shows that r does not divide |Aut(E)|, so the order test after Aut(E) would
##     reject E (if nothing rejects it before); the outcome is the same.  In samples of r3c4 it
##     caught all 440 candidates of type 3^2 at about half the cost of FS38_CharList; in the A/B
##     test it decided 4396 of 5137 order tests (validation/stage1a_shortcuts/).
# (on since 24 November 2026, about 14:17 UTC: A/B ab6_ref.txt/ab6_on.txt, 420 groups, 0 lines different;
# -8% to -13% on the r3c4 samples, about 0 on r4c4; 4396 of 5137 order tests decided here)
if not IsBound( FS39_EARLY_ORDER ) then FS39_EARLY_ORDER := FS39_USE_STAGE1A_SHORTCUTS; fi;
FS39_EO_Counts := rec( calls := 0, rejected := 0 );

# the cheap characteristic subgroups of X (see above), without 1 and X
FS39_CheapCharList := function( X )
    local base, L, i, j, n, add, out;
    n := Size( X );
    base := [ Center( X ), FrattiniSubgroup( X ), DerivedSubgroup( X ), Agemo( X, 3 ) ];
    L := LowerCentralSeriesOfGroup( X ); Append( base, L{[ 3 .. Length( L ) ]} );
    Append( base, PCentralSeries( X, 3 ) );
    Add( base, Omega( Center( X ), 3 ) );
    Add( base, Center( FrattiniSubgroup( X ) ) );
    base := Filtered( DuplicateFreeList( base ), U -> Size( U ) > 1 and Size( U ) < n );
    out := ShallowCopy( base );
    add := function( U ) if Size( U ) > 1 and Size( U ) < n and not U in out then Add( out, U ); fi; end;
    for i in [ 1 .. Length( base ) ] do
        for j in [ i + 1 .. Length( base ) ] do
            add( Intersection( base[i], base[j] ) ); add( ClosureGroup( base[i], base[j] ) );
        od;
    od;
    return out;
end;

# is there a chain 1 = M_0 < M_1 < ... < M_k = E of members of L (with 1 and E) whose factors
# M_i/M_(i-1) all have Frattini rank log_3 |M_i : Phi(M_i) M_(i-1)| below d0?
FS39_DagSmallChain := function( E, L, d0 )
    local M, n, reach, i, j;
    M := Concatenation( [ TrivialSubgroup( E ) ], L, [ E ] );
    SortBy( M, Size ); n := Length( M );
    reach := List( M, x -> false ); reach[1] := true;
    for j in [ 2 .. n ] do
        for i in [ 1 .. j - 1 ] do
            if not reach[i] or Size( M[i] ) >= Size( M[j] ) or not IsSubset( M[j], M[i] ) then continue; fi;
            if Size( M[j] ) / Size( M[i] ) < 3^d0 or Size( M[j] ) / Size( ClosureGroup( FrattiniSubgroup( M[j] ), M[i] ) ) < 3^d0 then
                reach[j] := true; break;
            fi;
        od;
    od;
    return reach[n];
end;

FS38_ExtraEarlyOrderTest := function( E, type )
    local m, L0, r;
    if not FS39_EARLY_ORDER then return false; fi;
    m := FS38_RequiredDivisor( type );
    if m = 1 then return false; fi;
    FS39_EO_Counts.calls := FS39_EO_Counts.calls + 1;
    L0 := FS39_CheapCharList( E );
    for r in Set( Factors( m ) ) do
        if FS39_DagSmallChain( E, L0, FS39_OC_Ord3( r ) ) then
            FS39_EO_Counts.rejected := FS39_EO_Counts.rejected + 1;
            return true;
        fi;
    od;
    return false;
end;
