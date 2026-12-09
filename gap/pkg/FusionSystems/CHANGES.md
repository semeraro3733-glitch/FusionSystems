# Changes of the GAP package FusionSystems

## 1.2.11 (9 December 2026)

* **Tuple orbits in linear time.**  In `FS_FusionSystemsForBorel` the
  assignments of automizer candidates to a set D of B-classes are taken up
  to the action of the stabilizer of D in the normalizer of Aut_F(S) in
  Aut(S) (a union-find over the Cartesian product of the candidate lists).
  The implementation was quadratic in the number `prod` of assignments:
  * each image tuple was located by `Position` in the list of all tuples
    (a linear search);
  * the Cartesian product was formed again for each orbit representative.

  This is why the reduction was only made for `prod` up to
  `FS_Options.tupleBound` = 200 000.  Above that bound every assignment was
  tested, at about 10 ms each.
* What changed:
  * The position of a tuple in the lexicographically ordered product is
    now computed from its entries (mixed radix).
  * The representatives are taken from the list formed once.
  * The action of a generator on the candidates of a B-class, which
    depends only on the generator and the class, is computed once per
    Borel subgroup.  Before, it was computed again for every set D
    containing the class.
  * The default `tupleBound` is now 10^7.  The Cartesian product was
    already formed for every set D, so the only extra memory is the
    union-find array.
* The orbits, and so the representatives tested and the systems found,
  are the same as before.  Checks (`order39/validation/tuples_1.2.11/`):
  * on 300 random instances (280 with a proper reduction), the old and the
    new union-find gave the same representatives;
  * the Stage 2 results with systems of `order39` were recomputed (see the
    notes there).
* For Syl_3(Alt(21)) (`order39`, `known.4`), Borel subgroup 3 has 729 x 729
  assignments to its two classes of order 3^8.  The first campaign stopped
  there after six hours.  These assignments now fall into 10 orbits, found
  in about 220 seconds, which are rejected at once (not p-perfect).

## 1.2.10 (22 November 2026)

* **Maxenough closure candidates by coprime action.**  For a closure K whose
  normalizer R = N_W(K) has more than `FS_Options.closureCosetBound` cosets
  in W = N_{Aut(P)}(T), while N_K(T) has a W-conjugate in Aut_B(P),
  `FS_MaxenoughClosureCandidates` returned fail, and
  `FS_BorelCompatibleCandidates` fell back to `FS_CandidatesFromClosures`
  (all W-conjugates of the candidates from the closures, then the Borel
  test).  For p-class 2 groups of `order39` with closures of 1.6 or 3.2
  million cosets this meant about 2000 candidates and about 240 seconds for
  each Borel subgroup.  Now the cosets R w fixed by Aut_B(P) are found by
  `FS_MaxenoughCoprimeCandidates` (`FS_Options.coprimeFixedCosets`, true by
  default):
  * T is a normal Sylow p-subgroup of Aut_B(P) and lies in R, so R w is
    fixed by Aut_B(P) if and only if it is fixed by a complement Q0 of T.
  * U = O_p(W) permutes the cosets of R; its orbits are the sets R U w, one
    for each coset of RU, and Q0 permutes the orbits.  R U w is
    Q0-invariant if and only if Q0 <= (RU)^w.
  * In a Q0-invariant orbit, R^w meet U Q0 maps onto U Q0 / U, so it
    contains a complement C of U in U Q0, and C = Q0^g with g in U Q0
    (Schur-Zassenhaus); then R w g^-1 is fixed by Q0.  By Glauberman's lemma
    C_U(Q0) is transitive on the Q0-fixed cosets of the orbit.
  * So |W : RU| orbit tests are needed (at most
    `FS_Options.coprimeOrbitBound`, default 10^5; otherwise fail is returned
    as before), and a transversal of C_U(Q0) over its stabilizer, instead of
    the action on the cosets of R.
