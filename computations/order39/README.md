# Order 3^9: the computation

The classification of the saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on the 5 937 876 645 groups of
order 3^9 = 19683, with the GAP package FusionSystems (`../../gap/pkg/FusionSystems`) and the pipeline of the order 3^8
(`../order38`).  The computation is complete (26 December 2026).

**Result: 734 fusion systems on 52 groups; 412 of them are realizable and 322 are exotic.**

| you are looking for | where it is |
|---|---|
| the theorem, the tables of the fusion systems, the exoticity proofs | `../../writing/addendum` |
| the fusion systems as GAP objects | `../../results/3_9` |
| one line per fusion system | `RESULTS.md` |
| what was done when, with all checks | `PROGRESS_LOG.md` (5800 lines, a record of the campaign) |

## The groups and the stages

The number of groups of order 3^9 for each rank (minimal number of generators) and p-class (length of the lower
exponent-3 central series), from the metadata of the package GRPS39 of D. Burrell:

<!-- scope:begin -->
| rank \ p-class | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | all |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 |  |  |  |  |  |  |  |  | **1** | 1 |
| 2 |  |  | **11** | **1419** | **11051** | **4126** | **984** | **8** |  | 17599 |
| 3 |  | **1** | 88957516 | 2781287 | 126766 | **3990** | **25** |  |  | 91869585 |
| 4 |  | 66667 | 248989396 | 14849264 | **27607** | **50** |  |  |  | 263932984 |
| 5 |  | 3676421905 | 684890930 | 518018 | **79** |  |  |  |  | 4361830932 |
| 6 |  | 1220110640 | 113021 | **110** |  |  |  |  |  | 1220223771 |
| 7 |  | 1713 | 47 |  |  |  |  |  |  | 1760 |
| 8 |  | **12** |  |  |  |  |  |  |  | 12 |
| 9 | **1** |  |  |  |  |  |  |  |  | 1 |
| all | 1 | 4896600938 | 1022950921 | 18150098 | 165503 | 8166 | 1009 | 8 | 1 | 5937876645 |
<!-- scope:end -->

(Bold: the families of the first campaign, finished by 18 November 2026.)

Every group with a fusion system passes the following stages: a cheap reduction (Stage 1a), tests with the automorphism
group (Stage 1b), and the enumeration of Parker and Semeraro (Stage 2).

| rank | 3-class | groups | treated one by one | survive Stage 1a | survive Stage 1b | groups with systems | systems |
|---|---|---:|---:|---:|---:|---:|---:|
| 1 | 9 | 1 | 1 | 0 | 0 |  |  |
| 2 | 3 | 11 | 11 | 0 | 0 |  |  |
| 2 | 4 | 1 419 | 1 419 | 0 | 0 |  |  |
| 2 | 5 | 11 051 | 11 051 | 48 | 17 |  |  |
| 2 | 6 | 4 126 | 4 126 | 74 | 25 |  |  |
| 2 | 7 | 984 | 984 | 26 | 21 |  |  |
| 2 | 8 | 8 | 8 | 4 | 3 | 1 | 7 |
| 3 | 2 | 1 | 1 | 0 | 0 |  |  |
| 3 | 3 | 88 957 516 | 1 334 291 | 13 638 | 3 228 |  |  |
| 3 | 4 | 2 781 287 | 2 781 287 | 12 989 | 2 463 | 2 | 4 |
| 3 | 5 | 126 766 | 126 766 | 2 041 | 614 | 3 | 13 |
| 3 | 6 | 3 990 | 3 990 | 300 | 132 |  |  |
| 3 | 7 | 25 | 25 | 12 | 12 |  |  |
| 4 | 3 | 248 989 396 | 2 010 441 | 146 731 | 17 757 | 21 | 27 |
| 4 | 4 | 14 849 264 | 14 849 264 | 65 211 | 10 946 | 3 | 112 |
| 4 | 5 | 27 607 | 27 607 | 1 191 | 338 | 5 | 70 |
| 4 | 6 | 50 | 50 | 14 | 12 |  |  |
| 5 | 3 | 684 890 930 | 50 126 | 9 429 | 1 882 | 13 | 347 |
| 5 | 4 | 518 018 | 518 018 | 2 960 | 707 |  |  |
| 5 | 5 | 79 | 79 | 13 | 13 |  |  |
| 6 | 3 | 113 021 | 113 021 | 3 385 | 1 704 | 1 | 20 |
| 6 | 4 | 110 | 110 | 14 | 12 |  |  |
| 7 | 3 | 47 | 47 | 9 | 9 |  |  |
| 4-7 | 2 | 4 896 600 925 | 52 950 | 2 247 | 784 | 3 | 134 |
| 8 | 2 | 12 | 12 | 0 | 0 |  |  |
| 9 | 1 | 1 | 1 | 0 | 0 |  |  |
| **all** |  | 5 937 876 645 | 21 885 686 | 260 336 | 40 679 | 52 | 734 |

