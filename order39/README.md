# Saturated fusion systems on groups of order 3^9

Saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on **some families**
of the 5 937 876 645 groups of order 3^9 = 19683, computed with the GAP
package FusionSystems (`../gap/pkg/FusionSystems`, version 1.2.1) and the
pipeline of the classification for the order 3^8 (`../order38`): a cheap
reduction (Stage 1a), tests with the automorphism groups (Stage 1b) and the
enumeration of Parker and Semeraro (Stage 2).

There is no complete classification here, and none is in reach by this
method: Stage 1a alone needs one to five seconds per group.  The groups of order
3^9 were enumerated by D. Burrell; his GAP package GRPS39
(<https://github.com/davidburrell/GRPS39>) sorts them by rank, p-class,
parent and age and gives access to 203 045 160 of them through a
descendants library archived on Zenodo.

## Result

The numbers of groups of order 3^9 by rank (minimal number of generators)
and p-class (the length of the lower exponent-3 central series), from the
metadata of GRPS39; the families treated here are in bold face:

<!-- scope:begin -->
| rank \ p-class | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | all |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 |  |  |  |  |  |  |  |  | **1** | 1 |
| 2 |  |  | **11** | **1419** | **11051** | **4126** | **984** | **8** |  | 17599 |
| 3 |  | **1** | 88957516 | 2781287 | 126766 | **3990** | **25** |  |  | 91869585 |
| 4 |  | 66667 | 248989396 | 14849264 | 27607 | **50** |  |  |  | 263932984 |
| 5 |  | 3676421905 | 684890930 | 518018 | **79** |  |  |  |  | 4361830932 |
| 6 |  | 1220110640 | 113021 | 110 |  |  |  |  |  | 1220223771 |
| 7 |  | 1713 | 47 |  |  |  |  |  |  | 1760 |
| 8 |  | **12** |  |  |  |  |  |  |  | 12 |
| 9 | **1** |  |  |  |  |  |  |  |  | 1 |
| all | 1 | 4896600938 | 1022950921 | 18150098 | 165503 | 8166 | 1009 | 8 | 1 | 5937876645 |
<!-- scope:end -->

These are

* all 17 599 groups of rank 2,
* all 9 184 groups of p-class at least 6 (of rank 2, 3 or 4, and the cyclic
  group),
* the groups of rank 5 and p-class 5, of rank 6 and p-class 4 (109 of the
  110 groups are decided, see below), of rank 3 and p-class 2 (one group),
  of rank 8 and the elementary abelian group,

21 868 groups in all, 0.00037 per cent of the groups of order 3^9.

**Among these groups exactly one is known to carry saturated fusion systems
F with O_3(F) = 1 and O^3(F) = F**: the group `r2c8.3`, of maximal class
with the abelian maximal subgroup C_81 x C_81 (the first descendant of order
3^9 of SmallGroup(3^8,2221)).  It carries seven such systems, all with
Out_F(S) = C_2 x C_2.  505 groups survive Stage 1a, 247 of these survive
Stage 1b, and Stage 2 finds no system on 245 others.  One group is not
decided: for `r6c4.8` (rank 6, p-class 4, |Aut(S)| = 112791059689052160)
the list of the Borel subgroups (the classes of 3'-subgroups of
Aut(S)/O_3(Aut(S)), a group of order 97044480 = 4 |GL_4(3)| with the derived
subgroup SL_4(3)) was not finished after 100 minutes.  So the statement is
proved for 21 867 groups, and all families except that of rank 6 and
p-class 4 are complete.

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
| r6c4 (rank 6, p-class 4) | 110 | 14 | 12 | 11 of 12 | 0 |  | 0.1 |
| r8c2 (rank 8, p-class 2) | 12 | 0 | 0 | 0 of 0 | 0 |  | 0.0 |
| r9c1 (rank 9, p-class 1) | 1 | 0 | 0 | 0 of 0 | 0 |  | 0.0 |
| total | 21868 | 505 | 247 | 246 of 247 | 7 | on 1 groups | 7.7 |
<!-- families:end -->

(Stage 1a took 7.9 CPU hours in all, Stage 1b 0.4 and Stage 2 3.6, of which 1.4 for the
group `r6c4.60`.)

`RESULTS.md` lists the systems, `data/systems/` has their generators.

### Sylow 3-subgroups of known groups

Four groups outside these families were treated one by one, as a test of
the method on groups of this order (`data/groups/known.txt`):

| group | rank, p-class | Stage 2 | systems | presumably the systems of |
|---|---|---|---:|---|
| `known.1`: Syl_3(PSp_6(3)) | 3, 5 | 16 Borel subgroups, 7 minutes | 3 | PSp_6(3) (Out_F(S) of order 4, three classes of essential subgroups of order 3^8), PSp_6(3).2 (order 8), Co_1 (order 8, a further class of essential subgroups of order 3^7) |
| `known.2`: Syl_3(Omega_7(3)) = Syl_3(Fi_22) = Syl_3(2E6(2)) | 3, 5 | 16 Borel subgroups, 30 minutes | 6 | Omega_7(3), Fi_22, 2E6(2) (Out_F(S) of order 4; 3, 4, 5 classes of essential subgroups of order 3^8) and their extensions by an automorphism of order 2 (Out_F(S) of order 8) |
| `known.3`: UT_3(27) = Syl_3(PSL_3(27)) | 6, 2 | 84 Borel subgroups, 2 minutes | 2 | PSL_3(27) (Out_F(S) = C26 x C26, Out_F(E) = GL_2(27) for the two elementary abelian subgroups E of order 3^6), PSL_3(27).2 (the graph automorphism) |
| `known.4`: Syl_3(Alt(21)) | 5, 3 | not done (see below) | | |

The identifications in the last column are by the structure of the systems
(the number of classes of essential subgroups, the automizers, Out_F(S)) and
by the count; the fusion systems of the groups were not constructed.  For
the first group the count agrees with the classification of the saturated
fusion systems on a Sylow 3-subgroup of Co_1, which is isomorphic to a
Sylow 3-subgroup of PSp_6(3) (M. van Beek, Exotic fusion systems related to
sporadic simple groups; quoted from memory, the paper could not be consulted
from the environment of this computation).  For the second and the third
group the result was not compared with the literature; the systems found
are as many as the known groups provide.

## Where the groups come from

The library data of GRPS39 (Zenodo, doi:10.5281/zenodo.21731387) could not be
downloaded in the environment of this computation (the host zenodo.org was
not reachable), so the package itself was not used.  Its metadata, which
are in the repository of the package, give for every rank and p-class the
parents (groups of order 3^k, k <= 8, by their numbers in the SmallGroups
library and in sglppow) and the numbers of their immediate descendants of
order 3^9 (`data/grps39_class_matrix.g`, converted from
`gap/class_matrix_39.g`).  The families treated here were computed from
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

The 12 groups of rank 8 (not provided by GRPS39), the cyclic and the
elementary abelian group are written down directly
(`scripts/generate_special.g`).  The 47 groups of rank 7 and p-class 3 were
not obtained: anupq did not finish for their parents in half an hour.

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
  1.2.1, `../gap/pkg/FusionSystems/CHANGES.md`).  The complete saturation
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
  twice as large, neither way came to an end.
