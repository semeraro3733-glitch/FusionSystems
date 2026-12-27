#############################################################################
##
##  stage1a_lazy.g   FS38_Cheap in two passes: rule (R3) before the automorphism step, |Aut(E)| by the
##                   presentation of E, Aut(E) carried over between candidates with the same presentation, and the
##                   per-candidate tests of the Stage 1b prefilter in pass 1 (9 December 2026).
##
##  FS38_Cheap (../order38/scripts/reduce.g) takes the candidates E of a group S one after the other through the cheap
##  tests (type, Frattini index, faithful action, classes, order tests, stability kernel, the further radical test) and
##  then through the automorphism step: |Aut(E)| by autpgrp, rejection if it is a power of 3 or not divisible by
##  FS38_RequiredDivisor( type ), then the radical test FS38_RadicalTestGL with the generators of Aut(E).  After the
##  loop it applies (R3), (R3'), (R3a) to the candidates kept.  In a profile of 60 groups of the family q425 (unit 95)
##  autpgrp took 64 of 109 s, and in 31 of the 60 groups no candidate was kept.
##
##  FS39_CheapLazy( S ) makes the same tests in two passes:
##    1. every candidate through the cheap tests, as in FS38_Cheap; the elementary abelian candidates kept by the
##       GL tables are kept, the others wait for the automorphism step;
##    2. (R3) before the automorphism step: for W in FS38_CharList( S ), in order, the waiting candidates that do not
##       contain W as a member of their list FS38_CharList( E ) (the "blockers" of W; an elementary abelian candidate
##       kept by the tables, with the list [ E ], blocks every W <> E) go through the automorphism step, until one of
##       them is kept.  If none is kept, the group is rejected with the reason "characteristic subgroup of order |W|
##       in all candidates [(R3) before the automorphism step; k of n candidates decided]".
##    3. otherwise the remaining candidates go through the automorphism step in their order, and the rest is FS38_Cheap
##       word for word ("no candidate essential subgroup", (R3), (R3'), (R3a), or survival with the same records).
##  Soundness of 2: the candidates kept by FS38_Cheap are those kept in the automorphism step (and the elementary
##  abelian ones).  If no blocker of W is kept, each kept candidate E contains W and has W in FS38_CharList( E ), so
##  (R3) holds for W (W is characteristic in S, contained in every candidate and characteristic in it: by Alperin's
##  theorem W is normal in every saturated F on S whose essential subgroups are among the candidates, against
##  O_3(F) = 1), or no candidate is kept at all.  FS38_Cheap rejects the group in both cases, with the reason "no
##  candidate essential subgroup" or "characteristic subgroup of order |W'| in all candidates" for the first W' that
##  works.  So the decisions are those of FS38_Cheap, and the lines differ only in the reason of such rejections; a
##  group that survives has the same line (the same candidates and records).  This is the argument of
##  scripts/cheap_defer.g (a rejection by (R3) for a superset of the candidates is valid).
##  The automorphism step itself is that of FS38_Cheap, with one change: for |E| > 3^6, |Aut(E)| is kept in a store
##  under the presentation of E (|E| and CodePcgs of the canonical pcgs of E relative to the family pcgs of S, as key1
##  of scripts/stage1a_cache.g: two candidates with the same key are isomorphic), and the size tests of a candidate
##  with a known presentation use the stored order instead of autpgrp; Aut(E) itself is computed when the radical test
##  needs it (and its order compared with the stored one).  FS38_AutSizeCache serves |E| <= 3^6 as before.
##
##  Transport (FS39_LZ_TRANSPORT, from 9 December 2026, about 11:00 UTC): for |E| > 3^6, Aut(E) itself is carried over
##  from the first candidate with the same key (in the same GAP process).  Two candidates E, E' with the same key have
##  the same pc presentation, so c_i -> c'_i (c, c' their canonical pcgs) is an isomorphism phi: E -> E', and the
##  automorphisms of E' are the maps phi^-1 alpha phi (maps on the right), alpha in Aut(E).  The store keeps |Aut(E)|,
##  glOrder, agOrder and, for each generator alpha in glAutos and agAutos of the record of autpgrp, the exponent vectors
##  of alpha(c_i) with respect to c; the record for E' has as generators the automorphisms that map c'_i to the
##  elements with these exponent vectors with respect to c'.  These generate Aut(E'), and the tests use only the
##  generators glAutos and agAutos (the radical test, (R3'), the prefilter of Stage 1b) and the orders, so the decisions
##  and lines are those of autpgrp (validation/stage1a_lazy/README.md, "Aut(E) carried over").  FS39_LZ_TVERIFY := true
##  computes Aut(E) by autpgrp as well and compares (an error if the orders, the images in GL(E/Phi(E)) or the
##  automorphism property differ).  A record marked "deferred" (scripts/cheap_defer.g) is not stored, nor (from
##  9 December 2026, 12:10 UTC) a record that is not one of autpgrp: scripts/extraspecial.g answers for 3^{1+6}_+
##  with a record without glOrder and agOrder (found by the positive control on known.2), and nothing is
##  carried over once AutomorphismGroupPGroup is no longer the function it was when this file was read.
##
##  Early exclusion (FS39_LZ_E34, from 9 December 2026, 12:29 UTC): the per-candidate tests of the prefilter of
##  Stage 1b (FS39_PreFilter1b of scripts/stage1b.g) are made in pass 1, for each S-class of candidates before the chain
##  test and the automorphism step: if |N_S(E) : E| = 9, FS39_Pattern32Candidates (scripts/pattern32.g) when N_S(E)/E
##  is elementary abelian, FS39_E34Test (scripts/e34.g) when |E| = 3^7 and |Phi(E)| = 3, FS39_EabTest when E is abelian
##  of order 3^6 with |Phi(E)| = 3; and FS39_TableTest for an elementary abelian candidate kept by the GL tables.  As in
##  the prefilter, a group of p-class 2 gets only FS39_Pattern32Candidates (its prefilter has its own filter for p-class
##  2 instead of that of e34.g), and no test is made when the prefilter does not run e34.g (FS39_PREFILTER_E34,
##  FS39_USE_E34; 12:25 UTC: before, the tests of e34.g were made in every p-class, which is sound but changed the
##  outcome of p-class 2 groups and took 130 s in Stage 1a of known.3).  Each
##  test depends only on S and E and shows that E, fully normalised, is essential in no saturated fusion system on S, so
##  the candidates left still contain a fully normalised representative of every class of essential subgroups, and
##  (R3), (R3'), (R3a) (with the characteristic check of scripts/r3a_rule.g) and "no candidate" apply to them.  The
##  prefilter applies the same tests to the candidates of a survivor and then the same rules, and every subset of a set
##  of candidates that a rule rejects is rejected too (by the same rule, or as empty); so a group survives Stage 1a and
##  the prefilter now exactly when it did before, and is rejected in Stage 1a more often, without the automorphism groups
##  of the excluded candidates
##  (validation/stage1a_lazy/README.md, "The prefilter tests in pass 1").  A rejection after such exclusions carries the
##  note "[pattern32.g/e34.g before the automorphism step: n candidates excluded]", and the record of a survivor lists
##  only the candidates left.  FS39_LZ_E34 := false (FS39_LZ_PATTERN32 := false for pattern32.g alone) before this file
##  is read: as before.
##
##  Point test (FS39_LZ_POINTS, from 9 December 2026): before autpgrp, for a candidate E of order > 3^6 whose type T
##  has D = FS38_RequiredDivisor( T ) > 1 (D is prime to 3).  The kernel of Aut(E) -> GL(V), V = E/Phi(E), is a
##  3-group (Burnside), so Aut(E) and its image A in GL(V) have the same 3'-part.  For a point <v> of V let M_v be its
##  preimage in E (M_v = <x, Phi(E)> for an x in E with image v).  An automorphism of E maps M_v onto the preimage of
##  the image point, so the number |Agemo_1(M_v)| (GAP's Agemo( M, 3 ): the subgroup generated by the cubes of all
##  elements) is constant on the A-orbits of points, and A stabilises the partition of the (3^r - 1)/2 points
##  (r = dim V) by this number.  Let q be a prime dividing D and m the order of 3 modulo q.  An element g of order q
##  of GL(V) has V = C_V(g) + [V, g] with [V, g] a sum of j >= 1 irreducible modules of dimension m; its fixed points
##  are the points of C_V(g) (an eigenvalue -1 would make its order even), of dimension k = r - j m, and its other
##  orbits on the points have length q.  If g stabilises the partition, then for k = 0 every part has a size
##  divisible by q, and for k = 1 (one fixed point) all parts but one do and that one has a size = 1 mod q.  If every
##  possible k (k = r - j m >= 0, j >= 1) is 0 or 1 and the sizes of the parts fail the condition of each of them,
##  or if m > r (GL(V) has no element of order q), then q does not divide |A|, nor |Aut(E)|, so D does not divide
##  |Aut(E)| and the order test of FS38_Cheap rejects E.  The test then rejects E without autpgrp; otherwise autpgrp
##  follows as before.  So the decisions and the lines are the same; |Aut(E)| and Aut(E) of a candidate rejected by
##  the test are not stored.  The partition is only formed for r <= 5 (at most 121 points).  In the profile of the q425 sample (120 groups) autpgrp
##  took 42 of 134 s, 36 s of it for 273 candidates of order 3^7 that the order test then rejects; the test rejects
##  261 of them (for rank 4 and T = 3^2, e.g. by a partition of the 40 points into 13 + 27), and the sample takes
##  108 s instead of 141 s, with the same lines (validation/stage1a_points/README.md).  The test is made only here:
##  in the cheap order test of pass 1 (FS38_ExtraEarlyOrderTest) it made a sample of the r4c3 units slower.
##  FS39_LZ_POINTS := false: as before; "verify": the test is made and autpgrp as well, with an error if the order
##  test keeps a candidate that the test rejects.
##
##  Faster FS38_CharList (FS39_LZ_CHARLIST, from 9 December 2026).  The list of FS38_CharList( X ) (reduce.g of
##  order38: Z(X), Phi(X), X', Agemo_1(X), gamma_3(X), the second term of the upper central series, Omega_1(Z(X)),
##  Z(Phi(X)), C_X(X'), then the closure under pairwise intersections and products) is computed by FS39_FC_CharList with
##  the same subgroups in the same order, but less work.  Let c be the class of X (from the lower central series).
##  (1) The second term of UpperCentralSeriesOfGroup( X ) = [ X, Z_{c-1}, ..., Z_1, 1 ] is Z_{c-1}(X): for c = 2 this
##  is Z(X), already in the list; for c = 3 it is Z_2(X), the preimage of the centre of X/Z(X), one quotient instead of
##  the whole series; for c >= 4 the library series is used.  (2) For c <= 2, X' is central, so C_X(X') = X (dropped
##  from the list as before); for c >= 3, C_X(X') is the intersection of the centralizers of the minimal generators of
##  X'.  (3) For c <= 2, X is regular (c < 3), and Agemo_1(X) is the normal closure K of the cubes of a pcgs of X: X/K is
##  regular and generated by elements of order 3, so it has exponent 3 and Agemo_1(X) <= K <= Agemo_1(X); for c >= 3
##  the library function.  Every term is the same subgroup as before, and the order of the list is fixed by the order
##  of the steps, so the list is the same.  FS39_FC_Cached adds a store: the key of X is |X| and CodePcgs of the
##  canonical pcgs c of X (relative to its family pcgs); two groups with the same key are isomorphic by c_i -> c'_i,
##  and every step of FS38_CharList commutes with isomorphisms (the list is defined group-theoretically, its order by
##  the steps), so the list of X' is the image of the stored list, which keeps each subgroup as the exponent vectors
##  (relative to c) of its generators.  On the 1242 candidates of the q425 sample for which Stage 1a computes the list,
##  the lists of reduce.g, of FS39_FC_CharList and of FS39_FC_Cached (637 hits) are identical, and they take 21.7 s,
##  10.5 s and 6.6 s (validation/stage1a_charlist/README.md).  Installed as the function behind the one-place memory
##  of scripts/stage1a_cache.g (FS39_EC_CharListOrig), or as FS38_CharList if that file is not read; the function of
##  reduce.g stays available as FS39_FC_Orig.  FS39_LZ_CHARLIST := false before this file is read: as before;
##  "verify": the list of reduce.g is used, and FS39_FC_Cached is computed as well, with an error if the lists differ.
##
##  Stores for three tests (FS39_LZ_KEYS, from 9 December 2026).  Let c be the canonical pcgs of a candidate E
##  (relative to the family pcgs of S), n_1, ..., n_k the elements of the canonical pcgs of N = N_S(E) outside E (with E
##  they generate N), key1 = [ |E|, CodePcgs( c ) ] and key2 = [ key1, the exponent vectors of c_i^(n_j) relative to
##  c ].  Two candidates with the same key1 are isomorphic by c_i -> c'_i (the same presentation); with the same key2
##  this map also carries the conjugation by n_j to that by n_j', so it carries Aut_N(E) to Aut_N'(E').  The candidates
##  that reach the tests below are centric (they passed the faithful test), so C_N(E) = Z(E): an element of N lies in E
##  if and only if its automorphism of E is inner, and the subgroups of N between Z(E) and N correspond to the subgroups
##  of Aut_N(E).  Hence
##    (a) the cheap order test FS38_ExtraEarlyOrderTest( E, type ) of pass 1 depends only on the isomorphism type of
##        E and on m = FS38_RequiredDivisor( type ) (it looks for chains of characteristic subgroups of E whose
##        factors are too small for an element of order r, for the primes r dividing m): stored under [ m, key1 ];
##    (b) the further radical test FS38_ExtraRadicalTest( N, E, FS38_CharList( E ) ) of pass 1 depends only on the
##        isomorphism type of the pair (E, Aut_N(E)): its subgroups of E are characteristic and found in an order fixed
##        by the steps (FS38_CharList commutes with isomorphisms, see below), and it asks whether the elements of N (or
##        of a subgroup found from N) that centralize the factors of a chain lie in E, that is, whether their
##        automorphisms are inner; stored under key2 (only when it acts: |E| > 3^6 and |N : E| = 3);
##    (c) the radical test of the automorphism step (FS38_RadicalTestGL: whether the image of Aut_N(E) in
##        GL(E/Phi(E)) meets O_3 of the image of Aut(E) trivially, and for a type that is not cyclic whether the image
##        of Aut(E) is soluble) depends only on the isomorphism type of the pair and on the type: its outcome is stored
##        under [ type, key2 ].  When the stored outcome is a rejection, Aut(E) is not computed.
##  A candidate whose key was seen before gets the stored answer, so the decisions and the lines are the same.  The
##  stores are used only while the three functions (and AutomorphismGroupPGroup) are those present when this file was
##  read, so that a later replacement (the deferring wrapper of scripts/cheap_defer.g, a profile) gets its own answers.
##  In a profile of the q425 sample (120 groups, 71.8 s) the test (a) took 6.8 s for 1869 candidates with 885 keys, (b)
##  7.1 s for 136 with 94 keys, (c) 10.1 s for 80 with 39 keys; on 40 groups of the family p9 (2187#9134, 33.6 s), (a)
##  0.2 s, (b) 4.2 s for 120 with 92 keys, (c) 5.3 s for 86 with 58 keys.  With the stores the q425 sample took 59.6 s
##  instead of 70.8 s and the p9 sample 30.7 s instead of 34.1 s, with the same lines (validation/stage1a_keys/README.md).
##  FS39_LZ_KEYS := false before this file is read: as before; "verify": each test is made for every candidate, with an
##  error if a stored answer differs.
##
##  FS39_LZ_SIZES := false switches the store of orders off, FS39_LZ_TRANSPORT := false the transport.  Reading this
##  file installs FS39_CheapLazy as FS39_CheapPlain, the function that FS38_Cheap calls through the (R3a) wrapper of
##  scripts/r3a_rule.g (so the R3a check stays); the function of reduce.g stays available as FS39_CheapLazyOrig.  Use
##  it with FS39_CHAIN_CACHE = false if scripts/stage1a_cache.g is read (its chain cache computes Aut(E) of every new
##  candidate in pass 1; with the chain cache on, the store (a) is not used, since that wrapper's answer depends on
##  Aut_N(E) too: from 13 December 2026).
##
if not IsBound( FS39_LZ_SIZES ) then FS39_LZ_SIZES := true; fi;
if not IsBound( FS39_LZ_TRANSPORT ) then FS39_LZ_TRANSPORT := true; fi;
if not IsBound( FS39_LZ_TVERIFY ) then FS39_LZ_TVERIFY := false; fi;
FS39_LZ_MAX := 20000;
FS39_LZ_DMAX := 4000;
FS39_LZ_PRIME := 1152921504606846883;     # a prime below 2^60
FS39_LZ_Store := rec(); FS39_LZ_N := 0;
FS39_LZ_DStore := rec(); FS39_LZ_DN := 0;
FS39_LZ_Counts := rec( groups := 0, lazy := 0, skipped := 0, sizehits := 0, auts := 0, transported := 0, verified := 0,
                       e34 := 0, p32 := 0, tab := 0, points := 0, pointcalls := 0, pointms := 0, pointsverified := 0 );
