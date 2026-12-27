# Order 5^7: the computation

The saturated fusion systems F with O_5(F) = 1 and O^5(F) = F on the 34 297
groups of order 5^7 = 78125 (SmallGroups library), computed with the GAP
package FusionSystems (`../../gap/pkg/FusionSystems`, version 1.2.1) and the
pipeline of the classification for the order 7^6 (`../order76`, whose
scripts do not depend on the prime): a cheap reduction over all groups
(Stage 1a), tests with the automorphism groups (Stage 1b) and the
enumeration of Parker and Semeraro (Stage 2), with look-up tables for the
automizers of the essential subgroups.

**Result.**  Exactly 9 of the 34 297 groups support such a fusion system,
with 147 systems up to isomorphism, 36 of them realizable and 111 exotic:
the seven groups of maximal class 1287 (5 systems), 1297, 1321, 1360,
1363, 1374, 1384 (1 each), 23224 = (5 wr 5) x 5 (29) and
32953 = 5^{1+2}_+ x SmallGroup(5^4,7) (107).  Of the 193 survivors of
Stage 1b, 181 were treated by Stage 2; the other twelve, direct products
with an elementary abelian factor, are decided by Proposition p:abfactor of
`../../archive/writing/addendum_v2/order57.tex`, whose computational
facts are checked by `scripts/abelian_factor.g`.  The computation is
complete (November 2026).

| you are looking for | where it is |
|---|---|
| the theorem, the tables of the fusion systems, the exoticity proofs | `../../writing/addendum` |
| the fusion systems as GAP objects | `../../results/5_7` |
| one line per fusion system | `RESULTS.md` |
| working notes | `NOTES.md` |

## State

<!-- progress:begin -->
```
Stage 1a, first pass: 34297 of 34297 groups (100.0%); survive 1129, errors 0
Stage 1a second pass + Stage 1b: 1129 of 1129 survivors treated; rejected by Stage 1a (final tests) 266, by Stage 1b 670, survive 193, errors 0
Stage 2: 193 of 193 done; time limit exceeded 0; incomplete 0; groups with systems 9, systems 147
  groups with systems: 1287 (5), 1297 (1), 1321 (1), 1360 (1), 1363 (1), 1374 (1), 1384 (1), 23224 (29), 32953 (107)
  decided without Stage 2 (data/stage2_theory.txt, Proposition p:abfactor): 12 groups
```
<!-- progress:end -->

## Method

Notation: S a group of order 5^7, F a saturated fusion system on S with
O_5(F) = 1 and O^5(F) = F; for an essential subgroup E, T = Out_S(E) =
N_S(E)/E and V = E/Phi(E), on which Out_F(E) acts faithfully.

**Possible essential subgroups.**  T is a Sylow 5-subgroup of a group with a
strongly 5-embedded subgroup, and |V| >= |T|^2.  For |S| = 5^7 this leaves