* The systems are stored with generators (`data/systems/<label>.g`,
  `FS39_SystemFromData` in `scripts/stage2.g`), as for the order 7^6.

## What is not covered, and why

* **The other families.**  Stage 1a needs 1.1 to 1.6 seconds per group for
  the groups of rank 2, 3 and 4 and 2 to 5 seconds for the ranks 5 and 6
  (one core); between 7 and 50 per cent of the groups of rank at least 3
  survive it, and Stage 1b and Stage 2 then need between a few seconds and
  85 minutes per group.  The families of p-class 5 not treated, of rank 4
  (27 607 groups) and rank 3 (126 766 groups, among them the Sylow
  3-subgroups of PSp_6(3) and Omega_7(3)), would take about 12 and 50 CPU
  hours for Stage 1a alone; the families of
  p-class 2, 3 and 4 have between 66 667 and 3.7 * 10^9 groups, except the
  two of rank 7 (1713 and 47 groups), for which the groups were not
  obtained (anupq did not finish for the parents of the 47 groups in half
  an hour, and the 1713 are the descendants of step size 2 of the
  elementary abelian group of order 3^7).
* **The group `r6c4.8`** is not decided (see the result above).
* **The library of GRPS39** was not used (see above), so the groups are
  identified by their parents and their position among the descendants
  computed by anupq, not by GRPS39 numbers.
