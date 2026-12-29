# Order 3^10 (work in progress)

Goal: all saturated fusion systems F on groups S of order 3^10 with O_3(F) = 1 and O^3(F) = F, as in [`../../results`](../../results/README.md) for the smaller orders.
The groups of order 3^10 cannot be listed one after the other (even their number is not known), so the method used for 3^9 is replaced by a reduction to explicit lists of groups S.

* [`REDUCTION.md`](REDUCTION.md): the reduction with complete proofs.  Every F of this kind lives on a group S of one of the lists below.  Section 13 says which parts have had a second, independent reading.
* This page: the state of the computation, the programs, the tests.

## The lists of groups and their state (29 December 2026)

E\* is the set of the essential subgroups E such that O^{3'}(Aut_F(E)) does not normalise Ω_1(Z(S)).  A member E of E\* is *small* if O^{3'}(Aut_F(E))/Inn(E) = SL_2(3) with only one non-central chief factor in E, otherwise *large*.

| case of Theorem A | groups S | state |
|---|---|---|
| (1) E large and normal in S, \|S/E\| = 3 | 620,924 pairs (S,W) of seven types and 37,895 groups from successive extensions; E elementary abelian is impossible (Theorem 6) | the filter of Section 8 is running on four machines; first results below |
| (1) E large and normal in S, \|S/E\| ≥ 9 | 832 groups ([`lists/large_quotient_10.txt`](lists/large_quotient_10.txt)) | 366 left after Stage 1a, 102 after the conditions for single candidates |
| (3) all members of E\* small | 88 groups; 26 of them if O^3(F) = F | enumeration finished on 24 of the 26 groups: 415 systems |
| (4) the family T(F_9; b,e,c) | 54 groups | finished: 44 systems on 34 groups ([`../../results/3_10`](../../results/3_10)) |
| (5) | 17 groups | finished: 16 of them have no system (rejected in Stages 1a and 1c); the last one, 3^{1+2}_+ wr 3, has exactly 12 systems, all realizable (by the enumeration, and independently by a proof by hand) |

A sixth case (E large, not normal in S, and Ω_1(Z(S)) in all conjugates) gives nothing new by Theorem 5; the 1,182 groups S that contain such a configuration ([`lists/case6_10.txt`](lists/case6_10.txt)) were also determined by computer, as a check.

First results for the pairs (S,W) of case (1), \|S/E\| = 3:

| part of the list | left by the filter | after Stages 1a and 1c | groups with systems |
|---|---|---|---|
| groups E.(13:3) from the extension method (255 groups) | 90 groups S | 61 groups S in 4 isomorphism classes | one: C_27 wr C_3, with 2 systems (those of PSL_4(q) and PSp_6(q) with 27 the exact power of 3 dividing q - 1; the same as on C_9 wr C_3 of order 3^7) |
| type D, 60,000 of 275,582 pairs | 325 groups S of type 8.1 (b) | 2 of the first 46 groups; the other 279 are running | none so far |
| type A, first two blocks | 245 groups S | 15 groups S | none |

New systems will be added to `results/3_10` when the enumeration on the groups of a list is finished and checked.

## The programs

| folder | contents |
|---|---|
| [`scripts/`](scripts) | the pairs (S,W) of the main list and the filter (REDUCTION.md, Sections 7 and 8), the list of Section 10.1, removal of isomorphic copies (`classes.py`), and the stages for single groups S (Section 11; `run_stages.py`) |
| [`generators/`](generators) | successive extensions: the sets of 7.6 and 7.7 and the groups with \|S/E\| ≥ 9 of Section 9; `gl78_table.g`: the linear groups of 11.2 |
| [`lists/`](lists) | the groups found by these generators, one code in each line (for `large_quotient_*.txt`: name;...;code of S; for the other files: code of G, E = O_3(G), S a Sylow 3-subgroup of G); `gl78_table.g`: linear groups |
| [`validation/`](validation) | tests on the known systems, small computations quoted in the proofs |

All programs need GAP 4.12 or later and the packages `SmallGrp`, `sglppow` (order 3^8), `AutPGrp`, `irredsol`, `primgrp`, `anupq`, `io`.  The main list, started in `scripts/`:

```bash
gap -q -b -o 3g -l ";../../../gap" -c 'GENDIR := ".";; NN := 9;; OUT := "/tmp/counts.txt";; TYPES := [ "M", "A", "B", "C", "D", "NM", "ME" ];;' count_items.g < /dev/null
```

