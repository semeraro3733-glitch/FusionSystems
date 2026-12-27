# Order 7^6: the computation

The classification of the saturated fusion systems F with O_7(F) = 1 and
O^7(F) = F on the 860 groups of order 7^6, computed with the GAP package
FusionSystems (`../../gap/pkg/FusionSystems`, version 1.2.0) in the same way as
the classification for the order 3^8 (`../order38`): a cheap reduction over
all groups (Stage 1a), tests with the automorphism groups (Stage 1b) and the
enumeration of Parker and Semeraro (Stage 2), with look-up tables for the
automizers of elementary abelian essential subgroups.  The scripts of
`../order38/scripts` were made independent of the prime; the package was
changed where the prime 7 needed it and to make it faster (see "Changes to
the package").

## Result

**Six of the 860 groups of order 7^6 carry a saturated fusion system F
with O_7(F) = 1 and O^7(F) = F, and there are 273 such systems up to
isomorphism.**

| SmallGroup(7^6, . ) | S | systems | \|Out_F(S)\| (number of systems) |
|-----|---|---------|----------------------------------|
| 262 | 7^{1+2}_+ x 7^{1+2}_+ | 142 | 144, 216, 288 (4), 324, 432 (7), 576 (8), 648 (5), 864 (17), 1152 (9), 1296 (13), 1728 (17), 2304 (8), 2592 (15), 3456 (11), 4608 (5), 5184 (10), 6912 (3), 9216 (3), 10368 (3), 18432 |
| 302 | UT_3(49), a Sylow 7-subgroup of PSL_3(49) | 10 | 768, 1536 (3), 2304, 3072, 4608 (3), 9216 |
| 773 | a Sylow 7-subgroup of PSL_4(7) | 5 | 108, 216 (3), 432 |
| 780 | a Sylow 7-subgroup of PSU_4(7) | 8 | 72, 144 (3), 288 (3), 576 |
| 794 | 7^5 : 7 of maximal class, a Sylow 7-subgroup of PSL_7(q), 7 \|\| q - 1 | 79 | 6 (27), 12 (21), 18 (17), 36 (14) |
| 807 | a Sylow 7-subgroup of G_2(7) | 29 | 6 (13), 12 (6), 18 (2), 36 (8) |

124 of the 273 systems are realizable and 149 are exotic.  The computation is complete (November 2026).

| you are looking for | where it is |
|---|---|
| the theorem, the tables of the fusion systems, the exoticity proofs | `../../writing/addendum` |
| the fusion systems as GAP objects | `../../results/7_6` |
| one line per fusion system | `RESULTS.md` |

All systems are listed in `RESULTS.md` (Out_F(S) and, for each F-class of
essential subgroups E, its type, the number of S-classes and Out_F(E)); the
generators of all automizers are in `data/systems/<id>.g`.

Summary of the stages: 732 groups are rejected by Stage 1a, 17 by Stage 1b,
and Stage 2 finds no system on 105 of the 111 remaining groups
(`data/stage1a.txt`, `data/stage1b.txt`, `data/stage2.txt`).  In no run of
Stage 2 was the enumeration of automizer candidates incomplete, and no
candidate system passed the first stage of the saturation test and failed
the complete test.

What is known about the systems (see "Verification" for the checks made
here; a classification of the exotic systems is not part of this
computation):

* **302** (UT_3(49), a Sylow 7-subgroup of PSL_3(49)): the ten systems are
  those of the ten groups G with PSL_3(49) <= G <= Aut(PSL_3(49)), one for
  each class of subgroups of Out(PSL_3(49)) = D_12.  The essential
  subgroups are the two elementary abelian subgroups of order 7^4, with
  O^{7'}(Out_F(E)) = SL_2(49); they are fused exactly when G contains a
  graph automorphism.
* **773** (a Sylow 7-subgroup of PSL_4(7)): the five systems are those of
  the groups G with PSL_4(7) <= G <= Aut(PSL_4(7)) = PSL_4(7).2^2.
* **780** (a Sylow 7-subgroup of PSU_4(7)): the eight systems are those of
  the groups G with PSU_4(7) <= G <= Aut(PSU_4(7)) = PSU_4(7).D_8.
* **807** (a Sylow 7-subgroup of G_2(7)): the 29 systems of Parker and
  Semeraro [PS] (same signatures as their list): G_2(7) (no. 25 of
  `RESULTS.md`), the Monster (no. 22) and 27 exotic systems.
* **794**: S = A : 7 is of maximal class with A elementary abelian of order
  7^5 (a Sylow 7-subgroup of PSL_7(q) for 7 || q - 1).  The essential
  subgroups are A (in 54 of the 79 systems; O^{7'}(Aut_F(A)) is A_7 on its
  5-dimensional module in 27 of them and L_2(7) on the 5-dimensional
  module L(4) in the other 27) and subgroups of order 7^2 or 7^{1+2}_+ not
  contained in A, with O^{7'}(Out_F(E)) = SL_2(7).  Realizability (settled for the addendum, `../../writing/addendum`): the
  Sylow 7-subgroup of PSL_7(8) is this group, and for every u in S \ A the
  preimage of <u, Z(S)> in SL_7(8) is extraspecial (`scripts/psl78_sylow.g`,
  `data/psl78_sylow.txt`), so all seven S-classes of subgroups V = <u>Z(S)
  are essential in PSL_7(8) (class C_6 normalizers 7^2:SL_2(7)).  Hence the
  fusion systems of PSL_7(8).k, k = 1, 2, 3, 6, are nos. 2, 29, 50, 69 of
  `RESULTS.md` (Aut_F(A) = C_k x S_7 and all seven V-classes essential; the
  earlier guess nos. 25, 42, 57, 73, with a single V-class, was wrong).  The
  strongly closed subgroups of all 79 systems (`scripts/strongly_closed_794.g`,
  `data/strongly_closed_794.txt`) are 1 and S, except in nos. 27, 47, 62, 78
  (a non-abelian maximal subgroup of S as well); with the simple groups with
  such Sylow 7-subgroups this shows that the other 75 systems are exotic.
* **262** (7^{1+2}_+ x 7^{1+2}_+ = S_1 x S_2): every essential subgroup is of
  the form E x S_2 or S_1 x E with E of order 7^2 (isomorphic to
  7^2 x 7^{1+2}_+), and O^{7'}(Out_F(E x S_2)) = SL_2(7).  The 13 systems
  on 7^{1+2}_+ with O_7 = 1 and O^7 = F (Ruiz and Viruel: those of L_3(7),
  L_3(7):2, L_3(7):3, L_3(7):S_3, He, He:2, O'N, O'N:2, Fi_24', Fi_24 and
  three exotic systems) have 91 products F_i x F_j, i <= j, which are
  saturated with O_7 = 1 and O^7 = F and must therefore occur in the list:
  for every signature the list contains at least as many systems as there
  are products with it (98 of the 142 systems have the signature of a
  product).  The factors of a product are determined by it up to their
  order (the essential subgroups fall into two families, two of them
  being in the same family iff their intersection is not abelian; the
  subgroups [P, O^{7'}(Aut_F(P))] of one family generate S_1 x Z(S_2), and
  F_1 is the system induced on its quotient by Z(S_2)), so 91 of the 142
  systems are products and 51 are not; among the latter are systems in
  which Aut_F(S) interchanges S_1 and S_2 (for example no. 142 with
  |Out_F(S)| = 18432 = 2 * 96^2).  A product of the systems of G_1 and G_2
  is the system of G_1 x G_2, which covers 55 of the 91 products; which of
  the other systems on this group are exotic was not determined.

## Method

Notation: S a group of order 7^6, F a saturated fusion system on S with
O_7(F) = 1 and O^7(F) = F; for an essential subgroup E, T = Out_S(E) =
N_S(E)/E.

**Possible essential subgroups.**  T is a Sylow 7-subgroup of a group with a
strongly 7-embedded subgroup, and Out_F(E) acts faithfully on E/Phi(E), a
group of order at least |T|^2.  For |S| = 7^6 this leaves two cases:

* T cyclic of order 7.  Then K = O^{7'}(Out_F(E)) = <T^K> is a
  "t-closure" (t a generator of T): t in K = <t^K>, |K|_7 = 7.  The closures
  of GL_n(7), n <= 5, were computed (tables below): each closure other than
  T is one of SL_2(7), L_2(7), 2.A_7 (n >= 4), A_7 (n = 5), acting as
  expected (V restricted to K is a sum of the simple modules L(d-1) of
  SL_2(7), d the Jordan block sizes of t, or involves the 4-dimensional
  module of 2.A_7 or the 5-dimensional module of A_7).
* T elementary abelian of order 7^2 and E elementary abelian of order 7^4.
  Then O^{7'}(Out_F(E)) is SL_2(49) on its natural module or
  L_2(49) = Omega_4^-(7) on the orthogonal module (the only other group
  with a strongly 7-embedded subgroup and Sylow 7-subgroup 7^2, the
  alternating group A_14, is not involved in GL_4(7): 11 does not divide
  |GL_4(7)|).

**Stage 1a** (`scripts/reduce.g`, all 860 groups, 31 minutes of CPU time):
S is rejected if

* (R1) |S : Z(S)| <= 7^2 (42 groups; see the remark below),
* (R2) no subgroup passes the tests for an essential subgroup (449 groups):
  the candidates are the centralizers C_S(xA/A) of Gautam's theorem; the
  tests are those of `../order38` (S-centric, type of T, |E/Phi(E)| >= |T|^2,
  no element of N_S(E) - E centralising all factors of a chain of
  characteristic subgroups of E, Aut_S(E) meets O_7(Aut(E)) in Inn(E),
  Aut(E) insoluble if T is not cyclic, and for elementary abelian E the
  class of T in GL(E) must have a row with candidates in the tables),
* (R3) a non-trivial characteristic subgroup of S lies in all candidates
  (182 groups by subgroups characteristic by construction, 59 more with the
  automorphism group).

128 groups survive.

**Stage 1b** (`scripts/stage1b.g`, 25 minutes): with Aut(S) (autpgrp; for
SmallGroup(7^6,302) = UT_3(49), where autpgrp needs more than 5 GB, the
automorphism group 7^8 : GammaL_2(49) is written down from the structure of
the group, `scripts/aut_heisenberg.g`): 13 groups have Aut(S) a 7-group, for
2 groups a characteristic subgroup lies in all proto-essential subgroups
(the candidate list closed under Aut(S) and the automorphism groups of
proto-essential overgroups, Gautam's Algorithm 3.9), for 2 groups the
proto-essential subgroups and [S, O^7(Aut(S))] do not generate S.
111 groups survive.

**Stage 2** (`scripts/stage2.g`): `FS_AllFusionSystemsSetup` and
`FS_FusionSystemsForBorel` of the package with the candidates of Stage 1a
as proto-essential candidates and with the automizer candidates from the
tables (elementary abelian P) or from the closures of Out(P) (other P with
|Out_S(P)| = 7; `scripts/closures_nonabelian.g`: the closures of
Out(P)/O_7(Out(P)) are of the form <x, x^g>, g running through double coset
representatives of N(<x>), because every closure in dimension <= 4 is
generated by t and one conjugate, which is checked for the tables; they are
lifted through O_7(Out(P)) by the package).  Each group is run in its own
process with a checkpoint after every Borel subgroup; the systems are
written to `data/systems/<id>.g` in a form from which they can be rebuilt
(`FS76_SystemFromData`).

**Remark on (R1).**  For p odd, |S : Z(S)| = p^2 and |S| >= p^4 every
saturated fusion system F on S has O_p(F) <> 1 (the extraspecial groups of
order p^3 show that the condition on the order is needed; the scripts apply
(R1) only for |S| >= p^4, which matters for the validation runs).  Sketch:
the proper F-centric subgroups are among the p + 1 abelian maximal
subgroups A > Z = Z(S).  Let A be essential, V = Omega_1(A), T = Aut_S(A) =
<t>.  Aut_F(A) acts faithfully on V and t is a transvection on V with
[V,t] = S' and C_V(t) = Omega_1(Z).  For a conjugate t' of t with
<t'> <> <t> the group H = <t,t'> is SL_2(p) on the plane U = [V,H], and
V = U + W with W = C_V(H) a complement of S' in Omega_1(Z).  The central
involution of H normalises T, so it is the restriction of some beta in
Aut_F(S), which inverts S' and centralises W.  If beta' arises in the same
way from another choice (of A, t') then beta beta' acts trivially on S' and
on Omega_1(Z)/S', so it has p-power order on Omega_1(Z); as Aut_F(S) acts
on Omega_1(Z) as a p'-group, beta = beta' there and W' = W.  Hence W is
centralised by O^{p'}(Aut_F(A)) for every essential A and invariant under
Aut_F(S), so W is normal in F; W <> 1 if Omega_1(Z) has order at least p^2.
If Z is cyclic of order at least p^2 then S' = Omega_1(Z) = Omega_1(A^p) is
characteristic in every essential A and in S.

## The look-up tables

`data/gl<n>_c7_table.g` (n = 2, ..., 5): for every Jordan type of a
unipotent element t of GL_n(7) the t-closures K <> <t> up to conjugacy under
C(t), with generators.  For n <= 4 they were computed with
`scripts/closure_tables.g` (the recursive Aschbacher analysis of
`../order38/scripts/cyclic_closures.g` in the permutation representation on
the non-zero vectors).  For GL_5(7) (degree 16806) that program ran out of
memory (3.5 GB) after more than an hour in the first Jordan type; the rows
were computed with `scripts/closure_tables_matrix.g`, which treats the
closures inside the parabolic subgroups by linear algebra (the complements
of the unipotent radical from a presentation of the Levi closure, the
classes of t in H^1(<tbar>, U), conjugacy under C(t) by module isomorphism;
see the header of the script): all six rows in 80 seconds.  The matrix
method reproduces the tables for n = 3 and n = 4.

`data/gl4_7x7_table.g`: the candidates for T = 7^2 in GL_4(7)
(`scripts/noncyclic_tables.g`).

`scripts/check_tables.g` checks every closure of the tables (contains t,
|K|_7 = 7, generated by the conjugates of t, generated by t and one
conjugate) and compares the tables with the expected list (quasisimple
groups acting as described above): 16 closures, all checks passed
(`logs/check_tables.txt`).

| n | Jordan type of t | closures K <> <t> |
|---|------------------|-------------------|
| 2 | (2) | SL_2(7) |
| 3 | (2,1) | SL_2(7) |
| 3 | (3) | L_2(7) |
| 4 | (2,1,1), (2,2) | SL_2(7) |
| 4 | (3,1) | L_2(7) |
| 4 | (4) | SL_2(7), 2.A_7 |
| 5 | (2,1,1,1), (2,2,1), (3,2) | SL_2(7) |
| 5 | (3,1,1) | L_2(7) |
| 5 | (4,1) | SL_2(7), 2.A_7 |
| 5 | (5) | L_2(7), A_7 |

## Verification

**Smaller orders against the lists of Parker and Semeraro.**  The whole
pipeline (the same scripts with `P=7 N=3,4,5`, `scripts/run_pipeline.sh`,
results in `validation/7_3`, `7_4`, `7_5`) was run on the groups of order
7^3, 7^4 and 7^5 and compared with the fusion systems stored in the
repository of Parker (github.com/chris1961parker/fusion-systems, files
`AllFusionSystemsFound/All7to3`, `All7to4`, `All7to5`, `Grazian Fuison
System on 7 to 5`, `All G27 fusion systems`; MAGMA input, converted by
`scripts/ps_to_gap.py` and read by `scripts/ps_reference.g`, which decodes
MAGMA's compact presentations; the decoded presentations are consistent and
identify the groups).  For every reference system the group is identified
in the library and the signature [ |Out_F(S)|, [ |E|, |Out_F(E)| ] for the
stored essential subgroups ] is computed from the stored automorphisms
(`scripts/compare_ps.g`):

| order | groups with systems (library numbers) | systems | reference | signatures |
|-------|----------------------------------------|---------|-----------|------------|
| 7^3 | 3 (7^{1+2}_+) | 13 | 13 (Ruiz-Viruel) | equal |
| 7^4 | 7 | 8 | 8 | equal |
| 7^5 | 32, 37 | 10, 1 | 10, 1 | equal |
| 7^6 | 807 (Sylow 7-subgroup of G_2(7)) | 29 | 29 | equal (reduced) |

The four presentations in the file for 7^5 with 1, 2, 6, 2 systems and the
presentation of Grazian's system are presentations of the groups 37, 32, 32,
32 and 37; the system on the group 37 in `All7to5` and Grazian's system are
isomorphic (`IsomorphismFusionSystems`), so the file contains 11 systems,
10 on the group 32 and Grazian's exotic system on the group 37, as the
pipeline finds.  For the Sylow 7-subgroup of G_2(7) the automorphisms of
the essential subgroups of order 7^5 are stored with respect to pc
generators chosen by MAGMA, which could not be reconstructed, so there the
signatures are compared with |Out_F(E)| replaced by 0 for the essential
subgroups which are not elementary abelian ("reduced").

**Known groups.**  `scripts/reference_check.g` constructs the fusion systems
of PSL_4(7), PGL_4(7), PSL_3(49), PGL_3(49), PSU_4(7), PGU_4(7) and G_2(7)
from the groups (Borel subgroup and minimal parabolic subgroups as
stabilizers of flags, root elements for G_2(7)), identifies the library
number of the Sylow subgroup by invariants (`scripts/known_groups.g`:
262 = 7^{1+2}_+ x 7^{1+2}_+, 302 = Syl_7(PSL_3(49)) = UT_3(49),
773 = Syl_7(PSL_4(7)), 780 = Syl_7(PSU_4(7)), 794 = Syl_7(PSL_7(q)) for
7 || q - 1, 807 = Syl_7(G_2(7))), checks that the system is saturated with
O_7(F) = 1 and O^7(F) = F, and that exactly one system of the Stage 2 list
of the group has its signature (for PGU_4(7), where three systems of the
list have the same orders, its signature and its group Out_F(S)):
all seven are found exactly once (`validation/7_6/reference_check.txt`).

**The almost simple groups over PSL_3(49), PSL_4(7), PSU_4(7).**  For
L = PSL_3(49), PSL_4(7), PSU_4(7) the group Out(L) is D_12, 2^2, D_8 with
10, 5, 8 classes of subgroups, and the lists of the groups 302, 773, 780
have 10, 5, 8 systems.  Each group G with L <= G <= Aut(L) gives a
saturated system with O_7 = 1 and O^7 = F, which must occur in the list.
`scripts/identify_302.g` computes the groups Out_{F_S(G)}(S) = N_G(S)/S as
extensions of the torus by field and graph automorphisms and compares
invariants of them (order, abelian invariants, centre, class orders, and
for PSL_3(49) the numbers of elements with a centralizer of order 1, 7, 49
in Z(S), which separates the graph from the graph-field automorphism) with
those of the groups Out_F(S) of the systems of the list, computed from
the stored generators.  In each of the three cases the invariants of the
groups G are pairwise different and agree with those of the list, so the
groups G give pairwise non-isomorphic systems, and every system of the
three lists is realised by exactly one of them
(`validation/7_6/identify_302.txt`, `identify_773_780.txt`).

**The classification for 3^8 with the complete saturation test.**
`scripts/recheck_38.sh` runs Stage 2 of `../order38` (its scripts, tables and
Stage 1 data, unchanged) with the package version 1.2.0 on the 16 groups of
order 3^8 which carry fusion systems, and `scripts/recheck_38_compare.py`
compares the result with `../order38/data/stage2.txt`: 305 of 305 systems,
with the same descriptions (up to the names GAP gives to two of the groups
Out_F(E), which depend on the generators), and no candidate system which
passes the first stage of the saturation test and fails the complete test
(`validation/3_8_recheck/comparison.txt`).  The 16 runs took 94 minutes of
CPU time; the runs of `../order38` took 572 minutes with the weaker test.

**Products.**  The 91 products of the 13 systems on 7^{1+2}_+ must occur in
the list of SmallGroup(7^6,262).  Their signatures follow from those of the
factors (Out(E x S_2) = Out_{F_1}(E) x Out_{F_2}(S_2));
`scripts/product_check.g` checks that for every signature the list contains
at least as many systems as there are products
(`validation/7_6/product_check.txt`), and constructs the products as fusion
systems on SmallGroup(7^6,262), tests that they are saturated with O_7 = 1
and O^7 = F and compares their signatures with the formula
(`validation/7_6/product_signatures.g`): all 91 products pass.

**Two runs for SmallGroup(7^6,262).**  A first run for this group (one
process, the package before the last changes, another list of
representatives of the Borel subgroups) was stopped after 905 of its 1193
Borel subgroups, when it had treated all those of order at most 648.  Its
39 systems all occur in the final list, and the 27 systems with
|Out_F(S)| <= 648 of the two runs have the same signatures.

**The final version of the package.**  The package was changed while the
classification was running (see below), and the groups were treated with
different intermediate versions.  With the final version Stage 2 was run
again on the groups 302, 773, 780, 794, 807 of order 7^6 and 32, 37 of
order 7^5: the same numbers of systems with the same signatures
(`validation/7_6/rerun_final_code.txt`, `validation/7_5/rerun_final_code.txt`,
`scripts/compare_stage2_runs.py`); the groups 65 and 262 were treated
with the final version (65 before the last change, which concerns only
the description of the systems found).  Stage 2 for the 16 groups of order
3^8 was also run once more with the final version: again the 305 systems,
in 61 minutes (`validation/3_8_recheck_final/comparison.txt`).

**Other checks.**

* The package test suite (`../../gap/pkg/FusionSystems/tst`, 0 failures), and
  `AllFusionSystems` without tables and without Stage 1 on all groups of
  order 3^4 (15 systems), 3^5 (16), 7^3 (13) and 7^4 (8)
  (`scripts/small_orders.g`, `logs/regress/`), the numbers of [PS].
* The tables: `scripts/check_tables.g` (above); the matrix method for the
  closures reproduces the tables of GL_3(7) and GL_4(7) computed with the
  permutation method (`logs/gl4_c7_matrix_check.log`).
* The decoded reference data: for all stored subgroups whose stored
  generators form a pc sequence the stored maps are automorphisms.
* No candidate system passed the first stage of the saturation test and
  failed the complete test (see "Changes to the package") in any run.

## Changes to the package (version 1.2.0) and to the pipeline

The details are in `../../gap/pkg/FusionSystems/CHANGES.md`.

**Corrections.**

* *Saturation test.*  The test of the earlier versions examined, inside
  every essential subgroup E, only the S-centric subgroups U with U/Z(E)
  invariant under the generators of Aut_F(E), not all S-centric subgroups
  of E as the criterion requires (for PSL_4(3): 7 of 52 classes); a
  positive answer was only a necessary condition.  The test now has this
  as a first stage and then runs over all classes.  In the runs for the
  orders 3^4, 3^5, 7^3, 7^4, 7^5, 7^6 (and in the unfinished rerun for 3^6,
  477 of 504 groups) no candidate system passed the first stage and failed
  the second.  The classification for 3^8 had been computed with the old
  test (its list could only have been too long, not too short), so Stage 2
  of `../order38` was run again with the complete test on its 16 groups
  with fusion systems: the same 305 systems, none rejected by the second
  stage (see "Verification").
* `FS_IsStronglypSylow` did not finish for p = 7 (it constructed a Sylow
  subgroup of SU_3(49)); the groups are now recognised by invariants.
* The descriptions of the subgroups used `IdGroup`, which is not available
  for the orders 7^5 and 7^6.
* (R1) is applied only for |S| >= p^4 (see the remark above).

**Faster procedures** (timings on the machine of this computation, one
core):

| step | before | now |
|------|--------|-----|
| characteristic subgroup test (`FS_CharacteristicSubgroupTest`), SmallGroup(7^6,66) | 208 s | 0.1 s |
| closures of GL_5(7), all Jordan types | > 70 min, then out of memory (3.5 GB) | 80 s (`closure_tables_matrix.g`) |
| Aut(S) for S = UT_3(49) | autpgrp: more than 5 GB | 29 s (`aut_heisenberg.g`) |
| Borel compatible automizer candidates per Borel subgroup, SmallGroup(7^6,68) | 0.5 s | 65 ms (`FS_MaxenoughClosureCandidates`) |
| setup of Stage 2 (classes of 7'-subgroups of Aut(S) and their lifts), SmallGroup(7^6,66), 2466 classes | did not finish in an hour | 105 s |
| closures of Out(P) for |P| = 7^5, Out(P)/O_7 = GL_2(7) x GL_2(7) or CSp_4(7) | did not finish | 6 s, 5 min (`closures_nonabelian.g`) |
| saturation test of one candidate system on 7^{1+2}_+ x 7^{1+2}_+ (complete test) | 77 s | 4 - 8 s |
| Stage 2 for one Borel subgroup of UT_3(49) (one system) | 75 - 160 s | 27 - 50 s |
| Stage 2 of `../order38` for the 16 groups of order 3^8 with fusion systems | 572 min (weaker saturation test) | 61 min (complete test; 94 min before the last changes) |
| Stage 2 for SmallGroup(7^6,773), 780, 794, 807 (version at the first run / final version) | 814, 403, 232, 667 s | 345, 236, 179, 465 s |
| `AllFusionSystems` on all groups of order 3^5 (`run_regression.sh 243`) | 102 s | 75 s |

**The saturation test** was the bottleneck for 7^{1+2}_+ x 7^{1+2}_+
and UT_3(49).  For a fully normalized F-centric subgroup P and every V
with P < V <= N_S(P) the test compares the restrictions of
N_{Aut_F(V)}(P) with N_{Aut_F(P)}(Aut_V(P)).  The package computed Aut(V)
for each such V, P and candidate system again (64 of 77 seconds).  Now

* V runs through representatives of the N_S(P)-classes, and Aut_F(V) is
  formed in the representative of the S-class of V in the registry (with
  P replaced by a conjugate), so that Aut(V) is computed once per S-class
  for all candidate systems on S;
* if Phi(V) <= P, the stabilizer of P in Aut_F(V) is computed as the
  stabilizer of the subspace P/Phi(V) of V/Phi(V);
* the test whether P is F-radical does not compute O_7(Aut_F(P)) in a
  permutation model of Aut(P) (degree 2400 for P = 7^4): Aut_S(P) is a
  Sylow 7-subgroup of A = Aut_F(P), so O_7(A) is the image of the
  elements of N_S(P) which act trivially on all composition factors of
  the A-module P/Phi(P) (`FS_PCoreOrderOfAutomizer`).  Both ways were
  compared on all classes of the systems of the orders 7^3, 7^4, 7^5.

After these changes most of the time for a system found on
7^{1+2}_+ x 7^{1+2}_+ (about 95 seconds) went into its description: the
test that each stored essential subgroup E is essential and the structure
of Out_F(E) both formed the quotient of Aut_F(E) by Inn(E) in a
permutation model of Aut(E).  Both now use the faithful action of Out_F(E)
on E/Phi(E) (`FS_IsGenuineEssentialNode`, `FS_FrattiniImage`; 55 s -> 2 s
for a system with three classes of essential subgroups).

Further changes: a registry of the S-classes of subgroups shared by all
candidate systems on S (keys from the canonical pcgs); Aut_F(S), its
complement and its normalizer are computed once per Borel subgroup;
N_A(T) = N_K(T) Q for the candidates A = K Q; a subgroup object which is the
whole group S uses the automorphism group of S instead of computing it
again; the caches of conjugates are bounded and the data of a treated Borel
subgroup is released (two groups with 2466 Borel subgroups exceeded 3 GB
before).

**The Borel subgroups** (the classes of 7'-subgroups K of Aut(S), for
Aut_F(S) = Inn(S) K) became the bottleneck for the groups with a large
group Q = Aut(S)/O_7(Aut(S)): GL_2(7) wr C_2 for 7^{1+2}_+ x 7^{1+2}_+
(10 514 classes of 7'-subgroups), GL_2(7) x C_6 x C_6 for SmallGroup(7^6,65)
(14 436 classes), GammaL_2(49) for UT_3(49), where in addition the model
of Aut(S) has degree 117 600.

* Q is formed through the action on S/Phi(S) and represented on few
  orbits (`FS_AutModuloPCore`, `FS_SmallerOrbitAction`).
* For |Q| > 20 000 the classes are found from above
  (`FS_PPrimeCovers`, `FS_PPrimeSubgroupClasses`): 7'-subgroups Y_j such
  that every 7'-subgroup of Q is conjugate to a subgroup of some Y_j (the
  preimages of such subgroups of Q/R for a normal 7'-subgroup R; Hall
  subgroups of soluble groups; maximal subgroups otherwise), and the
  classes of subgroups of the Y_j fused under Q.  A representative inside
  Y_j is lifted to Aut(S) by the inverse of the restriction of Aut(S) -> Q
  to a complement of O_7(Aut(S)) over Y_j, without a search.  (The
  lattice of the 7'-subgroups by cyclic extension, used before, did not
  finish in half an hour for GL_2(7) wr C_2.)  The result was compared
  with the subgroup lattices of smaller groups and with the earlier method
  (2466 classes for SmallGroup(7^6,66)).
* Only the classes which can be the image of Out_F(S) are lifted
  (`scripts/stage2.g`, options `DIV` and `FILTER` of
  `scripts/run_stage2.sh`; the hypotheses are checked by the script):
  - if every proto-essential subgroup is normal in S, |Out_F(S)| is a
    multiple of the greatest common divisor of the 7'-parts of |N_K(T)|
    over the automizer candidates K (`FS76_OutFSDivisor`);
  - the image of Out_F(S) contains an extension beta of an element x of
    order prime to 7 of N_K(T), K = O^{7'}(Aut_F(E)), for an essential
    subgroup E of maximal order (and for two essential subgroups if all
    proto-essential subgroups are normal in S); beta stabilises
    E Phi(S)/Phi(S) and its characteristic polynomials there and on the
    quotient are those of x (`FS76_BorelFilterTwoEssentials`, where the
    argument is written out).  This leaves 1193 of the 9999 classes of
    order divisible by 6 for 7^{1+2}_+ x 7^{1+2}_+ and 10 classes for
    UT_3(49).  The filter was tested on 7^{1+2}_+ in all its variants (8,
    11 or 33 of the 50 classes of 7'-subgroups of GL_2(7), always the 13
    systems).
* The subgroups of the model of Aut(S) are formed only when a Borel
  subgroup is treated (`FS_Options.lazyBorels`, `LAZY=true`).
* For SmallGroup(7^6,65) the 7'-subgroups Y_j have very many classes of
  subgroups which fuse in Q, and the fusion did not finish in 50 minutes.
  There the classes are taken from the lattice of all subgroups of Q
  (6 minutes) and conjugated into the Y_j, which is read off the actions of
  Q on the cosets of the Y_j (`FS_PPrimeSubgroupClassesByLattice`,
  `BOREL=latticecover`).
* The enumeration of the classes is not reproducible from one GAP session
  to the next (the representatives differ), so a checkpoint of an
  interrupted run was useless for these groups.  With `PERSIST=true` the
  classes are written to `logs/stage2_<id>_borels.g` as matrices on
  S/Phi(S) (`FS_Options.borelListFile`) and read from there by later runs;
  several processes can then share the list, each treating the Borel
  subgroups of one residue class (`PART="r m"`, `scripts/merge_parts.py`).
  This was tested on 7^{1+2}_+ (two parts, 13 systems as in a plain run)
  and used for SmallGroup(7^6,65).
* For a Borel subgroup with automizer candidates the package computed the
  normalizer of Aut_F(S) in Aut(S), which did not finish in 15 minutes in
  the model of degree 100 842 of SmallGroup(7^6,65).  Now the conditions
  O^7(F) = F and O_7(F) = 1 are first tested for all remaining candidates
  together, and in models of degree above 20 000 the normalizer (used only
  to exploit symmetry) is not computed.

## Files

* `RESULTS.md`        the list of all systems (generated by `scripts/summary.py`).
* `data/stage1a.txt`  Stage 1a: one line per group (`id;survive|reject;...`).
* `data/stage1b.txt`  Stage 1b for the 128 survivors.
* `data/stage2.txt`   Stage 2: `id;number of systems;ms;descriptions`.
* `data/systems/<id>.g`  the systems on SmallGroup(7^6,id): descriptions and
  generators (exponent vectors with respect to the pcgs of the library
  group; `FS76_LoadSystems( id )` in `scripts/reference_systems.g` rebuilds
  them as fusion systems of the package).
* `data/gl*_table.g`  the look-up tables.
* `data/addendum_data.txt`  the data for the tables of the groups of order 7^6
  in the addendum (`tables/`; `scripts/addendum_data.g`): the S-classes of the
  essential subgroups with respect to fixed names, the constructions of the
  systems on SmallGroup(7^6,262) from the systems on the factors, and the
  groups realizing the systems on 773 and 780.
* `logs/`             logs of all runs (`stage2_<id>.log`: per Borel subgroup;
  `stage2_<id>_borels.g`: the lists of Borel subgroups kept for the groups
  65 and 262; `logs/old`: interrupted runs).
* `validation/`       the runs for the orders 7^3, 7^4, 7^5, the reference
  data converted from Parker's repository (`validation/ps`), the comparisons
  and identifications (`validation/7_6`) and the reruns for the order 3^8.
* `scripts/`          the scripts:

| script | purpose |
|--------|---------|
| `common.g` | settings (prime, exponent, directories) |
| `reduce.g`, `run_stage1a.sh` | Stage 1a |
| `stage1b.g`, `run_stage1b.sh` | Stage 1b |
| `stage2.g`, `run_stage2.sh`, `run_stage2_all.sh`, `merge_parts.py`, `assemble_stage2.py`, `summary.py`, `result_table.py` | Stage 2 and the listing of the systems |
| `closure_tables.g`, `closure_tables_matrix.g`, `noncyclic_tables.g`, `check_tables.g`, `run_closure_tables.sh` | the look-up tables |
| `closures_nonabelian.g` | closures of Out(P) for P not elementary abelian |
| `aut_heisenberg.g` | Aut(UT_3(p^2)) |
| `known_groups.g`, `reference_check.g`, `reference_systems.g`, `identify_302.g`, `product_check.g` | Sylow subgroups and fusion systems of known groups, identifications |
| `ps_to_gap.py`, `ps_reference.g`, `compare_ps.g`, `parse_ps_data.py` | comparison with the data of Parker and Semeraro |
| `run_pipeline.sh`, `small_orders.g`, `run_regression.sh`, `compare_stage2_runs.py` | validation runs on other orders, comparison of two runs |
| `recheck_38.sh`, `recheck_38_compare.py` | Stage 2 of `../order38` with the present package |
| `addendum_data.g`, `addendum_tables.py` | the tables of the addendum (`tables/`): `gap -q -b -o 1g scripts/addendum_data.g -c 'FS76_AddendumData(); QUIT;'`, then `python3 -I scripts/addendum_tables.py` |

## Reproducing the computation

GAP 4.13 or later with the packages autpgrp, forms, recog and
ClassicalMaximals; the package FusionSystems is loaded from the repository
(`gap -l ";<repository>/gap"`).  In this directory:

    sh scripts/run_closure_tables.sh 7 2; sh scripts/run_closure_tables.sh 7 3; sh scripts/run_closure_tables.sh 7 4
    gap -q -b -l ";../../gap" scripts/noncyclic_tables.g -c 'FS76_MakeNoncyclicTable(); QUIT;'
    gap -q -b -l ";../../gap" scripts/closure_tables_matrix.g -c 'FS76_MakeClosureRows( 5 ); QUIT;'
    gap -q -b -l ";../../gap" scripts/check_tables.g -c 'FS76_CheckClosureTables(); QUIT;'
    sh scripts/run_stage1a.sh 4          # 4 processes
    sh scripts/run_stage1b.sh 4
    MEM=3g sh scripts/run_stage2_all.sh 3
    python3 scripts/assemble_stage2.py

Stage 2 is resumable (a finished group is skipped, an interrupted one
continues after the last Borel subgroup of its checkpoint; for the groups
with a permutation model of Aut(S) and many Borel subgroups this needs
`PERSIST=true`, see "The Borel subgroups").  The groups 66, 67, 152 need
`MEM=6g`.  The three groups with large Aut(S)/O_7(Aut(S)) were run as
follows (the last two in three processes each, about 1.5 hours):

    FILTER=true DIV=48 MEM=5g sh scripts/run_stage2.sh 302
    for r in 0 1 2; do FILTER=true DIV=6 PERSIST=true PART="$r 3" MEM=4g sh scripts/run_stage2.sh 262 & done; wait
    python3 scripts/merge_parts.py 262 3
    FILTER=true DIV=6 PERSIST=true MEM=4g sh scripts/run_stage2.sh 262
    for r in 0 1 2; do BOREL=latticecover FILTER=true LAZY=true PERSIST=true PART="$r 3" MEM=3g sh scripts/run_stage2.sh 65 & done; wait
    python3 scripts/merge_parts.py 65 3
    BOREL=latticecover FILTER=true LAZY=true PERSIST=true MEM=3g sh scripts/run_stage2.sh 65
    python3 scripts/assemble_stage2.py; python3 scripts/summary.py > RESULTS.md

The checks: `P=7 N=5 sh scripts/run_pipeline.sh 1` (and N=3, 4) and the
calls in the header of `scripts/compare_ps.g`;
`gap -q -b -o 5g -l ";../../gap" scripts/reference_check.g -c 'FS76_ReferenceCheck(); QUIT;'`;
`scripts/identify_302.g` (`FS76_Identify302()`, `FS76_Identify773_780()`);
`scripts/product_check.g` (`FS76_ProductSignatures()`,
`FS76_ProductCheckByFormula()`); `sh scripts/recheck_38.sh <ids>` and
`python3 scripts/recheck_38_compare.py` for the order 3^8;
`sh scripts/run_regression.sh <order>` for the small orders.