* **Syl_3(Alt(21))** is not done: it has an elementary abelian candidate
  of order 3^7 with Out_S of order 9, whose automizers are subgroups of
  GL_7(3), and a candidate of order 3^7 with |Out(P)| = 1164533760; there
  are no tables for them, the generic search of the package does not reach
  them, and with the remaining candidates one Borel subgroup already has
  3^12 automizer assignments to test.  The run was stopped
  (`logs/unfinished/`).
* **Proofs by hand.**  The table for Out_S(E) of order 27
  (`scripts/gl6_27_tables.g`) rests on an argument written in that file,
  not on a machine computation.  Its row 3^3 (SL_2(27)) is used for
  UT_3(27), where it gives the two expected systems; its row 3^{1+2}_+
  (SU_3(3)) was needed only to discard candidates whose Out_S(E) is not
  conjugate to the Sylow 3-subgroup of SU_3(3).
* Rule R3a of Stage 1a (a single candidate essential subgroup which is
  normal in S), which for the order 3^8 was confirmed by a separate
  closure computation, did not reject any of the groups treated here.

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
* The three Sylow 3-subgroups of known groups above.

## Files

* `RESULTS.md`  the systems found (generated by `scripts/summary.py`).
* `data/groups/`  the families of groups (see above; `r4c5.txt`, the 27 607
  groups of rank 4 and p-class 5, was generated but not treated);
  `known.txt`, `known_names.txt`: Sylow 3-subgroups of known groups.
* `data/grps39_class_matrix.g`  the parents of all families, from GRPS39.
* `data/stage1a/`, `data/stage1b/`  the results of Stage 1a and 1b per family
  (the formats of `../order38`, with the index of the group in its family).
* `data/stage2.txt`  Stage 2: `label;number of systems;ms;descriptions`.
* `data/systems/<label>.g`  the systems with generators.
* `data/summary.txt`  one line per family (written by `scripts/assemble.py`).
* `data/gl6_27_table.g`  the table for Out_S(E) of order 27.
* `data/borels/`  lists of Borel subgroups computed beforehand (see above).
* `logs/`  the logs of Stage 2 (`stage2_<label>.log`, the checkpoints and
  result lines) and of the runs; `logs/unfinished/`: the run for
  Syl_3(Alt(21)) which was stopped.
* `validation/`  the checks listed above.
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
| `assemble.py`, `summary.py`, `scope_table.py` | collecting the results, `RESULTS.md`, the tables of this file |

## Reproducing

GAP 4.13 or later with the packages anupq (with its program `pq`), sglppow,
autpgrp and the packages needed by `../order38`.  In this directory:

    gap -q -b -l ";../gap" scripts/generate.g -c 'FS39_Generate( 2, 7 ); QUIT;'      # one family
    sh scripts/run_stage1a_wd.sh 2 7 3        # Stage 1a, 3 processes
    sh scripts/run_stage1b.sh 2 7
    sh scripts/run_stage2.sh 2 7
    python3 scripts/assemble.py; python3 scripts/summary.py > RESULTS.md

Memory: a GAP process of Stage 1a stays below 0.5 GB (limit 2 GB), the
processes of Stage 1b and Stage 2 have a limit of 4 GB; with three Stage 1a
processes and one other the machine (16 GB) was never short of memory.