if not IsBound( FS39_LZ_POINTS ) then FS39_LZ_POINTS := true; fi;
# (early exclusion) the per-candidate tests of the prefilter of Stage 1b (FS39_PreFilter1b, scripts/stage1b.g):
# FS39_Pattern32Candidates (scripts/pattern32.g), FS39_E34Test, FS39_EabTest and FS39_TableTest (scripts/e34.g).
# Each depends only on S and the candidate E and shows that E is essential in no saturated fusion system on S (as a
# fully normalised subgroup), so they are applied in pass 1 to each S-class of candidates, before the automorphism
# step.  The conditions that need nothing new (|N_S(E) : E| = 9, |Phi(E)| = 3, the type of N_S(E)/E) come first, so
# that the tests run only for the classes they can exclude.  FS39_LZ_E34 := false: as before.
if not IsBound( FS39_LZ_E34 ) then FS39_LZ_E34 := true; fi;
if not IsBound( FS39_LZ_PATTERN32 ) then FS39_LZ_PATTERN32 := true; fi;
if not IsBound( FS38_Timers.e34 ) then FS38_Timers.e34 := 0; fi;
# which tests the prefilter (FS39_PreFilter1b) applies to the candidates of S: 1 for p-class 2 (pattern32.g only; its
# p-class 2 filter follows in Stage 1b), 2 when it runs the filter of e34.g (pattern32.g, then e34.g), 0 otherwise
FS39_LZ_PreTests := function( S )
    if PClassPGroup( S ) = 2 then return 1; fi;
    if IsBound( FS39_PREFILTER_E34 ) and FS39_PREFILTER_E34 = true and IsBound( FS39_E34Filter )
       and IsBound( FS39_USE_E34 ) and FS39_USE_E34 = true then
        return 2;
    fi;
    return 0;