*Treated one by one* is the number of groups to which Stage 1a was applied.  It is smaller than the number of groups for the
three largest parts, where arguments on the essential subgroups and tests during the p-group generation dealt with most groups
before: p-class 2 (`pclass2/notes.md`), rank 3 and p-class 3 (`r3c3_122/notes.md`), and ranks 4 and 5 with p-class 3
(`validation/c3gen/notes.md`, `validation/c3p3/notes.md`, `validation/r4c3_425/notes.md`, `validation/r4c3_big/notes.md`).  The
arguments are given in the paper, in the section on the computation.  In these parts some groups were counted more than once.

### The families of the first campaign

<!-- families:begin -->
| family | groups | survive Stage 1a | survive Stage 1b | Stage 2 done | systems | groups with systems | Stage 1a CPU hours |
|---|---:|---:|---:|---:|---:|---|---:|
| r1c9 (rank 1, p-class 9) | 1 | 0 | 0 | 0 of 0 | 0 |  | 0.0 |
| r2c3 (rank 2, p-class 3) | 11 | 0 | 0 | 0 of 0 | 0 |  | 0.0 |
| r2c4 (rank 2, p-class 4) | 1419 | 0 | 0 | 0 of 0 | 0 |  | 0.2 |
| r2c5 (rank 2, p-class 5) | 11051 | 48 | 17 | 17 of 17 | 0 |  | 3.4 |
| r2c6 (rank 2, p-class 6) | 4126 | 74 | 25 | 25 of 25 | 0 |  | 1.4 |
| r2c7 (rank 2, p-class 7) | 984 | 26 | 21 | 21 of 21 | 0 |  | 1.0 |
| r2c8 (rank 2, p-class 8) | 8 | 4 | 3 | 3 of 3 | 7 | r2c8.3 | 0.0 |
| r3c2 (rank 3, p-class 2) | 1 | 0 | 0 | 0 of 0 | 0 |  | 0.0 |
| r3c6 (rank 3, p-class 6) | 3990 | 300 | 132 | 132 of 132 | 0 |  | 1.6 |
| r3c7 (rank 3, p-class 7) | 25 | 12 | 12 | 12 of 12 | 0 |  | 0.0 |
| r4c6 (rank 4, p-class 6) | 50 | 14 | 12 | 12 of 12 | 0 |  | 0.0 |
| r5c5 (rank 5, p-class 5) | 79 | 13 | 13 | 13 of 13 | 0 |  | 0.0 |
| r6c4 (rank 6, p-class 4) | 110 | 14 | 12 | 12 of 12 | 0 |  | 0.1 |
| r8c2 (rank 8, p-class 2) | 12 | 0 | 0 | 0 of 0 | 0 |  | 0.0 |
| r9c1 (rank 9, p-class 1) | 1 | 0 | 0 | 0 of 0 | 0 |  | 0.0 |
| total | 21868 | 505 | 247 | 247 of 247 | 7 | on 1 groups | 7.7 |
<!-- families:end -->

### Sylow 3-subgroups of known groups