* Checks (`order39/validation/coprime_1.2.10/`):
  * Against the fallback which it replaces (`coprime_vs_fallback_497.g`):
    in a Stage 2 run of pc2fibre.497 (from Borel 471 to 542 of 1579), every
    call for which version 1.2.9 returns fail was computed both ways, and
    the candidate lists were compared as sets.  15 calls, all equal, all
    with candidates (43 in all).  The coprime method took 129 seconds for
    the first call (which builds the transversal of RU) and about 4 seconds
    for each of the others; the fallback took about 235 seconds per call.
  * Against the coset action (`coprime_vs_cosets_76.g`): in Stage 2 of
    SmallGroup(7^6,794) and SmallGroup(7^6,780) of `order76`, every call was
    made with the coset action (bound 200000, method off) and with the
    coset bound lowered to 100 and the method on, and the latter list was
    used.  118 and 269 calls, all equal; in 794 there were 20 calls of
    `FS_MaxenoughCoprimeCandidates`, with 68 candidates.  The result is the
    same 79 systems for 794 (identical descriptions) and 8 systems for 780.
    For 780 the descriptions differ only in the names that
    `StructureDescription` gives to the same automizers, as noted for 1.2.3;
    780 did not reach the new method.
  * The method in a copy inside a test script, before it was moved into
    the package (`coprime_stage2_495.g`, `coprime_test.g`): 950 calls in a
    Stage 2 run of pc2fibre.495 with fewer than 200000 cosets, compared with
    the coset action, all equal (61 with candidates); and 62 random
    2-subgroups as Aut_B(P) for one closure, all equal.
  * End to end: pc2fibre.174 with the method on (resumed at Borel 8431 of
    12280) gives 0 systems as before, with the same record (|Out_F(S)|,
    numbers of candidates, systems) for each of the 12280 Borel subgroups.

## 1.2.9 (20 November 2026)

* **Bug fix: lost candidates in `FS_RadicalCandidates`.**  This function
  lifts the automizer candidates Abar of Out(P)/O_p(Out(P)) to Out(P).  For
  each complement Kc of R = O_p(Out(P)) it took TK = `SylowSubgroup( Kc, p )`
  and kept Kc only if TK was R-conjugate to a lift of Tbar (the image of
  Out_S(P)).  Kc maps isomorphically onto Abar, but TK may map onto a Sylow
  p-subgroup of Abar other than Tbar.  No lift of Tbar is then R-conjugate
  to it, and the complement was lost.  TK is now the Sylow subgroup of Kc
  over Tbar, `Intersection( Kc, PreImage( nat, Tbar ) )`.
  * On 3^4 : SL_2(9), the version before found no candidate in each of five
    runs, and the fixed one finds SL_2(9).  On 3^4 : GL_2(9) the counts are
    0 and 4 (`order39/validation/radical_lift/`).
  * The function has existed since 30 October 2026.  It is used for a
    proto-essential P with these properties: P is not elementary abelian;
    Out_S(P) is not cyclic of order p, or the t-closures failed;
    |Out(P)| > `FS_Options.perfectBound`; the lattice is infeasible; and
    the caller's candidates function gives no answer.  Results computed
    through it may lack automizer candidates.  The affected Stage 2 runs of
    `order38` and `order39` are being checked
    (`order39/validation/radical_lift/`).
  * `FS_LiftClosures` (cyclic Tbar) takes the preimage of the generator in
    the complement, so it was correct.

## 1.2.8 (20 November 2026)