end;
# the tests for |N_S(E) : E| = 9 (Phi = FrattiniSubgroup( E ), type = "C9" or "3^2" from pass 1, and from 9 December
# 2026 the optional argument N = N_S(E) from pass 1, passed on with Phi to FS39_Pattern32Candidates when it takes them,
# scripts/pattern32.g); the tests work on new subgroup objects, so that no attribute is stored in the candidate when
# nothing is excluded
FS39_LZ_E34Excluded := function( S, E, idx, type, Phi, rest... )
    local lev, r, lv;
    if idx <> 9 or not IsBound( FS39_E34Test ) then return false; fi;
    lv := FS39_LZ_PreTests( S );
    if lv = 0 then return false; fi;
    if FS39_LZ_PATTERN32 and type = "3^2" and IsBound( FS39_Pattern32Candidates ) then
        # (its Info message at level 1 is not wanted for every class)
        lev := InfoLevel( InfoFusionSystems ); SetInfoLevel( InfoFusionSystems, 0 );
        if Length( rest ) >= 1 and NumberArgumentsFunction( FS39_Pattern32Candidates ) < 0 then
            r := FS39_Pattern32Candidates( S, SubgroupNC( S, GeneratorsOfGroup( E ) ), rest[1], Phi );
        else
            r := FS39_Pattern32Candidates( S, SubgroupNC( S, GeneratorsOfGroup( E ) ) );
        fi;
        SetInfoLevel( InfoFusionSystems, lev );
        if r = [] then
            FS39_LZ_Counts.p32 := FS39_LZ_Counts.p32 + 1;
            return true;
        fi;
    fi;
    if lv < 2 or Size( Phi ) <> 3 then return false; fi;
    if Size( E ) = 3^7 then
        return FS39_E34Test( S, E ).excluded;
    elif Size( E ) = 3^6 and FS39_USE_EAB and IsAbelian( E ) then
        return FS39_EabTest( S, E ).excluded;
    fi;
    return false;
end;
# the table test for an elementary abelian candidate kept by the GL tables of pass 1
FS39_LZ_TableExcluded := function( S, E )
    if not IsBound( FS39_TableTest ) or not FS39_USE_TABLEFILTER or FS39_LZ_PreTests( S ) < 2 then return false; fi;
    if FS39_TableTest( S, E ).excluded then
        FS39_LZ_Counts.tab := FS39_LZ_Counts.tab + 1;
        return true;
    fi;
    return false;
end;
FS39_LZ_E34Note := function( n )
    if n = 0 then return ""; fi;
    return Concatenation( " [pattern32.g/e34.g before the automorphism step: ", String( n ), " candidates excluded]" );
end;
FS39_LZ_Get := function( h, key )
    local e;
    if not IsBound( FS39_LZ_Store.( h ) ) then return fail; fi;
    for e in FS39_LZ_Store.( h ) do
        if e[1] = key then return e[2]; fi;
    od;
    return fail;
end;
FS39_LZ_Record := function( h, key, v )
    if FS39_LZ_N >= FS39_LZ_MAX then FS39_LZ_Store := rec(); FS39_LZ_N := 0; fi;
    if not IsBound( FS39_LZ_Store.( h ) ) then FS39_LZ_Store.( h ) := []; fi;
    Add( FS39_LZ_Store.( h ), [ key, v ] );
    FS39_LZ_N := FS39_LZ_N + 1;
end;
FS39_LZ_DGet := function( h, key )
    local e;
    if not IsBound( FS39_LZ_DStore.( h ) ) then return fail; fi;
    for e in FS39_LZ_DStore.( h ) do
        if e[1] = key then return e[2]; fi;
    od;
    return fail;
end;
FS39_LZ_DRecord := function( h, key, v )
    if FS39_LZ_DN >= FS39_LZ_DMAX then FS39_LZ_DStore := rec(); FS39_LZ_DN := 0; fi;
    if not IsBound( FS39_LZ_DStore.( h ) ) then FS39_LZ_DStore.( h ) := []; fi;
    Add( FS39_LZ_DStore.( h ), [ key, v ] );
    FS39_LZ_DN := FS39_LZ_DN + 1;
end;

# (transport, from 9 December 2026) Aut(E) carried over from an earlier candidate with the same presentation
# (validation/stage1a_cache/aut_transport_draft.g).  Two candidates E, E' with the same key (order and CodePcgs of the
# canonical pcgs c, c') have the same pc presentation, so c_i -> c'_i is an isomorphism phi: E -> E' and
# Aut(E') = phi^-1 Aut(E) phi.  The data of a record a = AutomorphismGroupPGroup( E ): |Aut(E)|, glOrder, agOrder and,
# for each generator alpha in glAutos and agAutos, the exponent vectors of alpha(c_i) with respect to c.
FS39_LZ_AutData := function( a, c )
    local ims;
    ims := alpha -> List( c, x -> ExponentsOfPcElement( c, ImagesRepresentative( alpha, x ) ) );
    return rec( size := a.size, glOrder := a.glOrder, agOrder := a.agOrder,
                gl := List( a.glAutos, ims ), ag := List( a.agAutos, ims ) );
end;
# the record for E' (canonical pcgs c') from the data: the automorphisms c'_i -> phi(alpha(c_i)), built as autpgrp
# builds its automorphisms (GroupHomomorphismByImagesNC on a pcgs, marked bijective); they generate Aut(E'), and the
# tests use only the generators glAutos, agAutos (radical test, (R3'), the prefilter of Stage 1b) and the order
FS39_LZ_AutRecord := function( E, c, d )
    local auto;
    auto := function( v )
        local f;
        f := GroupHomomorphismByImagesNC( E, E, AsList( c ), List( v, e -> PcElementByExponentsNC( c, e ) ) );
        SetIsBijective( f, true );
        return f;
    end;
    return rec( glAutos := List( d.gl, auto ), glOrder := d.glOrder, agAutos := List( d.ag, auto ), agOrder := d.agOrder,
                one := IdentityMapping( E ), group := E, size := d.size, transported := true );
end;
# (verification only) the image of the group generated by the automorphisms of a record in GL(E/Phi(E)), and whether
# c_i -> the elements with the exponent vectors v is an automorphism of E
FS39_LZ_AutMats := function( E, a )
    local pcgsQ, one;
    pcgsQ := ModuloPcgs( E, FrattiniSubgroup( E ) );
    one := IdentityMat( Length( pcgsQ ), GF( 3 ) );
    return Group( List( Concatenation( a.glAutos, a.agAutos ), aut -> FS38_FrattiniMatrix( pcgsQ, g -> ImagesRepresentative( aut, g ) ) ), one );
end;
FS39_LZ_IsAuto := function( E, c, v )
    local f;
    f := GroupHomomorphismByImages( E, E, AsList( c ), List( v, e -> PcElementByExponentsNC( c, e ) ) );
    return f <> fail and Size( Image( f ) ) = Size( E );
end;
# the function AutomorphismGroupPGroup when this file is read: if it is replaced later (e.g. by the deferring wrapper
# of scripts/cheap_defer.g), Aut(E) is not carried over, so that the outcome stays that of the replacement
FS39_LZ_AutFunc := AutomorphismGroupPGroup;
# Aut(E) of a candidate of order > 3^6 with canonical pcgs c, key key1 and hash h: carried over, or by autpgrp (and
# then its data stored)
FS39_LZ_Aut := function( E, c, key1, h )
    local d, a, b;
    if not FS39_LZ_TRANSPORT or h = fail or not IsIdenticalObj( AutomorphismGroupPGroup, FS39_LZ_AutFunc ) then
        FS39_LZ_Counts.auts := FS39_LZ_Counts.auts + 1;
        return AutomorphismGroupPGroup( E );
    fi;
    d := FS39_LZ_DGet( h, key1 );
    if d <> fail then
        a := FS39_LZ_AutRecord( E, c, d );
        FS39_LZ_Counts.transported := FS39_LZ_Counts.transported + 1;
        if FS39_LZ_TVERIFY then
            b := AutomorphismGroupPGroup( E );
            if b.size <> a.size or FS39_LZ_AutMats( E, a ) <> FS39_LZ_AutMats( E, b )
               or not ForAll( Concatenation( d.gl, d.ag ), v -> FS39_LZ_IsAuto( E, c, v ) ) then
                Error( "FS39_LZ_Aut: the automorphism group carried over differs" );
            fi;
            FS39_LZ_Counts.verified := FS39_LZ_Counts.verified + 1;
        fi;
        return a;
    fi;
    a := AutomorphismGroupPGroup( E );
    FS39_LZ_Counts.auts := FS39_LZ_Counts.auts + 1;
    # only a record of autpgrp is stored: scripts/extraspecial.g answers for 3^{1+6}_+ with its own record (no
    # glOrder, agOrder), which it builds as cheaply for every such candidate
    if not IsBound( a.deferred ) and IsBound( a.glOrder ) and IsBound( a.agOrder ) then
        FS39_LZ_DRecord( h, key1, FS39_LZ_AutData( a, c ) );
    fi;
    return a;
end;