Four groups were treated one by one at the beginning, as a test of
the method on groups of this order (`data/groups/known.txt`):

| group | rank, p-class | Stage 2 | systems | presumably the systems of |
|---|---|---|---:|---|
| `known.1`: Syl_3(PSp_6(3)) | 3, 5 | 16 Borel subgroups, 7 minutes | 3 | PSp_6(3) (Out_F(S) of order 4, three classes of essential subgroups of order 3^8), PSp_6(3).2 (order 8), Co_1 (order 8, a further class of essential subgroups of order 3^7) |
| `known.2`: Syl_3(Omega_7(3)) = Syl_3(Fi_22) = Syl_3(2E6(2)) | 3, 5 | 16 Borel subgroups, 30 minutes | 6 | Omega_7(3), Fi_22, 2E6(2) (Out_F(S) of order 4; 3, 4, 5 classes of essential subgroups of order 3^8) and their extensions by an automorphism of order 2 (Out_F(S) of order 8) |
| `known.3`: UT_3(27) = Syl_3(PSL_3(27)) | 6, 2 | 84 Borel subgroups, 2 minutes | 2 | PSL_3(27) (Out_F(S) = C26 x C26, Out_F(E) = GL_2(27) for the two elementary abelian subgroups E of order 3^6), PSL_3(27).2 (the graph automorphism) |
| `known.4`: Syl_3(Alt(21)) | 5, 3 | 331 Borel subgroups, 11.2 hours (two workers, 9 December 2026) | 72 | Alt(21), Sym(21) among them; products and diagonal systems of the systems on C3 wr C3 and (C3 wr C3) x C3 |

The identifications in the last column were first made by the structure of the systems.  They agree with the classifications in the
literature (for the first group: van Beek, for the second: Gautam, for the third: Clelland; the references are in the paper).

## Where the groups come from

The library data of GRPS39 (Zenodo, doi:10.5281/zenodo.21731387) could not be
downloaded during the computation, so the package itself was not used.  Its metadata, which
are in the repository of the package, give for every rank and p-class the
parents (groups of order 3^k, k <= 8, by their numbers in the SmallGroups
library and in sglppow) and the numbers of their immediate descendants of
order 3^9 (`data/grps39_class_matrix.g`, converted from
`gap/class_matrix_39.g`).  The families were computed from
these parents with the p-group generation algorithm (package anupq,
`PqDescendants`; `scripts/generate.g`), and for every parent the number of
descendants, and for every descendant the order, the rank and the p-class,
agree with the metadata.

A group is named `r<rank>c<pclass>.<index>`: the index is its position in
the family file `data/groups/r<rank>c<pclass>.txt`, whose lines

    index;order of the parent;number of the parent;age;code

list the parents in the order of GRPS39 and the descendants of a parent in
the order in which `PqDescendants` returns them (`age`); the group is
`PcGroupCode( code, 3^9 )`.  If GRPS39 numbers the descendants of a parent
in the same order, the group is number `GRPS39_FIRST_ID[rank][pclass] +
index - 1` of GRPS39; this could not be checked without the library data.
(The library was downloaded on 26 December 2026, after the computation.  The numbers of the 28
groups with fusion systems which it contains were found by comparing invariants with
the descendants of the same parent in the library, and confirmed by isomorphism
tests; the scripts are in `validation/paper39/grps39_numbers`.)

The 12 groups of rank 8 (not provided by GRPS39), the cyclic and the
elementary abelian group are written down directly
(`scripts/generate_special.g`).  For the 47 groups of rank 7 and p-class 3,
anupq did not finish for their parents (6561#1396067 = C_9 x 3^6 and 6561#1396068 =
3^(1+2)_+ x 3^5).  These groups are written down instead (`scripts/generate_r7c3.g`,
18 November 2026):

* 39 of them are S_1 x C_3 with S_1 of order 3^8, rank 6 and p-class 3, taken from
  the library of order 3^8 (package sglppow);