* **The extensions H = Y M in `FS_PerfectCandidates` through L/Y.**  For each
  conjugate Y of a perfect subgroup normalized by T, the candidates are
  the groups H = Y M with T <= M <= R0 (R0 = N_G(Y) meet N_G(U), U = T meet
  Y) and |H|_p = |T|.  Up to version 1.2.7 all the subgroups M between T
  and R0 were listed with `IntermediateSubgroups( R0, T )`.  For
  r5c4.374659 of `order39` this means |R0| = 55296 over |T| = 9, which
  did not finish.
  * Now the subgroups of Lb = L/Y, with L = Y R0, which contain the image
    of T as a Sylow p-subgroup are taken, one per conjugacy class of Lb.
    Every such subgroup is the image of some H (H = Y (H meet R0), by
    Dedekind's law).  Two of them that are conjugate in Lb are conjugate
    under the image of N_L(T) <= N_G(T), by a Frattini argument.  Here
    |Lb| = 768, with 311 classes of 3'-subgroups.
  * When Lb is soluble, every such H has perfect residuum Y.  The groups H
    from different classes of Lb are then not N_G(T)-conjugate (a
    conjugating element normalizes Y and U, so it lies in R0), and they
    are only compared with the candidates found before.
  * The result is the same set of candidates up to N_G(T)-conjugacy.
    Checks (`order39/validation/perfect_1.2.7/synthetic_out_1.2.8.txt`): the
    candidates of this and the previous algorithm were compared up to
    N_G(T)-conjugacy on the direct products of 1.2.7.  All 568 comparisons
    agree, with no errors.  The run stopped at its time limit before the
    last test groups.  On r5c4.374659 (|Lb| = 768) the new algorithm finds
    311 candidates.

## 1.2.7 (20 November 2026)

* **Perfect subgroups through the perfect residuum.**  `FS_PerfectCandidates`
  now applies `RepresentativesPerfectSubgroups` to the perfect residuum D of
  G, which contains every perfect subgroup of G, instead of to G.  Classes
  of perfect subgroups under D-conjugacy cover those under G-conjugacy;
  several of them may fuse in G, which only costs time, since the
  candidates are collected up to N_G(T)-conjugacy as before.
  * For r5c4.374659 of `order39`, the candidate P = 3^{1+2}_+ x 3^4 has
    Out(P)/O_3(Out(P)) = GL_2(3) x GL_4(3).  GAP did not finish the
    perfect subgroups of this group within 20 minutes here, and helper B's
    run was stuck there for more than a day.  For D = SL_4(3) it takes 17
    seconds.
* **Parent of a conjugated intersection.**  In the same function,
  R0 = (N_G(Y) meet N_G(U))^n was formed with `ConjugateSubgroup`.  The
  intersection can be its own parent, which does not contain its conjugate
  by n, and `IntermediateSubgroups( R0, T )` then failed.  Callers caught
  the error and reported an INCOMPLETE enumeration, so no result was wrong,
  but some could be needlessly incomplete.  `ConjugateGroup` is used now.
* Checked (`order39/validation/perfect_1.2.7/`) by comparing the candidates
  of this and the previous version, up to N_G(T)-conjugacy, on direct
  products of soluble groups with A6, S6, M10, PGL_2(9), PGammaL_2(9),
  L3(4), M11 and others, for T the Sylow 3-subgroup and its subgroups of
  order 3 and 9.  No differences in the 122 cases compared before the
  parent fix.  The eight cases where both versions failed were those of
  the parent bug.

## 1.2.6 (20 November 2026)

* **Closures Kbar = O_{p'}(Kbar) <x> lifted directly.**  For r5c4.338424 of
  `order39` (order 3^9), the layer closures of a subgroup of order 3^8 gave
  Kbar = SL_2(3) over R = O_3(Out(P)) of order 3^15, with 11664 conjugates
  t_j of t to try.  1.2.4 had made this feasible by passing to the
  complements of C = C_R(Q_8) (order 3^9) in N(Q_8), but there are up to
  |H^1(C_3, C)| classes of those complements, each tested against every
  t_j.  This was not finished after half an hour, and helper B's runs
  without 1.2.4 had run out of 10 GB.
  * When Kbar = D <x> with D = O_{p'}(Kbar) <> 1,
    `FS_ClosuresOverKbarDirect` lists all complements containing t_j as
    Dt^r <t_j>: r runs over a transversal of C in R (|R : C| = 729 here),
    and t_j must normalize Dt^r.
  * For r5c4.338424 none of the 11664 x 729 pairs passes, so the SL_2(3)
    closure does not lift.  This takes 2 minutes.
  * Otherwise, or if |R : C| times the number of t_j exceeds
    `FS_Options.liftDirectBound` (10^8), the complements are used as
    before.
  * The final closures are the same: every complement containing t_j is
    found, and the deduplication up to C_G(t) follows as before.
  * Checked by computing every call of `FS_LiftClosures` with this and the
    previous version and comparing the closures up to C_G(t)-conjugacy: the
    20 groups of 1.2.4 (0 systems), r4c5.23620 (the same 10 systems), and
    the closures of r5c4.340077 (orders 3 and 24).  No differences.

## 1.2.5 (19 November 2026)

* **Cheaper tests of N_A(T) against Aut_B(P), and no cache for long
  candidate lists.**  For a Borel subgroup of pc2fibre.294 of `order39`
  (Borel subgroup 167; P of order 3^8, W = N_{Aut(P)}(T) of order 10^13), one
  closure was beyond the coset method, and the fallback formed 640 groups
  A = K Q.  Their groups N_A(T), all of order 216, had the same
  `FS_ConjugacyInvariant`.  `FS_SylowNormalizerClass` sorted them into
  W-classes by conjugacy tests of seconds each against a growing register:
  530 of the 640 after 47 minutes.  The run had not finished when it was
  stopped.  Then the 640 groups, with their stabilizer chains, stayed in
  the closure cache (2 GB for one key, and up to four keys are kept), and
  the groups of this kind ran out of 4 GB after a few hundred of their 1579
  Borel subgroups.
  * `FS_LayerInvariant(h, Y)`: the element orders with the ranks of g - 1 on
    P/Phi(P) and on Phi(P)/Phi(Phi(P)), over the image of Y, computed from
    its conjugacy classes.  `FS_SameLayerInvariant` compares two subgroups by
    order, `FS_ConjugacyInvariant` and this invariant, the finer ones only
    when the cheaper ones agree, and keeps them in attributes.
  * In the maxenough case `FS_BorelCompatibleCandidates` skips a candidate
    whose N_A(T) does not have the invariants of Aut_B(P) before it reaches
    the register.  The register and `FS_ClosureMeetsAutB` use the same
    comparison.  A skipped group cannot be W-conjugate to Aut_B(P), so the
    candidates are the same.
  * `FS_CandidatesFromClosures` keeps a list of groups K Q in the closure
    data only if it has at most `FS_Options.closureListCache` (64) members.
  * Borel subgroup 167 of pc2fibre.294 now takes 2 minutes, with the same
    candidate counts, and the live memory after it is 0.6 GB instead of
    2.1 GB.  Checked by computing Stage 2 with the old and the new version:
    SmallGroup(7^6,794) (the same 215 candidate counts and 79 systems),
    r2c8.3 (29 counts, 7 systems), known.3 (2 systems, the same 2 candidate
    systems tested; three classes are reached in a different order, so that
    three counts "1" become "skipped (normal, O_p(F) = 1)", as they may when
    all other classes have no candidate).

## 1.2.4 (19 November 2026)

* **Lifting closures through the p'-core.**  `FS_LiftClosures` found the
  closures of Out(P) above a closure Kbar of Out(P)/O_p from the complements
  of R = O_p(Out(P)) in its preimage (`ComplementClassesRepresentatives`).
  For the group r5c4.340077 of `order39` (order 3^9), P has order 3^8,
  |R| = 3^16 and Kbar = SL_2(3).  There this computation ran out of 3 GB in
  the pipeline, and helper B's runs ran out of 10 GB at the same step.  A
  standalone run of the same call took 15 seconds, so its cost depends on
  the state of the session.  Now `FS_ComplementsThroughPPrimeCore` is used:
  if D = O_{p'}(Kbar) <> 1, the complements of R up to R-conjugacy are the
  complements of C_R(Dt) in N(Dt), up to C_R(Dt)-conjugacy, for a fixed
  complement Dt of R over D.  D is a 2-group here, so C_R(Dt) is small.
  Checked by computing every call of `FS_LiftClosures` with both versions
  and comparing the closures up to conjugacy under C(t): 20 groups of order
  3^9 whose Stage 2 uses the layer closures (all with 0 systems, as before),
  r4c5.23620 (the same 10 systems), and the closures of P in r5c4.340077
  (orders 3 and 24 with both versions).  `FS_RadicalCandidates` is unchanged.

## 1.2.3 (19 November 2026)

* **Closure candidates without the subgroup lattice of a Hall subgroup.**
  For a closure K whose normalizer R in W = N_{Aut(P)}(T) has more than
  `FS_Options.closureCosetBound` cosets in W,
  `FS_MaxenoughClosureCandidates` gave up for all closures, and
  `FS_CandidatesFromClosures` then computed all classes of subgroups of a
  Hall p'-subgroup of R in the permutation model of Aut(P).  For the group
  `pc2fibre.298` of `order39` (order 3^9) a closure with 1594323 cosets and
  a Hall subgroup of order 2^10 in degree 6558 filled 4 GB at the 24th of
  746 Borel subgroups, although only the 35 classes of subgroups of order 2
  were needed, and the closure gives no candidate at all.  Two changes:
  `FS_MaxenoughClosureCandidates` skips such a closure when no
  W-conjugate of N_K(T) lies in Aut_B(P) (`FS_ClosureMeetsAutB`; a
  candidate A = K^w Y has N_A(T) >= N_K(T)^w), and `FS_HallClassesOfSizes`
  computes the classes of subgroups of the Hall subgroup only for the
  orders needed, size by size in an isomorphic pc group
  (`SubgroupsSolvableGroup` with `ExactSizeConsiderFunction`).  The
  candidates are the same.  Checked by computing every call of
  `FS_BorelCompatibleCandidates` with closure candidates with both versions
  (old and new code, closure caches cleared before each) and comparing the
  candidate lists as sets: SmallGroup(7^6,794) (122 calls; the 79 systems
  have the same descriptions as before) and SmallGroup(7^6,780) (269 calls;
  8 systems, each isomorphic to one of the 8 stored ones, although
  `StructureDescription` names some automizers differently from run to
  run); and with `FS_Options.closureCosetBound` lowered to 100, so that both
  versions leave the coset method much more often: SmallGroup(7^6,794) (122
  calls; the old version took the fallback 30 times, the new one 11 times,
  the other 19 closures being skipped by `FS_ClosureMeetsAutB`; the same 79
  systems) and the first 23 Borel subgroups of `pc2fibre.298` (85 calls).
  No list differed.  `FS_HallClassesOfSizes` was also compared with the
  whole lattice, size by size, for seven soluble groups.  `pc2fibre.298`
  now finishes its 746 Borel subgroups in 14 minutes in less than 1 GB.

## 1.2.2 (18 November 2026)

* **t-closures from the subnormal closure of t.**  `FS_CyclicClosures`
  started Parker's descent (`FS_ClosuresDescent`) from the whole group
  G = Out(P) (or G/O_p(G)), although a t-closure K = <t^K> always lies in
  the subnormal closure of <t> in G, as the descent already assumes for the
  intermediate groups.  For P = 3^2 x UT_3(9) (an index-3 subgroup of
  UT_3(3) x UT_3(9), order 3^9) the descent computed the subgroup lattice of
  Out(P)/O_3 = GL_2(3) x GammaL_2(9)-like (order 552960) and ran out of
  memory, while the subnormal closure of t is SL_2(3).  The descent now
  starts from the subnormal closure; the closures are the same.  Checked by
  computing Stage 2 again for `r2c8.3`, `known.1` (Syl_3(PSp_6(3))) and
  `known.2` (Syl_3(Omega_7(3))) of `order39`: the same 7, 3 and 6 systems,
  with identical descriptions.

## 1.2.1 (17 November 2026)

The version used for the groups of order 3^9 (`order39/README.md` in the
repository).

* **The registry of S-classes without conjugacy tests.**
  `FS_RegistryPosition` identified a subgroup which was not looked up
  before by its invariants and `RepresentativeAction` against the
  representatives with the same invariants, that is by one orbit
  enumeration for each of these representatives and for each new member of
  a class.  For the candidate systems on a Sylow 3-subgroup of PSp_6(3)
  (order 3^9; three essential subgroups of order 3^8 with 4083 classes of
  S-centric subgroups) these tests took 86 per cent of the time of the
  complete saturation test, about 0.3 seconds per subgroup, and the test of
  the first candidate system was not finished after 35 minutes.  Now the
  keys of all S-conjugates of the subgroup are computed once (a transversal
  of its normalizer); the smallest key is a canonical key of the class, and
  the keys of all members of a new class are stored with the conjugating
  elements, so that later questions about members of the class are answered
  by a table (a hash table, `FS_RegistryLookup`, `FS_RegistryStore`; one
  sorted list would not do for 10^5..10^6 keys).  The Borel subgroup of the
  fusion system of PSp_6(3) (8 candidate systems, one saturated) now takes
  3.3 minutes.  Options: `FS_Options.registryByOrbits` (default `true`),
  `registryOrbitBound` (2500: the old method is used for longer orbits) and
  `registryOrbitStore` (1 500 000 keys).  The numbering of the classes and
  their representatives are as before; the test files give the same
  results.

## 1.2.0 (17 November 2026)

The version used for the classification of the saturated fusion systems on
the groups of order 7^6 (`order76/README.md` in the repository).

* **Saturation test.**  Up to version 1.1.1 the test ran over the
  S-centric subgroups U of the essential subgroups E with U/Z(E) invariant
  under the given generators of Aut_F(E) only (`SubgroupsSolvableGroup`
  with the option `actions` returns the invariant subgroups, not
  representatives of the orbits), not over all S-centric subgroups of the
  essential subgroups as the criterion (Proposition 3.11 of the paper on
  the groups of order 3^8) requires: for the fusion system of PSL_4(3) it
  looked at 7 of the 52 classes, for PSU_4(3) at 3 of 32.  So `true` was
  only a necessary condition.  `IsSaturated` now uses the old list as a
  first, cheap stage and then tests all S-centric subgroups of the
  essential subgroups (`FS_CentricClassesInEssentials( F, true )`,
  `FS_CentricClassIdsIn`, `FS_SaturationCheckClasses`);
  `FS_Options.saturationTest := "invariant"` restores the old test, and
  `FS_Diagnostics.rejectedByCompleteTest` counts the candidate systems
  which pass the first stage and fail the second.  No such system occurred
  in the classifications recomputed with this version (orders 3^4, 3^5,
  7^3, 7^4, 7^5, 7^6), nor in the reruns of Stage 2 for the 16 groups of
  order 3^8 with fusion systems, whose classification had been computed
  with the old test: the same 305 systems
  (`order76/validation/3_8_recheck`, `3_8_recheck_final`).
* **Speed of the saturation test.**  `HasSurjectivityProperty` computed
  Aut(V) again for every overgroup V of P in N_S(P), for every P and every
  candidate system (64 of the 77 seconds of one test on
  7^{1+2}_+ x 7^{1+2}_+).  Now V runs through representatives of the
  N_S(P)-classes only, and Aut_F(V) is formed in the representative of the
  S-class of V in the registry, whose automorphism group is kept; the
  stabilizer of P in Aut_F(V) is the stabilizer of a subspace of
  V/Phi(V) when P contains Phi(V).  The test whether P is F-radical no
  longer computes O_p(Aut_F(P)) in a permutation model:
  as Aut_S(P) is a Sylow p-subgroup of A = Aut_F(P), O_p(A) is the image
  of the elements of N_S(P) which act trivially on the composition factors
  of the A-module P/Phi(P) (`FS_PCoreOrderOfAutomizer`, `FS_FrattiniMatrix`;
  `FS_Options.radicalTestByModule := false` restores the computation with
  `PCore`; the two were compared on the systems of the orders 7^3, 7^4,
  7^5).  A test on 7^{1+2}_+ x 7^{1+2}_+ now takes 4 to 8 seconds once the
  automorphism groups of the class representatives are known; the 16
  groups of order 3^8 took 61 minutes instead of 572
  (`order76/validation/3_8_recheck_final`).
* **Registry of S-classes** (`FS_ClassRegistry`, `FS_RegistryPosition`,
  `FS_KeyOf`): the subgroups of S met by the lazy fusion graphs of all
  candidate systems on S are identified through an integer key of their
  canonical pcgs and stored once per S-class with their invariants; the
  nodes of the graphs share these representatives (`FS_NodeOfClass`).
* `FS_IsStronglypSylow`: for odd p the Sylow p-subgroups of PSU_3(p^k) are
  recognised by invariants (`FS_IsHeisenbergOverSquareField`,
  `FS_SylowSubgroupSU3`); the earlier comparison with
  `SylowSubgroup( SU( 3, p^k ), p )` does not finish for p = 7.
* `FS_CharacteristicSubgroupTest` works inside the largest
  Aut(S)-invariant subgroup of the intersection of the proto-essential
  subgroups (208 s -> 0.1 s for SmallGroup(7^6,66)).
* `FS_AutModuloPCore`: Aut(S)/O_p(Aut(S)) for a permutation model of
  Aut(S) through the action on S/Phi(S), restricted to few orbits when
  this is faithful (`FS_SmallerOrbitAction`).  `BorelSubgroups`: the
  classes of p'-subgroups of Q = Aut(S)/O_p(Aut(S)) are taken from the
  whole subgroup lattice of Q for |Q| <= `FS_Options.fullLatticeBound`
  (GAP computes it through the radical; the lattice of the p'-subgroups by
  cyclic extension did not finish for Q = GL_2(7) wr C_2 with its 10 514
  classes of 7'-subgroups).  The classes of composite order are lifted
  inside a complement of O_p in the preimage of a larger p'-subgroup
  instead of through a Hall subgroup of each preimage, and the conjugacy
  tests are preceded by a cycle structure invariant.  For a permutation
  group Q with |Q| > `FS_Options.borelCoverBound` (20 000; always with
  `FS_Options.borelMethod := "cover"`, never with `"lattice"`) the classes
  are found from above (`FS_PPrimeCovers`, `FS_PPrimeSubgroupClasses`:
  p'-subgroups Y_j covering all p'-subgroups up to conjugacy, by descent
  through maximal subgroups and Hall subgroups after dividing out the
  normal p'-part of the Fitting subgroup, and the classes of subgroups of
  the Y_j fused under Q) and lifted without a search, by the inverse of
  Aut(S) -> Q on a complement of O_p(Aut(S)) over Y_j.  With
  `FS_Options.borelMethod := "latticecover"` the classes are taken from
  the lattice of Q and conjugated into the Y_j through the actions of Q on
  the cosets of the Y_j (`FS_PPrimeSubgroupClassesByLattice`); this is the
  faster way if the Y_j have many classes of subgroups which fuse in Q.
  The records have the components `size` and `bar` (the class
  representative in Q).  `FS_Options.borelFilter` (a function of S and a
  p'-subgroup of Q which is invariant under conjugation; also the option
  `borelFilter` of `FS_AllFusionSystemsSetup`, a function of S, the
  proto-essential subgroups and their automizer candidates which returns
  such a filter or fail) restricts the classes to those which can be the
  image of Out_F(S), and with `FS_Options.lazyBorels` the subgroups of the
  model of Aut(S) are formed only when a Borel subgroup is used
  (`FS_RealizeBorel`).
  `FS_Options.borelListFile` keeps the classes in a file, in a form which
  does not depend on the permutation representation of Q (matrices on
  S/Phi(S) of p'-subgroups lifting the Y_j and the class representatives;
  `FS_WriteBorelClasses`, `FS_ReadBorelClasses`, component `fmats` of the
  records): the enumeration is not reproducible from one GAP session to
  the next, and with the file an interrupted classification can be
  resumed and several processes can share one numbered list.
* `FS_FusionSystemsForBorel`: before the normalizer of Aut_F(S) in Aut(S)
  is computed, the conditions O^p(F) = F and O_p(F) = 1 are tested once for
  all classes which still have automizer candidates (the focal subgroup
  lies in < [S, Aut_F(S)], P_j >; a subgroup of the cores of the P_j which
  is invariant under Aut_F(S) and under all candidates is normal in every
  system built from them).  In a permutation model of Aut(S) of degree
  above `FS_Options.normalizerDegreeBound` (20 000) the normalizer, which
  only serves to treat the sets of classes and the assignments of
  automizers up to symmetry, is replaced by Aut_F(S) itself (it did not
  finish in 15 minutes in degree 100 842); isomorphic systems are removed
  at the end as before.
* `FS_IsGenuineEssentialNode` (is a stored essential subgroup P essential,
  i.e. does Out_F(P) have a strongly p-embedded subgroup?) works in the
  image of Aut_F(P) in GL(P/Phi(P)) (`FS_FrattiniImage`): the kernel is a
  normal p-subgroup, so either it is larger than Inn(P) and the answer is
  no, or Out_F(P) is this image.  The quotient by Inn(P) in a permutation
  model of Aut(P) took 7 to 17 seconds per essential subgroup of each
  system on 7^{1+2}_+ x 7^{1+2}_+.
* `FS_AutBGenerators` uses generators of the stabilizer of the S-class of
  P in the complement C of Inn(S) in Aut_F(S) (an orbit of class numbers
  of the registry) instead of a loop over all elements of C, and
  `FS_ComplementElements` no longer lists the elements of C as
  permutations of the model of Aut(S) (9216 elements of degree 117 600 for
  UT_3(49): 4.3 GB).
* `FS_AutHandle`: a subgroup object which is the whole group S uses the
  automorphism group of S, and `FS_Options.autHandleHook` can supply the
  automorphism group of a group for which autpgrp is too expensive
  (UT_3(49): `order76/scripts/aut_heisenberg.g`).
* Automizer candidates from closures: N_A(T) = N_K(T) Q for A = K Q is used
  instead of a normalizer computation for each K Q; for Borel compatible
  candidates with N_A(T) = Aut_B(P) the cosets of N_W(K) in
  W = N_{Aut(P)}(T) fixed by Aut_B(P) are read off a permutation action
  computed once per closure (`FS_MaxenoughClosureCandidates`; 0.5 s -> 65 ms
  per Borel subgroup for SmallGroup(7^6,68)); the cached conjugates are
  bounded (`FS_Options.closureConjCache`).
* The complement of Inn(S) in Aut_F(S), the group Aut_F(S) and its
  normalizer in Aut(S) are computed once per Borel subgroup and shared by
  the candidate systems (`FS_ComplementDataOfBorel`, `FS_AutFSModel`,
  `FS_AutFSNormalizer`).
* `ProtoEssentialSubgroups`: option `test` (a replacement for
  `FS_IsProtoEssentialByTests` in the closure); `AllFusionSystems`: options
  `protoTest` and `protoCandidates`.

## 1.1.1 (6 November 2026)

* `ProtoEssentialSubgroups`: Gautam's theorem gives the essential subgroups
  only up to F-conjugacy (an essential subgroup is F-conjugate to a
  proto-essential member of `CentralSeriesCentralizers(S)`), not up to
  S-conjugacy.  The candidates passing the tests are now closed under
  Aut(S) and under the automorphism groups of proto-essential overgroups
  (`FS_GautamClosure`, Gautam's Algorithm 3.9), instead of discarding the
  Aut(S)-orbits which leave the candidate list.  Option `closure := false`
  restores the old behaviour.  New function `FS_IsProtoEssentialByTests`.
  For the groups of order 3^8 the closure was computed separately for all
  groups where the list of proto-essential subgroups is used and gives the
  same lists (`order38/scripts/closure_check.g`), so the classification is
  unchanged.

## 1.1.0 (4 November 2026)

The version used for the classification of the saturated fusion systems on
the groups of order 3^8 (`order38/paper/paper.pdf` in the repository).

* `BorelSubgroups`: classes of 3'-subgroups of prime power order of
  Aut(S)/O_p(Aut(S)) are lifted inside one fixed Sylow subgroup per prime
  (paper, Lemma 3.4) instead of through a Hall subgroup of each preimage
  (BorelSubgroups of SmallGroup(6561,1387224): 48 s instead of 489 s).
* The B-classes of proto-essential subgroups and the groups Aut_B(P) are
  computed from the permutation action of Aut(S) on the S-classes of
  proto-essentials (`FS_ProtoClassAction`, paper, Lemma 3.13), for
  complements of order at least `FS_Options.classActionBound` (default 16).
* Automizer candidates from t-closures (`lib/closures.gi`): closures of
  Out(P) through those of Out(P)/O_p(Out(P)) (paper, Lemmas 3.6, 3.7); the
  Borel compatibility test sorts the groups N_A(T) into W-classes once
  (paper, Lemma 3.10) and is done at one representative of each
  Aut(S)-class of proto-essentials (paper, Lemma 3.14); caches of the last
  `FS_Options.closureKeyCache` orders.
* Restriction groups (extension axiom, paper, Lemmas 3.8, 3.9) bound the
  normaliser of Out_S(P) in a candidate; the earlier choice of the
  p'-parts from a fixed closure, which lost candidates, is corrected.
* Isomorphism test: compares F-classes of genuinely essential subgroups (two
  systems with different numbers of stored S-class representatives of the
  same F-class were declared non-isomorphic).
* The saturation test runs only over the subgroups of the essential subgroups
  (paper, Proposition 3.11).
* `FS_Diagnostics` records every incomplete enumeration of automizer
  candidates.
* No syntax warning when the package is loaded (`FS_CandidatesInGroup` is
  declared in `candidates.gd`).

## 1.0.0 (16 October 2026)

First version: a GAP implementation of the algorithms of Parker and
Semeraro (Math. Comp. 90 (2021), arXiv:2003.01600) with Gautam's search for
essential subgroups (arXiv:2607.24674) and a saturation test which does not
construct the fusion graph.