# (point test) true if D = FS38_RequiredDivisor( type ) cannot divide |Aut(E)| by the partition of the points of
# E/Phi(E) by |Agemo_1| of their preimages (see the head of this file); false: no conclusion
FS39_LZ_PointTest := function( E, Phi, type )
    local D, mp, r, qs, q, m, ks, gens, f, v, x, sizes, nz, ok, k, t;
    D := FS38_RequiredDivisor( type );
    if D = 1 then return false; fi;
    t := Runtime();
    FS39_LZ_Counts.pointcalls := FS39_LZ_Counts.pointcalls + 1;
    mp := ModuloPcgs( E, Phi );
    r := Length( mp );
    qs := [];
    for q in Set( Factors( D ) ) do
        m := OrderMod( 3, q );
        if m > r then
            # GL(r, 3) has no element of order q
            FS39_LZ_Counts.pointms := FS39_LZ_Counts.pointms + Runtime() - t;
            return true;
        fi;
        ks := List( [ 1 .. QuoInt( r, m ) ], j -> r - j * m );
        if ForAll( ks, k -> k <= 1 ) then Add( qs, [ q, ks ] ); fi;
    od;
    if qs = [] or r > 5 then
        FS39_LZ_Counts.pointms := FS39_LZ_Counts.pointms + Runtime() - t;
        return false;
    fi;
    gens := List( [ 1 .. r ], i -> mp[i] );
    f := [];
    for v in NormedRowVectors( GF(3)^r ) do
        x := Product( [ 1 .. r ], i -> gens[i]^IntFFE( v[i] ) );
        Add( f, Size( Agemo( ClosureGroup( Phi, x ), 3 ) ) );
    od;
    sizes := List( Collected( f ), c -> c[2] );
    for q in qs do
        nz := Filtered( sizes, s -> s mod q[1] <> 0 );
        ok := false;
        for k in q[2] do
            if k = 0 and nz = [] then ok := true; fi;
            if k = 1 and Length( nz ) = 1 and nz[1] mod q[1] = 1 then ok := true; fi;
        od;
        if not ok then
            # no element of order q[1] stabilises the partition
            FS39_LZ_Counts.pointms := FS39_LZ_Counts.pointms + Runtime() - t;
            return true;
        fi;
    od;
    FS39_LZ_Counts.pointms := FS39_LZ_Counts.pointms + Runtime() - t;
    return false;
end;

# (FS39_LZ_KEYS, from 9 December 2026) stores for three tests, by the presentation of E and of the action of N_S(E)
# on it (see the head of this file)
if not IsBound( FS39_LZ_KEYS ) then FS39_LZ_KEYS := true; fi;
FS39_LZK_MAX := 20000;
FS39_LZK_Store := rec(); FS39_LZK_N := 0;
FS39_LZK_Counts := rec( early := 0, earlyhits := 0, extra := 0, extrahits := 0, rad := 0, radhits := 0, verified := 0 );
FS39_LZK_Memo1 := fail; FS39_LZK_Memo2 := fail;
# the functions when this file is read: the stores are used only while the tests are these functions
FS39_LZK_EarlyFunc := FS38_ExtraEarlyOrderTest;
FS39_LZK_ExtraFunc := FS38_ExtraRadicalTest;
FS39_LZK_RadFunc := FS38_RadicalTestGL;
FS39_LZK_Hash := function( L )
    local h, x;
    h := 0;
    for x in Flat( L ) do
        if IsInt( x ) then h := ( 3 * h + x ) mod FS39_LZ_PRIME; fi;
    od;
    return h;
end;
FS39_LZK_Get := function( h, key )
    local e;
    if not IsBound( FS39_LZK_Store.( h ) ) then return fail; fi;
    for e in FS39_LZK_Store.( h ) do
        if e[1] = key then return e[2]; fi;
    od;
    return fail;
end;
FS39_LZK_Record := function( h, key, v )
    if FS39_LZK_N >= FS39_LZK_MAX then FS39_LZK_Store := rec(); FS39_LZK_N := 0; fi;
    if not IsBound( FS39_LZK_Store.( h ) ) then FS39_LZK_Store.( h ) := []; fi;
    Add( FS39_LZK_Store.( h ), [ key, v ] );
    FS39_LZK_N := FS39_LZK_N + 1;
end;
# key1 = [ |E|, CodePcgs( c ) ], c the canonical pcgs of E relative to the family pcgs (one-place memory: the object E)
FS39_LZK_Key1 := function( E )
    local c;
    if FS39_LZK_Memo1 = fail or not IsIdenticalObj( FS39_LZK_Memo1[1], E ) then
        c := CanonicalPcgs( InducedPcgsWrtFamilyPcgs( E ) );
        FS39_LZK_Memo1 := [ E, c, [ Size( E ), CodePcgs( c ) ] ];
    fi;
    return FS39_LZK_Memo1[3];
end;
# key2 = [ key1, the exponent vectors of c_i^(n_j) relative to c ], n_j the elements of the canonical pcgs of N outside
# E (one-place memory: the objects N, E)
FS39_LZK_Key2 := function( N, E )
    local key1, c, ns;
    if FS39_LZK_Memo2 = fail or not IsIdenticalObj( FS39_LZK_Memo2[1], E ) or not IsIdenticalObj( FS39_LZK_Memo2[2], N ) then
        key1 := FS39_LZK_Key1( E ); c := FS39_LZK_Memo1[2];
        ns := Filtered( CanonicalPcgs( InducedPcgsWrtFamilyPcgs( N ) ), n -> not n in E );
        FS39_LZK_Memo2 := [ E, N, [ key1, List( ns, n -> List( c, x -> ExponentsOfPcElement( c, x^n ) ) ) ] ];
    fi;
    return FS39_LZK_Memo2[3];
end;
# the answer of f( args ) for the store key key (prefix pre of the record name): stored, or computed and stored
FS39_LZK_Answer := function( pre, key, f, args, cname )
    local h, v, r;
    h := Concatenation( pre, String( FS39_LZK_Hash( key ) ) );
    v := FS39_LZK_Get( h, key );
    FS39_LZK_Counts.( cname ) := FS39_LZK_Counts.( cname ) + 1;
    if v <> fail then
        FS39_LZK_Counts.( Concatenation( cname, "hits" ) ) := FS39_LZK_Counts.( Concatenation( cname, "hits" ) ) + 1;
        if FS39_LZ_KEYS = true then return v; fi;
        r := CallFuncList( f, args );
        if r <> v then Error( "FS39_LZK_Answer: the stored answer differs (", pre, ")" ); fi;
        FS39_LZK_Counts.verified := FS39_LZK_Counts.verified + 1;
        return r;
    fi;
    r := CallFuncList( f, args );
    FS39_LZK_Record( h, key, r );
    return r;
end;
# (a) FS38_ExtraEarlyOrderTest( E, type ), stored under [ m, key1 ]
FS39_LZK_Early := function( E, type )
    # (13 December 2026, from a remark of helpers A and C) with the chain cache of scripts/stage1a_cache.g on
    # (FS39_CHAIN_CACHE = true), FS38_ExtraEarlyOrderTest is its wrapper, whose answer depends on Aut_N(E) as well
    # (part (b) there), not only on E and the type; the store (a) is then not used.  The runners that read this
    # file (validation/c3gen/stage9b.g, validation/r4c3_425/unit425b.g) set FS39_CHAIN_CACHE := false, so their
    # lines are unchanged.
    if FS39_LZ_KEYS = false or not IsIdenticalObj( FS38_ExtraEarlyOrderTest, FS39_LZK_EarlyFunc )
       or ( IsBound( FS39_CHAIN_CACHE ) and FS39_CHAIN_CACHE <> false ) then
        return FS38_ExtraEarlyOrderTest( E, type );
    fi;
    return FS39_LZK_Answer( "e", [ FS38_RequiredDivisor( type ), FS39_LZK_Key1( E ) ], FS38_ExtraEarlyOrderTest, [ E, type ], "early" );
end;
# (b) FS38_ExtraRadicalTest( N, E, charsE ), stored under key2 where it acts (|E| > 3^6, |N : E| = 3)
FS39_LZK_ExtraRadical := function( N, E, charsE )
    if FS39_LZ_KEYS = false or Size( E ) <= 729 or Index( N, E ) <> 3
       or not IsIdenticalObj( FS38_ExtraRadicalTest, FS39_LZK_ExtraFunc )
       or ( IsBound( FS39_USE_RADICAL_CHAINS ) and FS39_USE_RADICAL_CHAINS <> true ) then
        return FS38_ExtraRadicalTest( N, E, charsE );
    fi;
    return FS39_LZK_Answer( "x", FS39_LZK_Key2( N, E ), FS38_ExtraRadicalTest, [ N, E, charsE ], "extra" );
end;