* T cyclic of order 5.  Then K = O^{5'}(Out_F(E)) = <T^K> is a "t-closure"
  of GL(V) (t a generator of T: t in K = <t^K>, |K|_5 = 5), dim V <= 6.
* T elementary abelian of order 25 (a cyclic group of order 25 would need
  dim V >= 6 and |E| <= 5^5), and then either E is elementary abelian of
  order 5^4 or 5^5, or E is extraspecial of order 5^5 and exponent 5 (see
  (N1) below).

Unlike 7, the prime 5 is a Fermat prime, so Theorem B of Hall and Higman
allows 5-soluble closures in which t acts non-trivially on a normal
2-subgroup (minimal polynomial (X-1)^4), and there are many more closures
than for p = 7: the closures K <> T of GL_n(5) are

| n | Jordan type of t | closures K <> <t> |
|---|------------------|-------------------|
| 2 | (2) | SL_2(5) |
| 3 | (2,1) | SL_2(5) |
| 3 | (3) | A_5 |
| 4 | (2,1,1), (2,2) | SL_2(5) |
| 4 | (3,1) | A_5 |
| 4 | (4) | A_5 (non-split 1/3 and 3/1), SL_2(5) (non-split 2/2), SL_2(5) on L(3), 2^{1+4}_- : 5, 2.A_6, 2^{1+4}_- . A_5, (4 o 2^{1+4}) . A_5, (4 o 2^{1+4}) . A_6 |
| 5 | (2,1,1,1), (2,2,1), (3,2) | SL_2(5) |
| 5 | (3,1,1) | A_5 |
| 5 | (4,1) | the nine closures of the type (4), acting as 4 + 1 |
| 5 | (5) | 11 : 5, 71 : 5, 781 : 5 (four classes under C(t) each), 2^4 : 5, 4^4 : 5, A_5 (on L(4), and 1/3/1), A_6, L_2(11) (two classes), 2^4 : A_5, 4^4 : A_5 |
| 6 | (5,1) | 33 closures: the reducible ones (those of the type (5) on 5 + 1, the Frobenius groups also on 1 + 5; SL_2(5) on non-split extensions of L(1) and L(3); A_5 on 3 + 3 and 1/3/1 + 1; L_2(11) on 1 + 5) and the irreducible ones 2^5 : A_5 (two classes), 2^5 : A_6, 4^5 : A_5, 4^5 : A_6, SL_2(11) (two classes), A_7, U_4(2) |
| 6 | (4,1,1) | 9 closures, all reducible (dimensions of the composition factors in brackets): A_5 (1,3,1,1 and 3,1,1,1), SL_2(5) (2,2,1,1 and 4,1,1), 2^{1+4} : 5, SL_2(9) and 2^{1+4} . A_5 (4,1,1), and two groups of orders 3840 and 23040 (1,4,1) |
| 6 | (3,1,1,1) | A_5 (1,3,1,1) |

(`data/gl<n>_c5_table.g`, with generators; `logs/check_tables.txt`).  In
particular N_K(T) = T occurs (the Frobenius groups for the type (5)), but
|N_K(T)| is even for every closure of the other types with n <= 5, and
divisible by 4 for the types whose only closure is SL_2(5); this is used in
(N3) and (R7).  For GL_6(5) only the rows of the Jordan types which occur
for an elementary abelian proto-essential subgroup of order 5^6 of a group
which reaches Stage 2 were computed (`data/gl6_types.txt`): (5,1) for
SmallGroup(5^7,23224), (4,1,1) for 33964 and (3,1,1,1) for 34263.  The
other groups of the first pass with such a candidate are rejected in
Stage 1b: 24936 (type (2,2,2); the candidate is the unique abelian
subgroup of index 5, normal in S) and 34046 (type (2,2,1,1)), by (R5).

**The tables.**

* *t-closures of GL_n(5), n = 2, 3, 4*: `scripts/run_closure_tables.sh`, the
  recursive Aschbacher analysis of `../order38/scripts/cyclic_closures.g` in
  the permutation representation on the non-zero vectors.
* *n = 5 and the rows of n = 6*: `scripts/closures5.g`
  (`scripts/run_gl6.sh`): the matrix method of
  `../order76/scripts/closure_tables_matrix.g` (reducible closures by linear
  algebra), and for the closures inside a subgroup X, where the scripts of
  the other orders use the lattice of all subgroups of X, a direct
  enumeration: a closure is a subgroup with 5-part 5 generated by
  conjugates of T, so all closures of X containing T are obtained from T by
  adjoining conjugates of T one at a time (the lemma in the header of the
  script; `FS57_ClosuresContaining`).  The enumeration is made in the
  subgroup of X generated by the elements of order 5, in a permutation
  representation on few points with a central kernel of order prime to 5.
  The lattice method is not practical for p = 5 (the monomial group 4 wr S_5
  of GL_5(5) has order 122880 and a Sylow 2-subgroup of order 2^13; the
  lattice of GammaL_2(25) was not finished after 20 minutes).  The new
  method reproduces the tables for n = 2, 3, 4 computed with the lattice
  method (`logs/gl<n>_c5_matrix_check.log`).  For GL_6(5) the irreducible
  closures lie in the maximal subgroups 4 wr S_6, GammaL_3(25),
  GammaL_2(125), Sp_6(5), Omega_6^+-(5), SL_2(5) o SL_3(5), SL_2(11) and
  SL_3(5) (on the symmetric square) of SL_6(5) and, for the classical
  groups, in their maximal subgroups from the package ClassicalMaximals,
  all of which (orders up to 4.5 * 10^7) are treated directly; the rows
  took 35, 14 and 9 minutes.
* *T = 5^2 in GL_4(5) and GL_5(5)* (`data/gl<n>_5x5_table.g`,
  `scripts/noncyclic_tables.g`).  The argument of `../order76` for GL_4(7)
  uses that 7 is not a Fermat prime.  For p = 5 the header of the script
  proves: if H <= GL_n(5), n = 4 or 5, has a Sylow 5-subgroup of order 25
  and a strongly 5-embedded subgroup, then its perfect residuum Y is
  SL_2(25) or L_2(25) = Omega_4^-(5), acting as the natural or the
  orthogonal module plus a trivial summand, and Y <= H <= N(Y).  (Hall and
  Higman still give that an element of T which acts non-trivially on
  O_{5'}(Y) has a single Jordan block of size 4, and a group of order 25
  cannot consist of such elements.)  The tables list the 20 + 10 (n = 4)
  and 142 + 71 (n = 5) groups H up to conjugacy under N(T).

**Stage 1a** (`scripts/stage1a.g`: `FS76_Cheap` of `../order76/scripts/reduce.g`
with the additions of `scripts/tests5.g`).  S is rejected if (R1)
|S : Z(S)| <= 25, (R2) no subgroup passes the tests for an essential
subgroup (the candidates are the centralizers C_S(xA/A) of Gautam's
theorem), (R3) a non-trivial characteristic subgroup of S lies in all
candidates.  The additions for the order 5^7, with their proofs in the
header of `tests5.g`:

* (N1) a candidate E which is not elementary abelian with |T| = 25 must be
  extraspecial of order 5^5 and exponent 5, with the image of T in GL(V)
  conjugate to the T of the table of GL_4(5) and Aut(E) irreducible on V of
  order divisible by 7800;
* (N2) the chain test of `reduce.g` (no element of N_S(E) - E centralises
  all factors of a chain of characteristic subgroups of E) with a larger
  family of characteristic subgroups, before Aut(E) is computed.  This does
  not change the result, but four of five subgroups which reached the
  computation of Aut(E) are now rejected before it, and Stage 1a takes 0.8
  seconds per group instead of 1.5;
* (N3) a 2-subgroup Q of N_{Out_F(E)}(T) extends to a group of automorphisms
  of N_S(E) isomorphic to Q, so |Aut(N_S(E))| is divisible by 24 or 12 if
  |T| = 25 (K contains SL_2(25) or L_2(25)), and by the smallest 2-part of
  |N_K(T)| over the closures K of the Jordan type of t if |T| = 5 (4 for the
  types with SL_2(5) only, 2 for the other types except (5));
* (N5) for E not elementary abelian with |T| = 5: K is mapped isomorphically
  onto a closure of the image M of Aut(E) in GL(V), so M must have a closure
  different from <t>, and (N3) holds with the closures of M instead of
  those of GL(V).  The closures of M/O_5(M) are enumerated by adjoining
  conjugates (`scripts/closures_generic.g`); if M/O_5(M) has more than
  2 * 10^6 elements they are taken from the table of GL(V): a closure of M
  is a conjugate of a closure of the table row under C_GL(V)(t), a group of
  at most 5^7 elements for the types which occur, and the conjugates inside
  M are found by running through it (`FS57_TableClosuresInM`).

**Stage 1b** (`scripts/stage1b.g`, `scripts/stage1b_batch.g`; `FS76_Stage1b`
of `../order76` with one more rule): Aut(S) is not a 5-group (R0), the
proto-essential subgroups (the closure of the candidates under Aut(S) and
the automorphism groups of proto-essential overgroups, Gautam's Algorithm
3.9), a characteristic subgroup in all of them (R5), a single class which
is normal in S (R3a), generation by the proto-essential subgroups and
[S, O^5(Aut(S))] (R6), and

* (R7) Let E be essential such that F has no essential subgroup of order at
  least |N_S(E)|.  Then the extension of (N3) to N_S(E) is, by Alperin's
  theorem, the restriction of an automorphism of S: for one of the closures
  K (of the table row, or of the image of Aut(E) as in (N5)) there is a
  2-element beta of Aut(S) with beta(E) = E which acts on V with the order
  and the characteristic polynomial of an element of the largest 2-power
  order of N_K(T).  A class of proto-essential subgroups without such a
  beta is removed if no remaining class has order at least |N_S(E)|, and
  this is repeated; (R4), (R5), (R3a), (R6) are then applied to the
  remaining classes.  (Stage 2 works with the full list.)  The proof is in
  the header of `stage1b.g`.

Stage 1a was run in two passes: the first pass over all groups started
before the tables and the rules (N1) - (N5) were ready (all versions of the
tests are necessary conditions, so its rejections stand), and
`FS76_Stage1b` repeats Stage 1a with the final tests for the survivors of
the first pass.  The 17 groups of order 5^4, 5^5 and 5^6 which carry fusion
systems survive Stage 1b with all rules (`scripts/check_rules.g`,
`logs/check_rules.txt`).

**Stage 2** (`scripts/stage2.g`, `FS76_Stage2` of `../order76`): the Borel
subgroups (classes of 5'-subgroups of Aut(S)) one at a time, with the
automizer candidates from the tables for elementary abelian P, and from
the closures of Out(P) for the other P with |Out_S(P)| = 5.  These closures
are now always found as in (N5) (the closures of Out(P)/O_5(Out(P)) by
adjoining conjugates, or from the table of GL(P/Phi(P)) if this group is
very large, e.g. SL_4(5) for P = C_25 x C_5^4; they are lifted through
O_5(Out(P)) by the package).  The subgroup lattice of Out(P), which the
package used for small Out(P), took 36 seconds for a group of order 240000
which occurs for hundreds of the groups, the closures take one second.
The method of `../order76` (closures generated by t and one conjugate)
assumed a property of the closures which was checked there for GL_n(7);
it is not needed any more (it does hold for all closures of GL_n(5),
n <= 5).

## Verification

* **Smaller orders against the lists of Parker and Semeraro.**  The same
  scripts (`N=<n> sh scripts/run_pipeline.sh`, results in
  `validation/5_<n>`) on the groups of order 5^3, 5^4, 5^5 and 5^6, compared
  by signatures [ |Out_F(S)|, [ |E|, |Out_F(E)| ] ] with the systems stored
  in the repository of Parker (`../order76/validation/ps/All5to{3,4,5}.g`
  and, converted here, `validation/ps/All5to6.g`; `scripts/compare_ps.g`):

  | order | groups with systems | systems | reference | signatures |
  |-------|---------------------|---------|-----------|------------|
  | 5^3 | 3 (5^{1+2}_+) | 3 | 3 | equal (full) |
  | 5^4 | 7 | 30 | 30 | equal (full) |
  | 5^5 | 30 | 58 | 58 | equal (full) |
  | 5^6 | 240, 276, 609, 616, 630-634, 636, 639-643 | 12, 10, 8, 5, 5, 37, 5, 5, 5, 1, 1, 1, 1, 1, 5 (102) | the same numbers (102) | equal (full for 72 systems, reduced for the 30 on 240, 609, 630, 643) |

  The pipeline was run on all groups of each order (for 5^6: Stage 1a on
  the 684 groups, Stage 2 on the 94 survivors of Stage 1b, 1.1 h); it finds
  systems exactly on the groups listed.  The final comparison is
  `scripts/compare56_full.g` (`validation/5_<n>/compare_ps_full.txt`): it
  identifies the group of every reference system (by isomorphism tests where
  the invariants of `known_groups.g` do not decide, as for 632-634 and
  640-642) and compares, group by group, the full signatures, or the reduced
  ones [ |Out_F(S)|, [ |E|, |Out_F(E)| or 0 for non-elementary-abelian E ] ]
  where the order of an automizer of a non-abelian subgroup of a reference
  system cannot be read off from the stored data (14 reference systems on
  240, 609, 630, 643).  `compare_ps.g` computes the orders of the stored
  automizers of non-abelian subgroups in a permutation action on the
  elements of E (as groups of mappings they needed more than 6 GB).

* **The tables**: `scripts/check_tables.g` (`logs/check_tables.txt`): every
  closure has 5-part 5, contains t, is generated by the conjugates of t
  and has the stored order and normalizer order; every candidate for
  T = 5^2 has T as Sylow 5-subgroup and a strongly 5-embedded subgroup.
  The two methods for the closures agree for n <= 4 (see above).

* **The rule "Aut(S) is a 5-group"** ((R0) in `scripts/stage1b.g`, (R5) in
  the older versions of the addendum) is not needed for the result: `scripts/check_r0.g` repeats
  Stage 1b without it for the 252 groups it rejects, and all of them are
  rejected by the other rules (`data/stage1b/r0check.txt`).
* **Identification of the systems**: `scripts/maxclass.g` (presentations of
  the groups of maximal class) and `scripts/identify_23224.g`
  (`logs/identify_23224.txt`), used in the addendum.
* **The twelve direct products with an elementary abelian factor** (33964,
  33970, 33971, 34047, 34049, 34057, 34263, 34265, 34266, 34268, 34270,
  34271), for which Stage 2 did not finish (the enumeration of the Borel
  groups, or memory): `scripts/abelian_factor.g` (`logs/abelian_factor.txt`)
  checks the facts used in the proof of Proposition p:abfactor (the kinds of
  the candidates, and conditions (i)/(ii) of Lemma l:centre5 for all
  closures of the rows (4,1,1), (3,1,1,1) of GL_6(5) and the 142 + 71
  automizer candidates of GL_5(5) with T = 5^2); the results are in
  `data/stage2_theory.txt`.  `scripts/identify_34049.g`: 34049 = 5 x UT_3(25).
* **Products**: `scripts/projections57.g` (`logs/projections_32953.log`):
  the decomposition of the 107 systems on 32953 into strongly closed factors
  and their projections; `scripts/ps_numbers.g` (`data/ps_numbers_5to4.txt`):
  the numbering of [PS, Table 4] on SmallGroup(5^4,7).

## Files

* `data/gl<n>_c5_table.g`, `data/gl<n>_5x5_table.g`  the look-up tables.
* `data/stage1a_pass1/`  the first pass of Stage 1a (`id;reject;reason;ms`
  or `id;survive;invariants;candidates;ms`).
* `data/stage1b/part_*.txt`  the second pass and Stage 1b for the survivors
  of the first pass.
* `logs/stage2_<id>.log`, `logs/stage2_<id>_result.log`,
  `data/systems/<id>.g`  Stage 2 (formats of `../order76`).
* `data/stage2_theory.txt`  the twelve survivors of Stage 1b decided by
  Proposition p:abfactor instead of Stage 2.
* `data/stage2.txt`  all 193 survivors of Stage 1b (`scripts/assemble.py`).
* `validation/`  the runs on the orders 5^3, ..., 5^6 and the reference data.
* `scripts/`:

| script | purpose |
|--------|---------|
| `common.g` | settings (prime 5, exponent 7, directories), then `../order76/scripts/common.g` |
| `tests5.g` | the tests (N1), (N2), (N3), (N5) |
| `stage1a.g`, `run_stage1a.sh` | Stage 1a (resumable) |
| `stage1b.g`, `stage1b_batch.g`, `run_stage1b_batch.sh`, `run_stage1b.sh`, `check_rules.g` | Stage 1b with the rule (R7); check of the rules on groups with fusion systems |
| `stage2.g`, `closures_generic.g`, `run_stage2.sh`, `run_stage2_sweep.sh`, `run_stage2_all.sh` | Stage 2 |
| `campaign.sh`, `resume.sh`, `progress.py`, `assemble.py` | the order of the runs, restart, state, collecting the results |
| `run_closure_tables.sh`, `closures5.g`, `run_gl6.sh`, `noncyclic_tables.g`, `check_tables.g` | the look-up tables |
| `run_pipeline.sh`, `validation56.sh`, `compare_ps.g`, `compare56_full.g` | validation on smaller orders |
| `abelian_factor.g`, `identify_34049.g` | the twelve direct products decided by Proposition p:abfactor |
| `maxclass.g`, `identify_23224.g`, `projections57.g`, `ps_numbers.g`, `addendum_tables.py` | identification of the systems, tables of the addendum |
| `cputime.py` | the CPU time of the campaign |

## Reproducing

GAP 4.13 or later with the packages autpgrp, forms, recog and
ClassicalMaximals (see "Setting up a fresh container" in
`../order38/README.md`).  In this directory:

    sh scripts/run_closure_tables.sh 2; sh scripts/run_closure_tables.sh 3; sh scripts/run_closure_tables.sh 4
    gap -q -b -l ";../../gap" scripts/closures5.g -c 'FS76_MakeClosureRows( 5 ); QUIT;'
    gap -q -b -l ";../../gap" scripts/common.g scripts/noncyclic_tables.g -c 'FS57_CheckNoncyclicProof(); FS57_MakeNoncyclicTable( 4 ); FS57_MakeNoncyclicTable( 5 ); QUIT;'
    gap -q -b -l ";../../gap" scripts/check_tables.g -c 'FS57_CheckTables(); QUIT;'
    sh scripts/campaign.sh            # Stage 1a, Stage 1b, Stage 2; resumable
    python3 -I scripts/progress.py -v