* the other 8 have cyclic centre.  They are the central products S_0 o 3^(1+2)_+
  over an order-3 central subgroup, with S_0 of order 3^7, rank 5, p-class 3 and
  cyclic centre.

The 47 are pairwise non-isomorphic: Krull-Schmidt for the products, and invariants
for the 8 central products (two of them are separated only by statistics of their
1093 maximal subgroups).  With the GRPS39 count of 47, they are the whole family.
As a check, their parents agree with the GRPS39 counts, 7 and 40.  The numbering in
`data/groups/r7c3.txt` is ours.

## Method

The stages are those of `../order38` (see its README and paper): the
functions `FS38_Cheap` (Stage 1a), `FS38_Stage1b` and the Stage 2 of
`../order38/scripts` are applied to the groups of order 3^9, with the
look-up tables of `../order38/data` for the automizers of elementary
abelian subgroups of rank at most 6.  What is new for the order 3^9:

* **Extraspecial candidates.**  For an essential candidate E = 3^{1+6}_+
  Stage 1a computed Aut(E) with autpgrp, which takes 14 minutes and
  1.5 GB (three groups of the first family of 984 took two thirds of its
  time).  Aut(E) = 3^6 : CSp_6(3) is now written down
  (`scripts/extraspecial.g`; checked against autpgrp for 3^{1+2}_+ and
  3^{1+4}_+), both for Stage 1a and as the automorphism group used by the
  package (`FS_Options.autHandleHook`).