```bash
python3 make_chunks.py 9 /tmp/counts.txt 150 /tmp/run9
```

```bash
sh queue.sh /tmp/run9 4
```

NN is the exponent (|S| = 3^NN); every chunk writes lines `D;...` (summary of a part of the list) and `P;...` (one line for every pair that is not rejected by the first filter); the format is explained at the top of [`scripts/run_items.g`](scripts/run_items.g).
The groups S that are left are collected without isomorphic copies (equal standard presentations, package `anupq`):

```bash
python3 -B classes.py /tmp/classes 4 9 60 /tmp/run9/*.txt
```

The groups then go through three stages (REDUCTION.md, Section 11): the conditions of Stage 1a, those of Stage 1c, and the enumeration of the fusion systems (Stage 2).

```bash
python3 -B run_stages.py /tmp/classes/classes.txt /tmp/stages 4 stages=1a,1c,2 nn=9
```

For order 3^10 a standard presentation takes much longer than Stages 1a and 1c, and for many groups `anupq` cannot compute it.  There `leftovers.py` replaces both commands: first invariants (`fps.g`) and isomorphism tests for the groups with equal invariants (`iso.g`), then the three stages for one group of each isomorphism class; the last file is a summary.

```bash
python3 -B leftovers.py /tmp/left 4 /tmp/run10/*.txt name=run10
```