# the automorphism step of FS38_Cheap for a waiting candidate p (a record of pass 1); sets p.dec (true: kept, with
# the record p.kept as FS38_Cheap makes it) and returns it
FS39_LZ_Decide := function( p, fp )
    local E, a, asize, c, key1, h, rt, t, pv, kr, kh, kv, ok;
    if p.dec <> fail then return p.dec; fi;
    pv := false;
    t := Runtime();
    E := p.E; a := fail; asize := p.asize; h := fail; key1 := fail; c := fail;
    if Size( E ) > 729 and ( FS39_LZ_SIZES or FS39_LZ_TRANSPORT ) then
        c := CanonicalPcgs( InducedPcgs( fp, E ) );
        key1 := [ Size( E ), CodePcgs( c ) ];
        h := Concatenation( "a", String( Size( E ) ), "_", String( key1[2] mod FS39_LZ_PRIME ) );
    fi;
    if asize = fail then
        if h <> fail and FS39_LZ_SIZES then
            asize := FS39_LZ_Get( h, key1 );
            if asize <> fail then FS39_LZ_Counts.sizehits := FS39_LZ_Counts.sizehits + 1; fi;
        fi;
        if asize = fail then
            # (point test) a rejection by the order test below, without autpgrp
            if FS39_LZ_POINTS <> false and Size( E ) > 729 and FS39_LZ_PointTest( E, p.Phi, p.type ) then
                FS39_LZ_Counts.points := FS39_LZ_Counts.points + 1;
                if FS39_LZ_POINTS = true then
                    FS38_Timers.aut := FS38_Timers.aut + Runtime() - t;
                    p.dec := false; return false;
                fi;
                pv := true;
            fi;
            if Size( E ) > 729 then
                a := FS39_LZ_Aut( E, c, key1, h );
            else
                a := AutomorphismGroupPGroup( E );
                FS39_LZ_Counts.auts := FS39_LZ_Counts.auts + 1;
            fi;
            asize := a.size;
            if Size( E ) <= 729 then
                FS38_AutSizeCache.( p.idkey ) := asize;
            elif h <> fail and FS39_LZ_SIZES and not IsBound( a.deferred ) then
                FS39_LZ_Record( h, key1, asize );
            fi;
        fi;
    fi;
    FS38_Timers.aut := FS38_Timers.aut + Runtime() - t; t := Runtime();
    if asize = 3^LogInt( asize, 3 ) or asize mod FS38_RequiredDivisor( p.type ) <> 0 then
        # Aut(E) is a 3-group, or the order test rejects E
        if pv then FS39_LZ_Counts.pointsverified := FS39_LZ_Counts.pointsverified + 1; fi;
        p.dec := false; return false;
    fi;
    if pv then Error( "FS39_LZ_Decide: the point test rejects a candidate that the order test keeps" ); fi;
    FS38_Counts.aut := FS38_Counts.aut + 1;
    # (c) (FS39_LZ_KEYS) the outcome of the radical test below, stored under [ type, key2 ]; a stored rejection needs
    # no Aut(E)
    kr := fail; kv := fail;
    if FS39_LZ_KEYS <> false and IsIdenticalObj( FS38_RadicalTestGL, FS39_LZK_RadFunc )
       and IsIdenticalObj( AutomorphismGroupPGroup, FS39_LZ_AutFunc ) then
        kr := [ p.type, FS39_LZK_Key2( p.N, E ) ];
        kh := Concatenation( "r", p.type, "_", String( FS39_LZK_Hash( kr ) ) );
        kv := FS39_LZK_Get( kh, kr );
        FS39_LZK_Counts.rad := FS39_LZK_Counts.rad + 1;
        if kv <> fail then FS39_LZK_Counts.radhits := FS39_LZK_Counts.radhits + 1; fi;
        FS38_Timers.radical := FS38_Timers.radical + Runtime() - t; t := Runtime();
        if kv = false and FS39_LZ_KEYS = true then p.dec := false; return false; fi;
    fi;
    if a = fail then
        if Size( E ) > 729 then
            a := FS39_LZ_Aut( E, c, key1, h );
        else
            a := AutomorphismGroupPGroup( E );
            FS39_LZ_Counts.auts := FS39_LZ_Counts.auts + 1;
        fi;
        if a.size <> asize then Error( "FS39_LZ_Decide: |Aut(E)| differs from the stored order" ); fi;
        FS38_Timers.aut := FS38_Timers.aut + Runtime() - t; t := Runtime();
    fi;
    if kv = true and FS39_LZ_KEYS = true then
        ok := true;
    else
        rt := FS38_RadicalTestGL( E, p.N, p.Phi, a );
        ok := rt[1] and not ( p.type <> "C3" and p.type[1] <> 'C' and IsSolvableGroup( rt[2] ) );
        if kr <> fail and not IsBound( a.deferred ) then
            if kv = fail then
                FS39_LZK_Record( kh, kr, ok );
            elif kv <> ok then
                Error( "FS39_LZ_Decide: the stored outcome of the radical test differs" );
            else
                FS39_LZK_Counts.verified := FS39_LZK_Counts.verified + 1;
            fi;
        fi;
    fi;
    FS38_Timers.radical := FS38_Timers.radical + Runtime() - t;
    if not ok then p.dec := false; return false; fi;
    FS38_Counts.kept := FS38_Counts.kept + 1;
    p.kept := rec( E := E, order := Size( E ), index := p.idx, type := p.type, autorder := asize,
                   elab := false, abelian := IsAbelian( E ), rank := RankPGroup( E ), chars := p.chars, aut := a );
    p.dec := true;
    return true;
end;