* **Out_S(E) of order 27.**  For |S| = 3^9 an essential subgroup E with
  |Out_S(E)| = 27 is elementary abelian of order 3^6 and normal in S, with
  Out_S(E) = 3^3 (O^{3'}(Out_F(E)) = SL_2(27)) or 3^{1+2}_+ (SU_3(3)); this
  does not occur for 3^8.  The candidates are in `data/gl6_27_table.g`
  (`scripts/gl6_27_tables.g`, where the argument is given;
  `scripts/tables27.g`).
* **The registry of S-classes of subgroups** of the package (version
  1.2.1, `../../gap/pkg/FusionSystems/CHANGES.md`).  The complete saturation
  test runs over all S-centric subgroups of the essential subgroups; for
  three essential subgroups of order 3^8 these are some 4000 classes, and
  identifying the class of each new subgroup by conjugacy tests
  (`RepresentativeAction`) took 86 per cent of the time: the first
  candidate system on the Sylow 3-subgroup of PSp_6(3) was not decided
  after 35 minutes.  The classes are now identified by a canonical key (the
  smallest key of a conjugate), and the keys of all members of a class are
  stored; the same Borel subgroup (8 candidate systems) takes 3.3 minutes.
  This is a change of the implementation only; seven groups of order 3^8
  were recomputed and give the stored results.
* **3^{1+6}_+ with Out_S of order 9.**  The generic search of the package
  for the automizers of such a candidate P (subgroups of Out(P) = CSp_6(3)
  of order 18341406720) runs out of memory.  Since Out(P) acts faithfully
  on P/Z(P) = GF(3)^6, a candidate is a subgroup of GL_6(3) of the kind
  tabulated for the order 3^8; if Out_S(P) is not conjugate in GL_6(3) to
  the Sylow 3-subgroup of a row of these tables, P has no candidate
  (`FS39_ExtraspecialExcluded` in `scripts/tables27.g`).  This settles the
  candidate 3^{1+6}_+ of the Sylow 3-subgroup of Omega_7(3).
* **Lists of Borel subgroups computed beforehand.**  For some groups of
  rank 6 the quotient of Aut(S) by its largest normal 3-subgroup contains
  GL_4(3), and the classes of its 3'-subgroups (1183 classes for `r6c4.7`
  and `r6c4.33`) are found with conjugacy tests in a permutation group
  whose time depends on the state of the random sources: for `r6c4.33` 74
  seconds in a fresh process, but not finished after 40 minutes inside
  Stage 2.  There the list was computed in a process of its own and stored
  (`data/borels/<label>.g`, `FS_Options.borelListFile`); `FS39_RunStage2`
  reads such a file if it exists.  For `r6c4.8`, where this quotient is
  twice as large, neither way came to an end in the first campaign.  The
  quotient Q is there the direct product of a group Q1 and a central
  elementary abelian 2-group C, and its 3'-subgroups are now listed by
  Goursat's lemma (`scripts/borels_goursat.g`): for every class of
  3'-subgroups U1 of Q1 (found in Q1 alone) and every subgroup N2 of C, the
  orbits of N_Q1(U1) on the homomorphisms from U1 to C/N2 give the
  subgroups of Q1 x C over U1 (checked against the generic method for
  `r6c4.33`: 1183 classes).  For `r6c4.8` this gives 8524 classes in a few
  minutes (`data/borels/r6c4.8.g`).  Lifting all of them to subgroups of
  Aut(S) at the start of Stage 2 needs more than 4 GB; with the option
  `FS_Options.lazyBorels` a Borel subgroup is lifted only when Stage 2
  comes to it (the checkpoints identify it by a hash of its matrices).
  Stage 2 then took 3.4 hours (`logs/stage2_r6c4.8.log`) and found no
  system.
* **Abelian candidates of order 3^7 with Out_S(P) = 3^2** (second
  campaign).  Some groups of rank 3 and p-class 4 have candidates P = 3^7
  or C9 x 3^5 with N_S(P)/P = 3^2, whose automizers are subgroups of
  GL_7(3) or of Aut(P)/O_3(Aut(P)) = C2 x GL_5(3): beyond the bounds of the
  enumeration of the package, so Stage 2 marked these groups INCOMPLETE.
  A group X with a strongly 3-embedded subgroup and Sylow 3-subgroup
  T = 3^2 has X/O_{3'}(X) almost simple with socle A6, L3(4) or M11, and
  N_X(T) has orbits of lengths [2,2] or [4] on the four subgroups of order
  3 of T (computed for all these groups); as X-conjugate elements have the
  same Jordan type on an X-module, the Jordan types of the four subgroups of
  order 3 of Out_S(P) on P (on Omega_1(P)/Phi(P) for C9 x 3^5, where an
  automizer acts with a kernel of order at most 2) must be all equal or
  equal in two pairs (`scripts/pattern32.g`; the same holds on `P/Phi(P)` for any candidate
  `P`, as the automorphisms acting trivially on the Frattini quotient form a 3-group).  At
  the start of Stage 2 the candidates excluded in this way are removed, and the rules R3a
  (a single candidate, normal in S), R3 and R3' (a characteristic subgroup of S in all
  candidates) of Stage 1a are applied to the remaining ones.  This is consistent with
  the look-up tables of `../order38` for GL_4(3), GL_5(3) and GL_6(3)
  (every class of T = 3^2 with candidates satisfies it;
  `scripts/pattern32_check.g`, `validation/pattern32_check.txt`).  In the
  groups met so far the types split 3 + 1, so these candidates have no
  automizer; the groups concerned are computed again
  (`scripts/rerun_incomplete.sh`, `logs/rerun_incomplete.txt`, the old
  results in `logs/superseded/`).
* The systems are stored with generators (`data/systems/<label>.g`,
  `FS39_SystemFromData` in `scripts/stage2.g`), as for the order 7^6.

## Points to know

* **Proofs by hand.**  The table for Out_S(E) of order 27
  (`scripts/gl6_27_tables.g`) rests on an argument written in that file,
  not on a machine computation.  Its row 3^3 (SL_2(27)) is used for
  UT_3(27), where it gives the two expected systems; its row 3^{1+2}_+
  (SU_3(3)) was needed only to discard candidates whose Out_S(E) is not
  conjugate to the Sylow 3-subgroup of SU_3(3).
* **Rule R3a** of Stage 1a (a single candidate essential subgroup which is
  normal in S), which for the order 3^8 was confirmed by a separate
  closure computation, did not reject any of the groups of the first campaign.
* **Seven groups without Stage 2.**  For seven groups which survive Stage 1b the enumeration is not feasible, because Aut(S) is too
  large: UT_3(9) x 3^3 and six groups 3^5 x P and 3^4 x P^ of rank 7.  They are excluded by separate arguments (see the paper).
* **Syl_3(Alt(21))** has an elementary abelian candidate of order 3^7 with Out_S(E) of order 9, whose automizers are subgroups of GL_7(3).
  They were classified by hand (32 classes, `validation/known4_a6/README.md`, hook `scripts/e3std7.g`).

## Checks

* The package tests (`tst/testall.g`) pass with version 1.2.1, and Stage 2
  for seven groups of order 3^8 with 103 fusion systems gives the stored
  systems (`validation/registry_recheck_38.txt`).
* The group with fusion systems among the groups of rank 2 is the group of
  maximal class with the abelian maximal subgroup C_81 x C_81.  The
  corresponding groups of order 3^5 and 3^7 (maximal subgroup C_9 x C_9,
  C_27 x C_27; SmallGroup(3^5,26) and SmallGroup(3^7,386)) carry the same
  seven systems, and as for the order 3^9 the other two groups of maximal
  class with such a maximal subgroup carry none
  (`validation/maxclass_3_5_3_7.txt`); this is the family of the
  classification of Diaz, Ruiz and Viruel for the 3-groups of maximal class.
* The Sylow 3-subgroups of known groups above.
* For 40 of the 52 groups Stage 2 was repeated with a different choice of random elements, with the same result; the other checks of the
  second campaign are in `validation/` and in the paper.

## Files

* `PROGRESS_LOG.md`  the log of the second campaign with its progress table (the table is written by `scripts/progress.py`).
* `HELPERS.md`  how three helper sessions computed parts of the families, and how their results were checked.
* `RESULTS.md`  the systems found (generated by `scripts/summary.py`).
* `data/groups/`  the families of groups (see above); for a family treated
  in units only the groups which survive Stage 1a are written here
  (`scripts/finish_units.sh`), with their indices in the family;
  `known.txt`, `known_names.txt`: Sylow 3-subgroups of known groups.
* `data/grps39_class_matrix.g`  the parents of all families, from GRPS39.
* `data/stage1a/`, `data/stage1b/`  the results of Stage 1a and 1b per family
  (the formats of `../order38`, with the index of the group in its family);
  for a family treated in units, `data/stage1a/<family>/u<j>.txt.gz` holds
  the Stage 1a lines of unit j (`work/<family>/units.txt`, written by
  `scripts/units.py`, says which parents and ages it covers) and
  `u<j>_codes.txt` the codes of its survivors.
* `data/stage1a/<family>/imported_units.txt`, `logs/verify_units.txt`  the
  units computed by the helper sessions, and the recomputation of a sample
  of their groups here.
* `data/stage2.txt`  Stage 2: `label;number of systems;ms;descriptions`.
* `data/systems/<label>.g`  the systems with generators.
* `data/summary.txt`  one line per family (written by `scripts/assemble.py`).
* `data/gl6_27_table.g`  the table for Out_S(E) of order 27.
* `data/borels/`  lists of Borel subgroups computed beforehand (see above).
* `logs/`  the logs of Stage 2 (`stage2_<label>.log`, the checkpoints and
  result lines) and of the runs; `logs/unfinished/`: the first run for
  Syl_3(Alt(21)), which was stopped.
* `validation/`  the checks, and the notes on the reductions of the large families; `validation/paper39/`: the computations for the paper
  (invariants of the groups, the groups S(a,b,c), numbers in GRPS39).
* `pclass2/`  the groups of p-class 2: the theory (`notes.md`), the fibre products (`fibre.g`), the
  groups of order at most 3^7 (`small_orders.g`).
* `r3c3_122/`, `r6c3_9302/`, `r7c3_notes.md`  the descendants of SmallGroup(3^6,122) and SmallGroup(3^7,9302) and the family r7c3,
  which needed programs of their own.
* `scripts/`:

| script | purpose |
|--------|---------|
| `common.g` | the families, groups from codes |
| `generate.g`, `generate_special.g`, `known_groups.g` | the groups |
| `stage1a.g`, `run_stage1a.sh`, `run_stage1a_wd.sh` | Stage 1a (parallel, resumable; `_wd`: with a watchdog) |
| `stage1b.g`, `run_stage1b.sh`, `run_stage1b_par.sh` | Stage 1b (`_par`: in parallel) |
| `stage2.g`, `run_stage2.sh`, `run_stage2_par.sh` | Stage 2 (one process per group, memory and time limits, checkpoints; `_par`: several groups at a time) |
| `follow.sh`, `run_campaign_rank2.sh`, `run_campaign2.sh`, `finish_campaign2.sh` | the order in which the families were run |
| `extraspecial.g` | Aut(3^{1+2n}_+) |
| `aut_heisenberg27.g` | Aut(UT_3(27)) |
| `gl6_27_tables.g`, `tables27.g` | the table for Out_S(E) of order 27; the exclusion of 3^{1+6}_+ |
| `assemble.py`, `summary.py`, `scope_table.py`, `update_readme.py` | collecting the results, `RESULTS.md`, the tables of this file |
| `borels_goursat.g` | the classes of 3'-subgroups of Q1 x C, C a central elementary abelian 2-group (Goursat) |
| `borelfree.g` | a necessary condition from the extension axiom which needs no Borel subgroups (experimental) |
| `units.py`, `unit1a.g`, `run_units.sh`, `finish_units.sh` | the large families: generation and Stage 1a in units of about 3000 groups (resumable, watchdog), the survivors |
| `excluded_parents.txt` | parents whose descendants anupq cannot compute |
| `campaign3.sh`, `campaign3_queue.txt`, `follow3.sh`, `run_family.sh` | the second campaign: the queue of families, Stage 1b and Stage 2 after Stage 1a |
| `run_known_chain.sh` | Stage 2 for the groups `known.5`, `known.6` |
| `progress.py`, `status.sh` | the progress table of this file, the state of the runs |
| `restart.sh` | restarting all runs after the machine was restarted |
| `import_helpers.sh`, `verify_units.py` | importing the units of the helper sessions, recomputing a sample |
| `pattern32.g`, `pattern32_check.g`, `rerun_incomplete.sh` | the fusion-pattern test for abelian candidates with Out_S(P) = 3^2, its check, Stage 2 again for the INCOMPLETE results |
| `profile1a.g` | timing of Stage 1a for a family |

## Reproducing

GAP 4.13 or later with the packages anupq (with its program `pq`), sglppow,
autpgrp and the packages needed by `../order38`.  In this directory:

    gap -q -b -l ";../../gap" scripts/generate.g -c 'FS39_Generate( 2, 7 ); QUIT;'      # one family
    sh scripts/run_stage1a_wd.sh 2 7 3        # Stage 1a, 3 processes
    sh scripts/run_stage1b.sh 2 7
    sh scripts/run_stage2.sh 2 7
    python3 scripts/assemble.py; python3 scripts/summary.py > RESULTS.md

A large family (the second campaign), here rank 3 and p-class 5:

    sh scripts/run_units.sh 3 5 3             # generation and Stage 1a in units, 3 processes
    sh scripts/finish_units.sh 3 5            # the survivors: data/groups/r3c5.txt, data/stage1a/r3c5.txt
    sh scripts/run_stage1b_par.sh 3 5; sh scripts/run_stage2_par.sh 1 3:5

Memory: a GAP process of Stage 1a stays below 0.5 GB (limit 2 GB), the
processes of Stage 1b and Stage 2 have a limit of 4 GB; with three Stage 1a
processes and one other the machine (16 GB) was never short of memory.
All processes of a session share one memory cgroup, of 13.35 GiB in this
session and in the helper sessions (`memory.limit_in_bytes` 14338273280,
checked on 15 December 2026); the kernel kills the largest process when the
sum reaches it, whatever the `-o` limits of the GAP processes.