| program | step |
|---|---|
| `stages.g` | the three stages for groups given by codes; reads the programs for order 3^9 (`../order39/scripts`) and the following files |
| `blocks.g` | normal elementary abelian subgroups with two Jordan blocks (11.7, Lemma 8 and Theorem 8), used in Stages 1a and 1c |
| `stage1c.g`, `crit.g`, `critz.g` | Stage 1c: conditions for single candidates, tests with Aut(S), the rank condition (11.1, 11.5) |
| `elab310.g` | abelian candidates (11.2) |
| `closures3.g`, `closures9.g` | the groups O^{3'}(Aut_F(P)) for \|N_S(P):P\| = 3 and 9 without the group Out(P) (11.3) |
| `autclass2.g` | Aut(P) for special groups P of large rank (11.9) |
| `borels.g` | the groups Aut_F(S) up to conjugacy, with the first necessary conditions (11.4) |
| `tree.g` | the enumeration for one group Aut_F(S), essential subgroups in decreasing order (11.4) |
| `saturation.g` | the saturation test with few subgroups (11.6, Theorem 7) |
| `stage2_part.g`, `merge_parts.py` | Stage 2 for one group with many groups Aut_F(S), divided into parts that run at the same time |
| `iso.g` | isomorphism tests between groups of order 3^n (`../generators/isolift.g`, `isosplit.g`: isomorphisms are lifted along a central series; every isomorphism that is found is checked) |

## Tests

Correction: until 29 December, 02:47 UTC, the program for the rule (R5) in the second filter (`scripts/next.g`) could reject a pair wrongly if one of the candidates was elementary abelian (found in the second reading by a helper session).  All pairs treated before are being repeated; for 3^9 this is finished (556 pairs, 117 of them are not rejected any more).
The proofs in [`REDUCTION.md`](REDUCTION.md) do not depend on this program.

| test | result |
|---|---|
| Theorem A on all known systems with O_3(F) = 1, O^3(F) = F of orders 3^5, ..., 3^9 and the 44 systems of order 3^10 | true for all 1,257 |
| Theorem 3: all systems of these orders for which the members of E\* are small | 445 systems, all on groups of the lists; the 38 groups are exactly those left by Theorem 4 |
| Lemma V and both filters on all pairs (S,W) that belong to known systems (`validation/known_pairs.g`) | 3^5: 30 pairs, 3^6: 43, 3^7: 27, 3^8: 238; no pair wrongly rejected; 3^9: not yet run |
| Rule (T1'') on the small essential subgroups that are not normal in S (`validation/known_small.g`) | 1,143 subgroups (3^5, ..., 3^9), no exception |
| Main list for 3^8: 1,063 pairs and the sets of the extension method | all known groups of case (1), \|S/E\| = 3, survive |
| Main list for 3^9: all 15,350 pairs (seven types) and the sets | all 13 known groups of case (1), \|S/E\| = 3, survive; no pair of type D survives, and the 230 groups S of type 8.1 (b) that belong to these pairs have no systems (Stages 1a, 1c, 2) |
| Stages 1a and 1c on all groups of orders 3^5, ..., 3^9 with known systems | no group is rejected: all 37 groups of orders 3^5, ..., 3^8 and 51 of the 52 groups of order 3^9 are kept; for UT_3(27) (class 2, so without a role for 3^10) Stage 1c was not finished |
| Stage 2 with the new programs (Section 11) on the groups with known systems (`validation/tree_known.g`) | orders 3^4, ..., 3^8 (all 40 groups): the numbers of systems are the known ones; 3^9: one group so far (number 4716032182, 78 systems, as known), a second one is running |
| The saturation test of 11.6 against the complete test of the package, on all systems that are tested in the enumeration for the groups with known systems (`validation/sat_compare.g`) | orders 3^4, ..., 3^7: 289 systems (241 saturated), no difference; 3^8 is running: 195 systems (87 saturated) so far, no difference so far |
| Stages 1a, 1c and 2 on the Sylow 3-subgroup (order 3^10) of PSL_5(3) | 2 systems, those of PSL_5(3) and PSL_5(3):2; 65 groups Aut_F(S), 2 minutes |
| The same for PSU_5(3) | 2 systems, those of PSU_5(3) and PSU_5(3):2; 107 groups Aut_F(S), 5 minutes |
| `closures9.g` against the earlier method, all subgroups of this kind in the groups of order 3^6, ..., 3^9 with known systems | 13 classes of subgroups in 5 groups so far (the last group is still running), no difference |
| `closures9.g` against an independent exhaustive computation by a helper session (all subgroups with `IsomorphicSubgroups`, then all complements), for the groups P of order 3^5, 3^6, 3^7, not elementary abelian, with 5 dividing \|Aut(P)\| | finished for 13 of the 17 groups P: the same groups K; the others are running |
| `autclass2.g` against `AutPGrp`: the groups P of order 3^3, ..., 3^6 and rank at most 5 with 1 ≠ Φ(P) ≤ Z(P) elementary abelian | \|Aut(P)\| is the same for the 109 groups for which the method applies |
| The same for the groups P of order 3^7 with Φ(P) ≤ Z(P) elementary abelian of order at most 27, and for 78 groups with known \|Aut(P)\|, up to order 3^9 (helper session) | the same for 1,450 of 1,548 and 76 of 78 groups; no answer for the others |
| `leftovers.py` on 44 random presentations of the 11 groups of order 3^6 with known systems | 11 isomorphism classes, 70 systems, as known |
| Lemma 8 on all groups of order 3^5 and 3^6 with two Jordan blocks (17 groups): the subgroups that it excludes have no possible group Aut_F(P) | true |
| Conditions (AB), (J), (Z) and the module tests on the essential subgroups of all known systems (`validation/ab_known.g`, `critval.g`, `critzval.g`) | no exception |
| The groups T of 11.2 in GL_8(3) against an independent list (`validation/gl78_classes.g`) | the 32 groups K of the table belong to the 21 classes of the list |
| The tables of linear groups in the proofs of Theorems 5 and 6 (`validation/thm5_table.g`, `validation/elab.g`) | as stated in the text |
| Groups with \|S/E\| ≥ 9 for 3^6, ..., 3^9 (2, 12, 43, 163 groups) | contain the Sylow 3-subgroups of all known systems of this kind |
| The same lists against an independent determination by a helper session, made without knowledge of Section 9 (2, 10, 36, 144 isomorphism classes) | compared by invariants (`GEN_Fp`): every group of the independent lists occurs here.  The only groups of our lists with other invariants are five of type f for 3^9; there E is not abelian, which is impossible for L = A_6 (the generator uses only N_L(T), so our lists may be too large) |
| The same for 3^10: 832 groups here, 772 isomorphism classes in the independent list | every one of the 772 classes occurs here (654 by equal canonical codes, 118 by explicit isomorphisms, `iso.g`), and 817 of our 832 groups are in these classes.  The other 15 (12 of type f, one each of types b, e and l) are extra groups as for 3^9: in these S there is no normal subgroup E of index at least 9 with a group A = O^{3'}(A) ≤ Aut(E) such that Aut_S(E) ≤ A, A/Inn(E) has a strongly 3-embedded subgroup and A acts non-trivially on Ω_1(Z(E)) |
| The extension method against the library of small groups and against the direct construction | no difference |