FS39_CheapLazy := function( S )
    local Z, cands, seen, seenkeys, pcgsS, g, E, N, q, Q, type, Phi, pairs, C, res, charsE,
          charS, W, result, pre, a, t, elab, n, T, idx, t1, ok, asize, idE, key, rt,
          pend, fp, idkey, p, bl, good, ndec, ne34;
    Z := Center( S );
    if Index( S, Z ) <= 9 then return rec( status := "reject", reason := "|S:Z(S)| <= 9" ); fi;
    t := Runtime();
    cands := FS38_Candidates( S );
    FS38_Timers.cands := FS38_Timers.cands + Runtime() - t;
    FS38_Counts.cands := FS38_Counts.cands + Length( cands );
    seen := []; seenkeys := []; res := []; pcgsS := Pcgs( S );
    # (lazy) the candidates in their order: decided ones (dec = true with the record kept) and those still waiting
    # for the automorphism step (dec = fail)
    pend := []; fp := FamilyPcgs( S ); ne34 := 0;
    for E in cands do
        t := Runtime();
        if Size( E ) <= 3 or IsCyclic( E ) then continue; fi;
        elab := IsElementaryAbelian( E );
        FS38_Timers.pre := FS38_Timers.pre + Runtime() - t; t := Runtime();
        FS38_Counts.pre := FS38_Counts.pre + 1;
        N := Normalizer( S, E );
        if N = E then FS38_Timers.type := FS38_Timers.type + Runtime() - t; continue; fi;
        idx := Index( N, E );
        # (order 3^9, from 24 November 2026, with FS38_TYPE_LATE: as |E : Phi(E)| <= |E|, the
        # Frattini index test below cannot pass when |E| < idx^2, which for |S| = 3^9 excludes every
        # idx >= 81 and leaves only |E| = 729 for idx = 27; such candidates are rejected here,
        # before the quotient N/E is formed.  For idx = 9 the type is read off the generators of N.
        # All these tests only reject, so the outcome is the same with fewer quotients N/E.  (From
        # 09:45 UTC; between 06:45 and 09:45 UTC the full Frattini index test was made here for
        # every idx > 3, which also costs Phi(E) for candidates the type test rejects.)
        if FS38_TYPE_LATE and idx > 3 and Size( E ) < idx^2 then
            FS38_Timers.type := FS38_Timers.type + Runtime() - t; continue;
        fi;
        # the Sylow type of N/E: for |N:E| <= 9 every type is admissible
        # (C3, C9, 3^2), so the quotient is only formed for larger index
        if idx = 3 then
            type := "C3"; Q := fail;
        elif FS38_TYPE_LATE and idx = 9 then
            # N/E has order 9, so it is abelian, and cyclic iff the cube of some generator of N
            # lies outside E
            Q := fail;
            if ForAny( GeneratorsOfGroup( N ), g -> not g^3 in E ) then type := "C9"; else type := "3^2"; fi;
        else
            q := NaturalHomomorphismByNormalSubgroup( N, E );
            Q := Image( q );
            type := FS38_SylowType( Q );
        fi;
        FS38_Timers.type := FS38_Timers.type + Runtime() - t; t := Runtime();
        if type = fail then continue; fi;
        FS38_Counts.type := FS38_Counts.type + 1;
        Phi := FrattiniSubgroup( E );
        if Index( E, Phi ) < idx^2 then FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue; fi;
        # E must be S-centric.  If E is not elementary abelian, this follows from the faithful test
        # below: C_S(E) lies in N, and an element of C_S(E) outside E would act trivially on
        # E/Phi(E).  So with FS38_CENTRIC_BY_FAITHFUL (order 3^9, from 24 November 2026) the
        # centralizer is only computed for elementary abelian E; the outcome is the same.
        if ( elab or not FS38_CENTRIC_BY_FAITHFUL ) and not IsSubset( E, Centralizer( S, E ) ) then FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue; fi;
        if not elab then
            # the Frattini quotient test before the class test (cheap, selective)
            if not FS38_FaithfulOnFrattiniQuotient( N, E, Phi ) then FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue; fi;
        fi;
        FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; t := Runtime();
        # one representative per S-class from here on
        # S-conjugacy through canonical keys: every class representative
        # contributes the keys of all its S-conjugates (|S:N_S(E)| of them),
        # so the test is a set membership instead of a conjugacy test
        key := FS38_SubgroupKey( pcgsS, E );
        if key in seenkeys then FS38_Timers.classes := FS38_Timers.classes + Runtime() - t; continue; fi;
        for g in RightTransversal( S, N ) do AddSet( seenkeys, FS38_SubgroupKey( pcgsS, ConjugateSubgroup( E, g ) ) ); od;
        Add( seen, E );
        FS38_Timers.classes := FS38_Timers.classes + Runtime() - t; t := Runtime();
        FS38_Counts.classes := FS38_Counts.classes + 1;
        if FS39_LZ_E34 and FS39_LZ_E34Excluded( S, E, idx, type, Phi, N ) then
            ne34 := ne34 + 1; FS39_LZ_Counts.e34 := FS39_LZ_Counts.e34 + 1;
            FS38_Timers.e34 := FS38_Timers.e34 + Runtime() - t; continue;
        fi;
        FS38_Timers.e34 := FS38_Timers.e34 + Runtime() - t; t := Runtime();
        if elab then
            # Aut(E) = GL_n(3) is known; the table test for n <= 4
            FS38_Counts.elab := FS38_Counts.elab + 1;
            n := RankPGroup( E );
            if IsBound( FS38_GLAdmissible[n] ) and ( FS38_GLTableTypes[n] = fail or type in FS38_GLTableTypes[n] ) then
                # Aut_S(E) <= GL_n(3) must be conjugate to an admissible T of the
                # table: for cyclic T (types C3, C9) by the Jordan signature of
                # a generator, for T = 3^2 by the module method
                T := GeneratorsOfGroup( FS38_AutSMatrices( S, E, N ) );
                if type = "C3" or type = "C9" then
                    t1 := First( T, x -> Order( x ) = Int( type{[ 2 .. Length( type ) ]} ) );
                    if t1 = fail then Error( "FS38_Cheap: no generator of Aut_S(E) of the order of the cyclic type" ); fi;
                    ok := FS38_JordanSig( t1 ) in FS38_GLJordan[n].( type );
                elif type = "3^2" then
                    ok := ForAny( FS38_GLAdmissibleMats[n], T0 -> Length( T0 ) >= 2 and FS38_ModuleConjugator( T0, T ) <> fail );
                else
                    # other types (none for n <= 4; not tabulated for n >= 5)
                    T := Image( FS38_GLIso[n], Group( T ) );
                    ok := ForAny( FS38_GLAdmissible[n], T0 -> Size( T0 ) = Size( T ) and IsConjugate( FS38_GLGroups[n], T0, T ) );
                fi;
                if not ok then
                    FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue;
                fi;
            elif n = 6 and type = "C9" and FS38_JordanSig( First( GeneratorsOfGroup( FS38_AutSMatrices( S, E, N ) ), x -> Order( x ) = 9 ) ) <> [ 5, 4, 3, 2, 1, 0 ] then
                # no subgroup of GL_6(3) with cyclic Sylow 3-subgroup <t> of
                # order 9 and O_3 = 1 unless t is a single Jordan block J_6
                # (Hall-Higman B in the 3-soluble case; otherwise the group
                # involves L_2(8) or L_2(64), excluded by an element of order 7
                # acting irreducibly; see report.tex, the paragraph on C_9 in
                # GL_6(3))
                FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue;
            elif n = 5 and type = "C9" then
                # no subgroup of GL_5(3) has a cyclic Sylow 3-subgroup of
                # order 9 and a strongly 3-embedded subgroup: a 3-soluble one
                # would need a faithful action of C9 on a {2,5,11,13}-group
                # inside GL_5(3), and the only simple group with cyclic Sylow
                # 3-subgroup of order 9 whose order divides |GL_5(3)| is
                # L2(8), whose smallest faithful module over GF(3) has
                # dimension 7 (see report.tex, Section on look-up tables)
                FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue;
            elif Size( GL( n, 3 ) ) mod FS38_RequiredDivisor( type ) <> 0 then
                FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; continue;
            fi;
            FS38_Timers.frattini := FS38_Timers.frattini + Runtime() - t; t := Runtime();
            if FS39_LZ_E34 and FS39_LZ_TableExcluded( S, E ) then
                ne34 := ne34 + 1; FS39_LZ_Counts.e34 := FS39_LZ_Counts.e34 + 1;
                FS38_Timers.e34 := FS38_Timers.e34 + Runtime() - t; continue;
            fi;
            FS38_Timers.e34 := FS38_Timers.e34 + Runtime() - t;
            FS38_Counts.kept := FS38_Counts.kept + 1;
            Add( pend, rec( E := E, dec := true, chars := [ E ], kept := rec( E := E, order := Size( E ), index := idx, type := type, autorder := Size( GL( n, 3 ) ),
                           elab := true, abelian := true, rank := n, chars := [ E ] ) ) );
            continue;
        fi;
        FS38_Counts.frattini := FS38_Counts.frattini + 1;
        # (R2e) first when |Aut(E)| is already cached (|E| <= 3^6): the size
        # tests are then cheaper than the chain test below and reject most
        # candidates; the tests are repeated after the chain test otherwise
        a := fail; asize := fail; idkey := fail;
        if Size( E ) <= 729 then
            idE := IdGroup( E );
            key := Concatenation( "g", String( idE[1] ), "_", String( idE[2] ) ); idkey := key;
            if IsBound( FS38_AutSizeCache.( key ) ) then
                asize := FS38_AutSizeCache.( key );
                if asize = 3^LogInt( asize, 3 ) then FS38_Timers.aut := FS38_Timers.aut + Runtime() - t; continue; fi;
                if asize mod FS38_RequiredDivisor( type ) <> 0 then FS38_Timers.aut := FS38_Timers.aut + Runtime() - t; continue; fi;
            fi;
        fi;
        # an optional test of the order of Aut(E) through a few cheap characteristic subgroups, before
        # FS38_CharList (order 3^9, from 24 November 2026: FS38_ExtraEarlyOrderTest of ../order39/scripts/
        # stage1a_shortcuts.g).  It only rejects candidates for which |Aut(E)| is not divisible by
        # FS38_RequiredDivisor( type ), which the order test below rejects as well, so the outcome is
        # the same.  Unbound here: no change.
        if FS38_ExtraEarlyOrderTest <> false and FS39_LZK_Early( E, type ) then
            FS38_Timers.chain := FS38_Timers.chain + Runtime() - t; continue;
        fi;
        # the finer chain of characteristic subgroups
        charsE := FS38_CharList( E );
        pairs := FS38_CoveringPairs( E, charsE );
        # an optional test of the order of Aut(E) through the factors of characteristic series, before
        # the stability kernel (order 3^9, from 24 November 2026: FS38_ExtraOrderTest of ../order39/
        # scripts/stage1a_shortcuts.g).  It only rejects candidates for which |Aut(E)| is not divisible
        # by FS38_RequiredDivisor( type ), which the order test below rejects as well, so the outcome is
        # the same.  Unbound here: no change.
        if FS38_ExtraOrderTest <> false and FS38_ExtraOrderTest( E, pairs, type ) then
            FS38_Timers.chain := FS38_Timers.chain + Runtime() - t; continue;
        fi;
        C := FS38_StabilityKernel( N, pairs, E );
        FS38_Timers.chain := FS38_Timers.chain + Runtime() - t; t := Runtime();
        if not IsSubset( E, C ) then continue; fi;
        # an optional further test of the same kind before the automorphism group is computed
        # (order 3^9, from 23 November 2026: FS38_ExtraRadicalTest of ../order39/scripts/
        # radical_chains.g, the stability groups of more characteristic series of E).  It only
        # rejects candidates which the radical test below rejects as well, so the outcome is the
        # same; it saves the automorphism group of most of them.  Unbound here: no change.
        if FS38_ExtraRadicalTest <> false then
            if FS39_LZK_ExtraRadical( N, E, charsE ) then FS38_Timers.chain := FS38_Timers.chain + Runtime() - t; continue; fi;
            FS38_Timers.chain := FS38_Timers.chain + Runtime() - t; t := Runtime();
        fi;
        FS38_Counts.chain := FS38_Counts.chain + 1;
        # (lazy) the automorphism step (R2e) and the radical test are made later, by FS39_LZ_Decide, only for the
        # candidates that need them
        Add( pend, rec( E := E, N := N, idx := idx, type := type, Phi := Phi, chars := charsE, asize := asize, idkey := idkey, dec := fail ) );
    od;
    # (lazy) rule (R3) before the automorphism step.  For W in FS38_CharList( S ), in order, the candidates that do
    # not contain W as a member of their list of characteristic subgroups are decided (Aut(E), the radical test);
    # if none of them is kept, every candidate kept in the end contains W as a characteristic subgroup, so (R3)
    # holds for the final list, or the list is empty: the group is rejected either way (see the head of this file).
    t := Runtime();
    charS := FS38_CharList( S );
    FS39_LZ_Counts.groups := FS39_LZ_Counts.groups + 1;
    if Length( pend ) > 0 then
        for W in charS do
            bl := Filtered( pend, p -> not ( IsSubset( p.E, W ) and W in p.chars ) );
            good := true;
            for p in bl do
                if FS39_LZ_Decide( p, fp ) then good := false; break; fi;
            od;
            if good then
                ndec := Number( pend, p -> p.dec <> fail );
                FS39_LZ_Counts.lazy := FS39_LZ_Counts.lazy + 1;
                FS39_LZ_Counts.skipped := FS39_LZ_Counts.skipped + Length( pend ) - ndec;
                FS38_Timers.charS := FS38_Timers.charS + Runtime() - t;
                return rec( status := "reject", reason := Concatenation( "characteristic subgroup of order ", String( Size( W ) ),
                            " in all candidates [(R3) before the automorphism step; ", String( ndec ), " of ", String( Length( pend ) ),
                            " candidates decided]", FS39_LZ_E34Note( ne34 ) ) );
            fi;
        od;
    fi;
    # the remaining candidates, in their order: then as in FS38_Cheap
    for p in pend do
        if FS39_LZ_Decide( p, fp ) then Add( res, p.kept ); fi;
    od;
    if Length( res ) = 0 then return rec( status := "reject", reason := Concatenation( "no candidate essential subgroup", FS39_LZ_E34Note( ne34 ) ) ); fi;
    # (R3) visibly characteristic subgroups
    t := Runtime();
    for W in charS do
        if ForAll( res, r -> IsSubset( r.E, W ) and W in r.chars ) then
            FS38_Timers.charS := FS38_Timers.charS + Runtime() - t;
            return rec( status := "reject", reason := Concatenation( "characteristic subgroup of order ", String( Size( W ) ), " in all candidates", FS39_LZ_E34Note( ne34 ) ),
                        cands := res );
        fi;
    od;
    # (R3') the same with the automorphism groups of the candidates, which
    # are computed above for every non-elementary-abelian candidate: a
    # visibly characteristic subgroup W of S, contained in every candidate
    # and invariant under the generators of Aut(E) for every candidate E,
    # is normal in every saturated fusion system on S (Alperin), against
    # O_3(F) = 1.  (A proper non-trivial subgroup of an elementary abelian
    # E is never characteristic, so W = E is needed there.)  The subgroups
    # W run through the enlarged list FS38_CharListPlus.
    for W in FS38_CharListPlus( S, charS ) do
        if ForAll( res, r -> IsSubset( r.E, W ) and ( W in r.chars or ( not r.elab and FS38_IsCharUnderAut( r.aut, W ) ) ) ) then
            FS38_Timers.charS := FS38_Timers.charS + Runtime() - t;
            return rec( status := "reject", reason := Concatenation( "characteristic subgroup of order ", String( Size( W ) ), " in all candidates (automorphisms)", FS39_LZ_E34Note( ne34 ) ),
                        cands := res );
        fi;
    od;
    FS38_Timers.charS := FS38_Timers.charS + Runtime() - t;
    # (R3a) a single candidate E, normal in S.  Every essential subgroup of
    # a saturated fusion system F on S with O_3(F) = 1 is F-conjugate to a
    # candidate [Gautam, Thm 3.6], and S-conjugate to one since the closure
    # of the candidates is the candidate list (closure_check.g: the closure
    # of {E} is {E} for all 1747 groups rejected here), hence equal to E;
    # Aut_F(S) permutes the essential
    # subgroups, so E is invariant under Aut_F(S) and under Aut_F(E), and
    # E <= O_3(F) by Alperin's theorem (with no essential subgroup at all,
    # S <= O_3(F)).  Checked after (R3), (R3') so that their reasons are kept.
    if Length( res ) = 1 and IsNormal( S, res[1].E ) then
        return rec( status := "reject", reason := "a single candidate essential subgroup, normal in S", cands := res );
    fi;
    result := rec( status := "survive", cands := res,
                   inv := [ Size( Z ), NilpotencyClassOfGroup( S ), RankPGroup( S ), Exponent( S ),
                            Size( DerivedSubgroup( S ) ), Size( FrattiniSubgroup( S ) ) ] );
    return result;
