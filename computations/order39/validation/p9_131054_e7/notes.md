# p9.131054: the elementary abelian class of order 3^7 (25 December 2026)

## The problem

p9.131054 (parent 2187#9106; code 51980740647770179884340358332023552) has Stage 1a candidates of orders
6561, 2187, 729, 729, 729. The one of order 2187 is the following subgroup E:

* E is elementary abelian of order 3^7 and normal in S.
* T = Aut_S(E) is elementary abelian of order 9.
* Every element of T# has Jordan type J3 + J2 + 2 J1 (rank 3).
* dim C_E(T) = 4, dim [E, T] = 4 and dim ([E, T] ∩ C_E(T)) = 2.
* |Z(S)| = 3^4 and |Aut(S)|_{3'} = 2^9.

Sources: `../borel_split/p9_131054/e7cands.out` and `e7probe.out`.

The package stops for E because |GL_7(3)| is above perfectBound: "too large for the enumeration of
automizer candidates", so E gets no candidates. stage2.g then tries the U-test with the bound for
incomplete classes (FS39_UBoundIncomplete = 2 here), and the test fails. So every run of the group made
so far could only end INCOMPLETE:

* helper C's Borel subgroups 1-38;
* the parts w1-w3 of `../borel_split/p9_131054/launch_w.sh`.

Their Borel loop covered only the systems in which E is not essential. They were stopped on
25 December: w1 here at 16:08:46 UTC, and helper A was asked to stop w3 at 16:09 UTC.

The other 13 heavy groups of parent 2187#9106 were checked with `../borel_split/e7scan.g`
(`e7scan.out`). None of them has such a class:

* p9.128146 has an elementary abelian class of order 3^7 with |N_S(P) : P| = 9, but its T has
  transvections, and the transvection rule of tables27.g excludes it.
* The other twelve groups have no elementary abelian class of order 3^7.

## Lemma

**Hypotheses.**

* V = GF(3)^7.
* T ≤ GL(V) is elementary abelian of order 9, rank(t - 1) ≤ 3 for every t in T#, and dim C_V(T) = 4.
* A ≤ GL(V) has T as a Sylow 3-subgroup, has a strongly 3-embedded subgroup, and O_3(A) = 1.
* With K = O^{3'}(A), the quotient A/K is a 2-group.

**Conclusion.** One of the following holds:

* **(L)** A leaves a line ℓ ⊆ C_V(T) invariant.
* **(M)** V = V0 ⊕ M' as A-modules, where
  * V0 = C_V(K) has dimension 2 and A acts irreducibly on it;
  * M' = [V, K] has dimension 5, and K acts on it as M11 (the 5-dimensional module with
    dim C_{M'}(T) = 2);
  * A = K × Q, where Q = A ∩ (GL(V0) × ⟨-1_{M'}⟩) is a 2-group with irreducible projection to GL(V0).

**Proof.**

*The composition factor M.* By the lemma of part 4 of `../incomplete_r6c3/README.md` ("all ranks at
most 3"), K is perfect and V has exactly one non-trivial composition factor M for K. The pair
(K/C_K(M), M) is one of the following:

* A6 on the module of dimension 4 (dim C_M(T) = 1, H^1(M) = H^1(M*) = 2);
* SL(2,9) on GF(9)^2 (dim C_M(T) = 2, H^1(M) = H^1(M*) = 0);
* M11 on M_a of dimension 5 (dim C_M(T) = 2, H^1(M_a) = 0, H^1(M_a*) = 1);
* M11 on M_b = M_a* (dim C_M(T) = 1).

The numbers are from `../incomplete_r6c3/h1_modules.txt`.

*The submodules V0, V1 and V_b.* Let V0 = C_V(K) and V1 = [V, K]; both are A-invariant.

1. C_{V/V0}(K) = 0. If v + V0 is K-fixed, then k ↦ (k - 1)v is a homomorphism from the perfect
   group K to V0, so it is trivial.
2. [V1, K] = V1, so V1 has no trivial quotient. On V/[V, K, K], K stabilizes a flag of length 2,
   so its image there is abelian, hence trivial.
3. By (1), the socle of V/V0 is the only non-trivial factor M. Let V_b be its preimage. K is
   perfect and acts unipotently on V/V_b, so it acts trivially there. Hence V1 ⊆ V_b, and
   V_b = V0 + V1.
4. K acts faithfully on M. Its kernel on M acts trivially on V0, V_b/V0 and V/V_b. That kernel is
   a 3-subgroup, normal in A, hence trivial.

*Fixed points.* By (1) and Step 3 of the README (restriction from K to T is injective on H^1(K, M)),
C_{V/V0}(T) ≅ C_M(T). Hence 4 = dim C_V(T) ≤ a + dim C_M(T), where a = dim V0. Let b = dim V/V_b, so
a + dim M + b = 7. The four cases:

* **A6:** a ≥ 3 and a + b = 3, so a = 3 and b = 0.
* **SL(2,9):** H^1(K, M) = 0, so V/V0 = (V_b/V0) ⊕ (a K-trivial complement). By (1) the complement
  is 0, so b = 0 and a = 3.
* **M11 on M_b:** a ≥ 3 but a + b = 2. This case does not occur.
* **M11 on M_a:** a ≥ 2, so a = 2 and b = 0.

So V/V0 ≅ M in every case.

*A/K a 2-group.* K acts trivially on V0, so A acts on V0 through the 2-group A/K. The module V0 is
therefore semisimple, with irreducible constituents of dimension a power of 2.

* **A6 and SL(2,9):** dim V0 = 3, so V0 contains an A-invariant line ℓ. Since T ≤ K,
  ℓ ⊆ V0 ⊆ C_V(T). This is (L).
* **M11:** V1/(V0 ∩ V1) ≅ M_a, and V1 has no trivial quotient (2). So the classes of the extension
  in Ext^1(M_a, k) ≅ H^1(K, M_a*) are linearly independent, and dim (V0 ∩ V1) ≤ 1.
  * If V0 ∩ V1 ≠ 0, it is an A-invariant line in V0: case (L).
  * Otherwise V = V0 ⊕ V1. If A is reducible on V0, there is a line in V0: case (L).
  * Otherwise:
    * K|_{V1} ≅ M11. Its normalizer in GL(V1) is K|_{V1} × ⟨-1⟩, since M11 has no outer
      automorphisms and M_a is absolutely irreducible.
    * So A ≤ GL(V0) × (K|_{V1} × ⟨-1⟩) and A ⊇ K. Hence A = K × Q with
      Q = A ∩ (GL(V0) × ⟨-1⟩) ≅ A/K.
    * This is (M). □

**A/K is a 2-group here.** E is normal in S. For A = Aut_F(E) in a saturated F, every α in N_A(T)
extends to S by the extension axiom (N_α = S). So N_A(T) is the restriction of the stabilizer of E
in Aut_F(S), and |N_A(T)|_{3'} divides |Aut(S)|_{3'} = 2^9. By the Frattini argument,
A/K ≅ N_A(T)/N_K(T), which is a quotient of the 2-group N_A(T)/T.

## Enumeration: `scripts/e7gen.g`

**(L)**

* Duality: A leaves a line ℓ ⊆ C_V(T) invariant if and only if A* = {(a^-1)^tr} leaves the
  hyperplane ℓ^⊥ of V* invariant. That hyperplane contains [V*, T*] = C_V(T)^⊥.
* The image of A on V/ℓ has a kernel of order at most 2. The kernel meets the unipotent radical in
  a normal 3-subgroup of A, which is trivial.
* So that image has Sylow subgroup T|_{V/ℓ} ≅ 3^2, has a strongly 3-embedded subgroup, and is not
  3-soluble. It is therefore a candidate of the GL_6(3) table, with the A6 correction of
  `../gl_a6/README.md`.
* This is the situation of `scripts/e7r4.g` (`../p9_89815/notes.md`), applied to T* on V*.
  FS39_E7GenHypMatrices is that method for a [V, T] of any dimension:
  * the hyperplanes containing [V, T], up to orbits of a subgroup of N(T);
  * the Levi candidates, from the table candidates and the characters to GL_1(3);
  * the lifts.
  FS39_E7GenLineMatrices applies it to T* and dualizes the result back.
* The general lift (c not in C_{V*}(T*), that is ℓ ⊆ [V, T]) uses one label per U-class of
  complements to U in U Tbar:
  * The label is the class in H^1(Tbar, U).
  * To compute it, the values v_i of the cocycle on the generators t_i of Tbar (row 7 of the
    element over t_i) are sifted modulo the coboundaries {(w (t_i - 1))_i : w ∈ GF(3)^6}.
  * Each complement class of U in U Abar is matched to the transversal conjugates of T by one
    lookup.
  * The conjugating element of U is obtained by solving w (t_i - 1) = v_i(TK) - v_i(T^a).
  * e7r4.g instead tries RepresentativeAction against every element of the transversal. That took
    about 19 s per Levi candidate for a transversal of 5832 in the hyperplane probe
    (`../borel_split/p9_131054/e7probe.out`).
  * The labels give the same lifts up to conjugation by C(T): two conjugating elements differ by
    an element of C_U(TK).

**(M)**

* The decompositions V = V0 ⊕ M' with T trivial on V0, and T|_{M'} of the type of a row of the
  GL_5(3) table (up to Aut(T)), are N(T)-conjugate. Take g with g^-1 T0 g = T, where
  T0 = diag(1_2, row matrices). Any two such g differ by an element of N(T).
* In each row with an M11 candidate, K0 is the perfect residuum of order 7920. The M11 subgroups
  of GL_5(3) containing T|_{M'} as a Sylow subgroup form one orbit of N(T|_{M'}) for each of the
  two classes, and only M_a matches dim C(T) = 2.
* Q runs over the classes of 2-subgroups of GL_2(3) × ⟨-1⟩ with irreducible projection to GL_2(3).
  These elements centralize K0 and T.

The candidates are complete up to N_{GL(V)}(T)-conjugacy, which is what the package needs, as for
e7r4.g.

## Validation

* `check89815.g` (`check89815.out`), on p9.89815, the e7r4.g case (lifts in one hyperplane orbit):
  * Check mode (FS39_E7GEN_LABELS = "check"): for each of the 115 complement classes of the general
    lift, the label lookup and the RepresentativeAction loop of e7r4.g gave the same transversal
    element.
  * Result: 225 candidates, as in `../p9_89815/e7cands_v2.out`. The hyperplanes give 44 table
    candidates with 193 Levi candidates, and 21 table candidates with 115 complement classes and
    32 lifts.
  * Without the check (labels only): the same counts, in 398 s. FS39_E7R4CandidateMatrices of
    e7r4.g also gives 225.
  * The multisets of [order, StructureDescription] are equal in both comparisons.
  * 193 of the 225 groups are equal to groups of e7r4.g: all those of the hyperplane with c in
    C_V(T). The other 32 lifts differ by the choice of the conjugating element in U.
    `check89815b.g` checks that each of them is conjugate under C_GL(V)(T) to a lift of e7r4.g.
    Result (`check89815b.out`): |C_GL(V)(T)| = 944784; 32 lifts of each method are not equal to a
    lift of the other; each of the 32 is conjugate under C_GL(V)(T) to one of e7r4.g, and the 32
    matches are distinct.
* `cands.g` (`cands.out`), p9.131054: the candidates, the cache `cands_cache.g`, and two checks on
  every candidate:
  * it has an invariant line in C_E(T), or it is M11 × Q;
  * rereading the cache gives the same generators.

## Runs

* The cache `cands_cache.g` and its sha256 (`cands_cache.sha`) are read by
  `../borel_split/p9_131054/e7hook.g`. The parts e1-e8 are started by `launch_e.sh`.
* Every part and the final run must read the same cache.
* The earlier part checkpoints (w1-w3, C's 1-38) are not used.

## Speed-up of the lift and the restart of `cands.g` (25 December 2026)

* The first run of `cands.g` started at 16:29:39 UTC. On the second hyperplane of V* it took
  about 12 s of CPU for each of the 1631 Levi candidates.
* A profile of five Levi candidates (orders 2880 to 23040) showed that most of the time went into
  `ClosureGroup( U, Group( Ag ) )`: 1.5-3 s for order 2880 and 14 s for order 23040. The
  complement classes took 0.4-1 s.
* Change in `scripts/e7gen.g` (17:22 UTC):
  * U Abar is now made from its generators, with its order |U| |Abar| set.
  * Abar is block diagonal, so it meets U trivially and normalizes it. The code checks this for
    every Levi candidate.
  * The time per Levi candidate fell to about 1-1.5 s, with the same number of complement
    classes for the five candidates profiled.
* The first run was stopped at 17:22:23 UTC, after 517 of the 1631 Levi candidates. Its output is
  kept as `cands_try1.out`.
* `cands.g` was started again at 17:22:26 UTC with the changed code (`cands.out`).
* **Check:** for every Levi candidate, the number of complement classes and the number of lifts
  containing T must be the same in both runs, over the 517 of the first run.
  * The two runs give the same numbers for the first 127 of the 1631 Levi candidates (checked at
    17:26 UTC; 285 classes and 78 lifts in both).
  * Checked at 17:33 UTC: the same numbers for all 517 Levi candidates of the first run (937
    complement classes and 212 lifts containing T in both).
* `check89815c.g` (`check89815c.out`) repeats `check89815b.g` with the changed code. Result: the same
  as before. |C_GL(V)(T)| = 944784; 32 of the label lift's candidates are not equal to one of
  `e7r4.g`; each of them is conjugate under C(T) to one of those 32 of `e7r4.g`, and to distinct ones.
  The pairing differs from that of `check89815b.out`, since the order of the candidates is not
  fixed.

## The candidates of p9.131054 (`cands.out`, 25 December 2026)

* The run ended at 17:51 UTC (1709 s for the candidates). All 1631 Levi candidates of the second
  orbit of hyperplanes were done; the first 517 agree with `cands_try1.out` (937 complement classes
  and 212 lifts containing T in both).
* Line case, by the orbits [2, 2, 36] of N(T) on the 40 hyperplanes of V* containing [V*, T]:
  * first orbit: c not in C_V(T), 0 table candidates;
  * second orbit: c not in C_V(T), 238 table candidates, 2367 complement classes, 368 lifts
    containing T;
  * third orbit: c in C_V(T), 21 table candidates, 83 lifts.
* M11 case: one row of the GL_5(3) table with M11 subgroups, and 18 2-subgroups Q (orders 4 to 32).
* **467 candidates** (raw 469). By order:
  * 360·2^a for a = 0..6: 5, 47, 111, 119, 104, 43, 4;
  * 7920·2^b for b = 0..5: 1, 7, 9, 9, 7, 1.
* Reading the cache back gives 467 candidates with the same generators.
* 449 candidates leave a line in C_E(T) invariant, and 18 are M11 x Q without such a line.
* The cache is `cands_cache.g` (404122 bytes); `cands_cache.sha` holds its sha256 (d1a5cba5bef11acd...).
* `filter_cache.g` is not used. All orders are 360·2^a or 7920·2^b, so the filter would remove few
  candidates, if any, and the Borel loop gets the full list.
* Part e1 of the Borel loop started at 17:52:08 UTC
  (`validation/borel_split/p9_131054/launch_e.sh e1`, -o 6g).