end;

# install (the guard keeps the function of reduce.g when this file is read twice)
if not IsBound( FS39_CheapLazyOrig ) then
    if IsBound( FS39_CheapPlain ) then FS39_CheapLazyOrig := FS39_CheapPlain; else FS39_CheapLazyOrig := FS38_Cheap; fi;
fi;
if IsBound( FS39_CheapPlain ) then
    FS39_CheapPlain := FS39_CheapLazy;
else
    FS38_Cheap := FS39_CheapLazy;
fi;

# Faster FS38_CharList (FS39_LZ_CHARLIST; header above)
if not IsBound( FS39_LZ_CHARLIST ) then FS39_LZ_CHARLIST := true; fi;
FS39_FC_Counts := rec( calls := 0, hits := 0, verified := 0 );
FS39_FC_Store := rec(); FS39_FC_N := 0; FS39_FC_MAX := 20000;
FS39_FC_CharList := function( X )
    local base, lcs, c, Z, F, D, A, cubes, hom, W, d, i, j, add;
    Z := Center( X );
    F := FrattiniSubgroup( X );
    D := DerivedSubgroup( X );
    lcs := LowerCentralSeriesOfGroup( X );
    c := Length( lcs ) - 1;
    if c <= 2 then
        cubes := Filtered( List( Pcgs( X ), x -> x^3 ), x -> not IsOne( x ) );
        if cubes = [] then A := TrivialSubgroup( X ); else A := NormalClosure( X, SubgroupNC( X, cubes ) ); fi;
    else
        A := Agemo( X, 3 );
    fi;
    base := [ Z, F, D, A ];
    if c >= 2 then Add( base, lcs[3] ); fi;
    if c = 2 then
        Add( base, Z );
    elif c = 3 then
        hom := NaturalHomomorphismByNormalSubgroupNC( X, Z );
        Add( base, PreImages( hom, Centre( Image( hom ) ) ) );
    elif c >= 4 then
        Add( base, UpperCentralSeriesOfGroup( X )[2] );
    fi;
    Add( base, Omega( Z, 3 ) );
    Add( base, Center( F ) );
    if c <= 2 then
        Add( base, X );
    else
        W := X;
        for d in MinimalGeneratingSet( D ) do W := Intersection( W, Centralizer( X, d ) ); od;
        Add( base, W );
    fi;
    base := DuplicateFreeList( Filtered( base, U -> Size( U ) > 1 and Size( U ) < Size( X ) ) );
    add := function( U ) if Size( U ) > 1 and Size( U ) < Size( X ) and not U in base then Add( base, U ); fi; end;
    for i in [ 1 .. Length( base ) ] do
        for j in [ i + 1 .. Length( base ) ] do
            add( Intersection( base[i], base[j] ) );
            add( ClosureGroup( base[i], base[j] ) );
        od;
    od;
    return base;
end;
FS39_FC_Cached := function( X )
    local c, key, h, x, e, L;
    if not IsPcGroup( X ) or Size( X ) = 1 or PrimePGroup( X ) <> 3 then return FS39_FC_Orig( X ); fi;
    FS39_FC_Counts.calls := FS39_FC_Counts.calls + 1;
    c := CanonicalPcgs( InducedPcgsWrtFamilyPcgs( X ) );
    key := [ Size( X ), CodePcgs( c ) ];
    h := 0;
    for x in Flat( key ) do h := ( 3 * h + x ) mod 1152921504606846883; od;
    if IsBound( FS39_FC_Store.( h ) ) then
        e := First( FS39_FC_Store.( h ), p -> p[1] = key );
        if e <> fail then
            FS39_FC_Counts.hits := FS39_FC_Counts.hits + 1;
            return List( e[2], gl -> SubgroupNC( X, List( gl, v -> PcElementByExponentsNC( c, v ) ) ) );
        fi;
    fi;
    L := FS39_FC_CharList( X );
    if FS39_FC_N >= FS39_FC_MAX then FS39_FC_Store := rec(); FS39_FC_N := 0; fi;
    if not IsBound( FS39_FC_Store.( h ) ) then FS39_FC_Store.( h ) := []; fi;
    Add( FS39_FC_Store.( h ), [ key, List( L, U -> List( GeneratorsOfGroup( U ), u -> ExponentsOfPcElement( c, u ) ) ) ] );
    FS39_FC_N := FS39_FC_N + 1;
    return L;
end;
FS39_FC_Verify := function( X )
    local a, b;
    a := FS39_FC_Orig( X );
    b := FS39_FC_Cached( X );
    if Length( a ) <> Length( b ) or ForAny( [ 1 .. Length( a ) ], i -> a[i] <> b[i] ) then
        Error( "FS39_FC_Verify: the lists of FS38_CharList differ" );
    fi;
    FS39_FC_Counts.verified := FS39_FC_Counts.verified + 1;
    return a;
end;
# install (the guards keep the function of reduce.g when this file is read twice)
if IsBound( FS39_EC_CharListOrig ) then
    if not IsBound( FS39_FC_Orig ) then FS39_FC_Orig := FS39_EC_CharListOrig; fi;
    if FS39_LZ_CHARLIST = true then FS39_EC_CharListOrig := FS39_FC_Cached;
    elif FS39_LZ_CHARLIST = "verify" then FS39_EC_CharListOrig := FS39_FC_Verify;
    else FS39_EC_CharListOrig := FS39_FC_Orig; fi;
else
    if not IsBound( FS39_FC_Orig ) then FS39_FC_Orig := FS38_CharList; fi;
    if FS39_LZ_CHARLIST = true then FS38_CharList := FS39_FC_Cached;
    elif FS39_LZ_CHARLIST = "verify" then FS38_CharList := FS39_FC_Verify;
    else FS38_CharList := FS39_FC_Orig; fi;
fi;

##  The last term of FS38_Candidates from the classes of S/ser[n-1] (FS39_LZ_CANDLIFT, from 9 December 2026).
##  FS38_Candidates (scripts/stage1a_cache.g) ends with the distinct centralizers C_S(y), y of order 3, C_S(y) <> S, for
##  the class representatives y of ConjugacyClasses( S ) in their order, and keeps those not yet in the list; on the
##  q425 sample the classes of S took 7.5 of the 12.3 s of FS38_Candidates.  Let ser[n-1] = <z> (order 3, central) and
##  q: S -> Q = S/<z>.  For x in S whose image xb in Q has order 3, let D be the preimage of C_Q(xb).  Then d -> [x, d]
##  is a homomorphism from D to <z> with kernel C_S(x), and C_S(x z^i) = C_S(x).  So C_S(x) = D if x commutes with the
##  lifts of the generators of C_Q(xb); then D = S, or D is one of the candidates of the step before (the preimages of
##  the C_Q(xb) <> Q for the class representatives xb of Q).  Otherwise C_S(x) is the kernel, of index 3 in D: if
##  d_1, ..., d_m is an induced pcgs of D, a_i the exponent of [x, d_i] in z, and j the last index with a_j <> 0, then
##  the elements d_i d_j^(-a_i/a_j) (i <> j) have the depths of the d_i (i <> j) and lie in the kernel, so they
##  generate it.  An element y of order 3 with image 1 lies in <z> (centralizer S).  Otherwise its image is conjugate
##  to a class representative xb of Q, so y = (x^g) z^i for the chosen lift x of xb, C_S(y) = C_S(x)^g, and
##  y^3 = (x^3)^g, so x has order 3 too.  Hence the new list meets the same S-classes of subgroups as the old one.
##  (The old list, too, depends on the class representatives that GAP chooses; Stage 1a treats the candidates up to
##  conjugacy in S, and skips a candidate that is S-conjugate to an earlier one.)  FS39_CL_LastTerm takes them in the
##  order of the classes of Q, which are stored by the presentation of Q (as the quotient candidates are), and the
##  classes of S are not computed.  The decision of Stage 1a does not depend on the order of the candidates (only the
##  notes and the order of the kept candidates do).  In every check of validation/stage1a_cands/README.md the new list
##  had exactly the same subgroups in the same order as the old one.  The same lifts give Omega_1(S) for rule (R3')
##  (FS39_Omega1 of scripts/stage1a_omega.g took it from the classes of S, which FS38_Candidates no longer computes):
##  an element s of order 3 lies in <z> or is (x^g) z^i as above with x of order 3, so Omega_1(S) is the normal
##  closure of z and the lifts x of order 3.  FS39_LZ_CANDLIFT := false before this file is read: as before;
##  "verify": both lists (and both Omega_1(S)) are computed, with an error if the sets differ, and the old list (and
##  order) is used.
##
if not IsBound( FS39_LZ_CANDLIFT ) then FS39_LZ_CANDLIFT := true; fi;
FS39_CL_Store := rec( keys := [], vals := [] );
FS39_CL_Counts := rec( calls := 0, hits := 0, misses := 0, kernels := 0, verified := 0, reordered := 0 );

# the classes of Q of elements of order p, in the order of ConjugacyClasses( Q ): [ exponents of the representative,
# exponents of the generators of its centralizer ] (relative to pcgsQ)
FS39_CL_Classes := function( Q, pcgsQ, p )
    local res, c, x;
    res := [];
    for c in ConjugacyClasses( Q ) do
        x := Representative( c );
        if Order( x ) <> p then continue; fi;
        Add( res, [ ExponentsOfPcElement( pcgsQ, x ), List( GeneratorsOfGroup( Centralizer( c ) ), g -> ExponentsOfPcElement( pcgsQ, g ) ) ] );
    od;
    return res;
end;

# the new candidates of the last term: the distinct C_S(x) (x of order p, C_S(x) <> S) that are not in cands, in the
# order of the classes of Q = S/<z> (q: S -> Q; key: the key of Q in FS39_CC_Store)
FS39_CL_LastTerm := function( S, p, q, Q, pcgsQ, key, z, cands )
    local pos, cl, zp, res, fam, e, x, ys, D, a, j, i, inv, gens, K, xs;
    FS39_CL_Counts.calls := FS39_CL_Counts.calls + 1;
    pos := Position( FS39_CL_Store.keys, key );
    if pos = fail then
        FS39_CL_Counts.misses := FS39_CL_Counts.misses + 1;
        cl := FS39_CL_Classes( Q, pcgsQ, p );
        if Length( FS39_CL_Store.keys ) >= FS39_CC_MAX then FS39_CL_Store := rec( keys := [], vals := [] ); fi;
        Add( FS39_CL_Store.keys, key ); Add( FS39_CL_Store.vals, cl );
    else
        FS39_CL_Counts.hits := FS39_CL_Counts.hits + 1;
        cl := FS39_CL_Store.vals[ pos ];
    fi;
    zp := List( [ 0 .. p - 1 ], i -> z^i );
    fam := FamilyPcgs( S );
    res := []; xs := [];
    for e in cl do
        x := PreImagesRepresentative( q, PcElementByExponentsNC( pcgsQ, e[1] ) );
        if not IsOne( x^p ) then continue; fi;
        Add( xs, x );
        ys := List( e[2], v -> PreImagesRepresentative( q, PcElementByExponentsNC( pcgsQ, v ) ) );
        if ForAll( ys, y -> IsOne( Comm( x, y ) ) ) then continue; fi;
        D := InducedPcgsByGeneratorsNC( fam, Concatenation( ys, [ z ] ) );
        a := List( D, d -> Position( zp, Comm( x, d ) ) );
        if fail in a then Error( "FS39_CL_LastTerm: a commutator outside <z>" ); fi;
        a := a - 1;
        j := Maximum( Filtered( [ 1 .. Length( a ) ], i -> a[i] <> 0 ) );
        inv := a[j]^( p - 2 ) mod p;
        gens := [];
        for i in [ 1 .. Length( D ) ] do
            if i = j then continue; fi;
            if a[i] = 0 then Add( gens, D[i] ); else Add( gens, D[i] * D[j]^( -( a[i] * inv mod p ) ) ); fi;
        od;
        K := SubgroupNC( S, gens );
        FS39_CL_Counts.kernels := FS39_CL_Counts.kernels + 1;
        if K in res or K in cands then continue; fi;
        Add( res, K );
    od;
    FS39_CL_OmegaMemo := [ S, xs, z ];
    return res;
end;

# FS39_CandidatesCached of scripts/stage1a_cache.g with the last term from FS39_CL_LastTerm
FS39_CL_Candidates := function( S )
    local p, ser, k, cands, i, q, Q, C, pcgsQ, key, pos, val, e, N, last, new, old;
    FS39_EC_CurrentS := S;
    if not FS39_CAND_CACHE then return FS39_CandidatesPlain( S ); fi;
    p := PrimePGroup( S );
    ser := RefinedLowerCentralSeries( S );
    k := Position( ser, DerivedSubgroup( S ) );
    cands := [];
    last := fail;
    for i in [ k + 1 .. Length( ser ) ] do          # A = S' only gives C = S
        if i = Length( ser ) then
            if FS39_LZ_CANDLIFT <> false and last <> fail and Size( ser[i - 1] ) = p then
                new := FS39_CL_LastTerm( S, p, last[1], last[2], last[3], last[4],
                                         First( GeneratorsOfGroup( ser[i - 1] ), g -> not IsOne( g ) ), cands );
                if FS39_LZ_CANDLIFT = "verify" then
                    old := Filtered( FS39_CC_Centralizers( S, p ), C -> not C in cands );
                    if Length( old ) <> Length( new ) or ForAny( old, C -> not C in new ) or ForAny( new, C -> not C in old ) then
                        Error( "FS39_CL_Candidates: the candidates of the last term differ" );
                    fi;
                    if ForAll( [ 1 .. Length( old ) ], j -> old[j] = new[j] ) then
                        FS39_CL_Counts.verified := FS39_CL_Counts.verified + 1;
                    else
                        FS39_CL_Counts.reordered := FS39_CL_Counts.reordered + 1;
                    fi;
                    new := old;
                fi;
                Append( cands, new );
            else
                for C in FS39_CC_Centralizers( S, p ) do
                    if not C in cands then Add( cands, C ); fi;
                od;
            fi;
            continue;
        fi;
        q := NaturalHomomorphismByNormalSubgroup( S, ser[i] );
        Q := Image( q );
        pcgsQ := Pcgs( Q );
        key := [ Size( Q ), CodePcgs( pcgsQ ) ];
        if i = Length( ser ) - 1 then last := [ q, Q, pcgsQ, key ]; fi;
        pos := Position( FS39_CC_Store.keys, key );
        if pos = fail then
            FS39_CC_Counts.misses := FS39_CC_Counts.misses + 1;
            val := List( FS39_CC_Centralizers( Q, p ), C ->
                       [ List( GeneratorsOfGroup( C ), g -> ExponentsOfPcElement( pcgsQ, g ) ),
                         List( GeneratorsOfGroup( Normalizer( Q, C ) ), g -> ExponentsOfPcElement( pcgsQ, g ) ) ] );
            if Length( FS39_CC_Store.keys ) >= FS39_CC_MAX then FS39_CC_Store := rec( keys := [], vals := [] ); fi;
            Add( FS39_CC_Store.keys, key ); Add( FS39_CC_Store.vals, val );
        else
            FS39_CC_Counts.hits := FS39_CC_Counts.hits + 1;
            val := FS39_CC_Store.vals[ pos ];
        fi;
        for e in val do
            C := PreImage( q, SubgroupNC( Q, List( e[1], v -> PcElementByExponentsNC( pcgsQ, v ) ) ) );
            if C in cands then continue; fi;
            Add( cands, C );
            if IsIdenticalObj( Parent( C ), S ) then
                N := PreImage( q, SubgroupNC( Q, List( e[2], v -> PcElementByExponentsNC( pcgsQ, v ) ) ) );
                SetNormalizerInParent( C, N );
            fi;
        od;
    od;
    return cands;
end;
# Omega_1(S) from the lifts kept by FS39_CL_LastTerm (a one-place memory: the group of the last call)
FS39_CL_OmegaMemo := fail;
FS39_CL_Counts.omega := 0; FS39_CL_Counts.omegaverified := 0;
if IsBound( FS39_Omega1 ) and not IsBound( FS39_CL_Omega1Orig ) then FS39_CL_Omega1Orig := FS39_Omega1; fi;
if IsBound( FS39_CL_Omega1Orig ) then
    FS39_Omega1 := function( S )
        local O, O2;
        if FS39_LZ_CANDLIFT <> false and FS39_CL_OmegaMemo <> fail and IsIdenticalObj( FS39_CL_OmegaMemo[1], S ) then
            O := NormalClosure( S, SubgroupNC( S, Concatenation( FS39_CL_OmegaMemo[2], [ FS39_CL_OmegaMemo[3] ] ) ) );
            FS39_CL_Counts.omega := FS39_CL_Counts.omega + 1;
            if FS39_LZ_CANDLIFT = "verify" then
                O2 := FS39_CL_Omega1Orig( S );
                if O <> O2 then Error( "FS39_Omega1: Omega_1(S) from the lifts differs" ); fi;
                FS39_CL_Counts.omegaverified := FS39_CL_Counts.omegaverified + 1;
                return O2;
            fi;
            return O;
        fi;
        return FS39_CL_Omega1Orig( S );
    end;
fi;
# installed when FS38_Candidates is the function of scripts/stage1a_cache.g (or this one, when the file is read again)
if IsBound( FS39_CandidatesCached ) and IsBound( FS39_CC_Centralizers ) then
    if IsIdenticalObj( FS38_Candidates, FS39_CandidatesCached ) or
       ( IsBound( FS39_CL_Installed ) and IsIdenticalObj( FS38_Candidates, FS39_CL_Installed ) ) then
        FS39_CL_Orig := FS39_CandidatesCached;
        if FS39_LZ_CANDLIFT = false then FS38_Candidates := FS39_CL_Orig; else FS38_Candidates := FS39_CL_Candidates; fi;
        FS39_CL_Installed := FS38_Candidates;
    fi;
fi;
