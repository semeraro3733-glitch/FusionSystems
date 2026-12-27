# r4c3 and r5c3: how the two families are reduced and computed (facts)

Compiled on 13 December 2026, 16:40-17:25 UTC, for the addendum in announcement form; later additions carry their
time (the last at 21:40 UTC).  Paths are relative to
`order39/`.  Plain text, no LaTeX.  Every statement is copied or condensed from the file cited next to it.

Conventions.  [final]: no longer changes.  [changing]: a snapshot of a running computation.  "My count": derived by me
from the data files named, not stated in a source.  Running counts are from the progress table of `README.md`
(between the progress markers), "Last update: 13 December 2026, 17:12 UTC" (commit 4073d05e; earlier tables
differ, see section 6).  README log entries are cited by their heading ("README, 13 December 15:05 UTC"), since
their line numbers move as entries are added at the top.  The groups of these families with saturated fusion
systems F with O_3(F) = 1 and O^3(F) = F found so far (25 December, 08:06 UTC) are S_1 = p9.118925, isomorphic to
known.4 = Syl_3(Alt(21)), with 72 systems, and S_2 = p9.119983, with 13 (section 4), and S_3, ..., S_34 (section 4a):
S_3 = p9.89817, S_28 = p9.89816, S_29 = p9.90082 and S_30 = p9.90184 (parent 2187#9109), S_25 = p9.119950, S_26 = p9.119975, S_27 = p9.118932, S_31 = p9.118625 and S_32 = p9.118929 (parent 2187#9107, as S_1
and S_2), all in part 8, S_4, ..., S_24 (parent 2187#6576, part 6), and S_33 = p3.20223 and S_34 = p3.20218 (parent
3^8#1379028, part 7, family p3).  Every other "systems" entry for these families in the table
is 0 or "no systems".  [changing]  (Until 14 December this sentence named only p9.118925, added 13 December 21:40 UTC.)

## 0. Setting and pipeline

* S has order 3^9 and 3-class 3; its parent Q = S/P_2(S) has 3-class 2, so |P_2(S)| = 27, 9, 3 for |Q| = 3^6, 3^7,
  3^8.  S = Q*/U (Q* the 3-covering group, M the multiplicator, N the nucleus, U allowable, U + N = M); G_M is the
  image of Aut(Q) in GL(M) (`validation/c3gen/notes.md`, "Notation"; `validation/c3p3/notes.md`, introduction).
* The stages (`README.md`, section "Method"): Stage 1a (candidates for essential subgroups; rules (R3), (R3'),
  (R3a)); the prefilter of Stage 1b (`scripts/pattern32.g`, `scripts/e34.g`, the characteristic-subgroup test, and
  from 13 December 16:25 UTC `scripts/sl29.g`); Stage 1b (Aut(S); rule (R6)); Stage 2 (the FusionSystems package,
  one Borel subgroup at a time).
* Filters before the stages, run on one group per isomorphism class through an orbit ladder whose orbit count is
  checked against the number of descendants ("COUNT OK"): the Z-mover filters for 729#425
  (`validation/r4c3_425/ladder/enum425.c`) and for 729#469, #453, #440 (`validation/r4c3_big/enum39.c`); the
  U-level ("tier 1") filters `validation/c3gen` (|P_2(S)| = 9, codimension 2) and `validation/c3p3` (|P_2(S)| = 3,
  codimension 1).  What they leave forms the families q425, q469, q453, q440, p9 and p3, which go through the stages.

## 1. Partition by parent  [final]

Sources: `validation/c3plan/byorder.out`, lines 6-14.  The per-parent counts are my tabulation of
`data/grps39_class_matrix.g`, which reproduces every subtotal of byorder.out.

r4c3 (rank 4): 17 479 parents, 248 989 396 groups (byorder.out line 6).  By order of the parent (lines 7-9): 729: 6
parents, 178 329 774 groups; 2187: 281 parents, 68 652 567 (max 12 715 279); 6561: 17 192 parents, 2 007 055
(max 24 708).

| part | parents | P_2(S) | groups | treated by |
|---|---|---|---|---|
| 1 | order 3^8, Stage 1a units 1-447: 9 973 (my count) | 3 | 1 341 000 (my count) | Stage 1a |
| 2 | order 3^8, units 448-670: 7 220 | 3 | 666 055 | c3p3, then p3 |
| 3 | 729#416, #419 (units 671-767) | 27 | 44 500 + 243 291 = 287 791 | Stage 1a |
| 4 | 729#425 | 27 | 117 484 863 | Z-mover filter, then q425 |
| 5 | 729#469, #453, #440 | 27 | 12 120 699 + 30 380 660 + 18 055 761 = 60 557 120 | Z-mover filter and Aut(S) lemmas, then q469, q453, q440 |
| 6 | order 3^7: 281 | 9 | 68 652 567 | c3gen, then p9 |

* The units are in `data/stage1a/r4c3_units.txt` (767 units).  Parent 6561#274983 has descendants in unit 447 and in
  units 448-670, and c3p3 treats all of them (c3p3 notes, section 4).  So 9 973 + 7 220 - 1 = 17 192.
* Sum: 1 341 000 + 666 055 = 2 007 055; + 287 791 = 2 294 846; + 117 484 863 = 119 779 709; + 60 557 120 =
  180 336 829; + 68 652 567 = 248 989 396.  **It adds up.**
* Cross-checks: 287 791 + 117 484 863 + 60 557 120 = 178 329 774 (order 729).  117 484 863 + 60 557 120 + 68 652 567
  = 246 694 550, "the 246694550 descendants of the other 285 parents of order 3^6 and 3^7" (README, r4c3 row;
  285 = 4 + 281).

r5c3 (rank 5): 4 280 parents, 684 890 930 groups (byorder.out line 10).  There is no parent of order 3^6 (lines
11-12).

| part | parents | P_2(S) | groups | treated by |
|---|---|---|---|---|
| 7 | order 3^8: 4 255 (max 78 732 groups) | 3 | 100 451 014 | c3p3, then p3 |
| 8 | order 3^7: 25, 2187#9093-#9140 (max 328 132 998) | 9 | 584 439 916 | c3gen, then p9 |

* Sum: 100 451 014 + 584 439 916 = 684 890 930.  **It adds up.**  Both families together: 248 989 396 + 684 890 930
  = 933 880 326, the number of groups excluded in `writeup/scope39_draft.tex` (line 6).
* Special parents: 2187#6576 (12 715 279 groups, the largest of part 6) and 2187#6010 (1 950 121).  The six parents
  with dim N = 8 or 9 (6479, 7128, 6010, 6477, 6044, 6576) need `lev0.c` (c3gen notes, section 5).

## 2. The parts

### Part 1: r4c3, |P_2(S)| = 3, Stage 1a units 1-447 (1 341 000 groups)
* (a) No reduction: Stage 1a, the prefilter, Stage 1b and Stage 2, as in the other families.  (b) What is left is
  the Stage 1a survivors.  (c) Units of 3000 groups: helper B did units 1-223, helper A units 224-447, and follow
  loops run Stage 1b and 2.
* (d) Helper A: "With this report A's whole r4c3 block is recorded: units 224-447 and 671-767, with 321 Stage 1a
  records, 138 Stage 1b records and 22 337 survivors of Stage 1a" (README, 9 December 06:50 UTC).  My count over
  these 138 Stage 1b records (`data/helpers/r4c3.txt`): 22 337 lines, 0 survivors.  [final]
* (d) Helper B: "B's r4c3 units 1-223 are complete: 54908 Stage 1a survivors, 90 Stage 1b survivors, 90 Stage 2
  results, all with 0 systems" (README, 13 December 15:05 UTC).  All are recorded since B's reports seq 7-11
  (ingested 13 December 19:05 UTC, 0 differences with the lines computed here): 223 Stage 1a records (669 000
  groups, 54 908 survivors, 0 errors), 201 Stage 1b records listing 90 survivors, and 23 Stage 2 records; every
  unit of 1-223 with a Stage 1a survivor has its Stage 1b record (`data/helpers/r4c3.txt`).  [final]
* (d) B's two INCOMPLETE groups, r4c3.246994975 and r4c3.246995025, are decided by the transvection rule (section
  3.6; README, 8 December 18:00 UTC).  Their result logs read "r4c3.246994975;0;24226;" and
  "r4c3.246995025;0;27949;" (`logs/stage2_r4c3.<idx>_result.log`): 0 systems.  [final]
* (d) The r4c3 row of the table (parts 1-3): Stage 1a done 1262846, survive 1a 46335, survive 1b 79, Stage 2 79,
  systems 0, "Stage 1a running (66.2%)" [changing].  The percentage is the Stage 1a groups recorded over n - nsub,
  nsub = descendants of the parents handled by filters plus the groups of finished c3p3 units (`scripts/progress.py`,
  lines 227, 251).  My split of 1 262 846 groups / 46 335 survivors: units 1-223, 294 000 / 23 992; 224-447,
  672 000 / 22 337; 667-670 (helper C), 9 055 / 6; 671-767, 287 791 / 0.

### Part 2: r4c3, |P_2(S)| = 3, units 448-670 (7 220 parents, 666 055 groups)
* (a) The U-level filter in codimension 1: Lemma R3Z, decided by the tier-1 tests (section 3.4;
  `validation/c3p3/notes.md`, sections 1-4).  It runs on `parents3_r4c3_C.txt` from 8 December 23:52 UTC (section 4).
* (b) The residual U become the groups of family p3: 1 409 so far (table, r4c3 row).  [changing]
  * [final, 25 December] 1 881 groups from 373 parents (`units3s_manifest.txt`, parents in `parents3_r4c3_C.txt`;
    the same from the `res3x_6561_<id>.txt` files).
* (c) One U per Aut(Q)-orbit, so one group per isomorphism class, with COUNT OK for each parent; then `mkunits3s.py`,
  `run3s.sh`, `helper_follow.sh p3`.  A unit counts as done once all its parents are COUNT OK (section 4).
* (d) "129 of 223 units done, 1409 groups left over so far" (table).  [changing]  My count at about 16:40 UTC: 3 712
  of the 7 220 parents done.
* Before the switch, helper C ran Stage 1a on units 667-670: "6 survivors in u667, all rejected in Stage 1b by
  `scripts/e34.g`" (README, 9 December 08:25 UTC).  Rank-4 validation on 12 parents: "79 of the 5 271 groups (1.5%)
  are left over, against 176 Stage 1a survivors in A's units" (c3p3 notes, section 3).

### Part 3: r4c3, 729#416 and 729#419 (287 791 groups)
* (a) No reduction.  These parents were excluded on 2 December and taken up on 8 December
  (`scripts/late_parents.txt`: #416 is in units 671-685, #419 in units 686-767).  (b), (c) Stage 1a, by helper A.
* (d) "all 97 units of 729#416 and #419 (u671-u767, 287 791 groups): no Stage 1a survivor" (README, 8 December
  17:45 UTC).  Finished, with no systems.  [final]

### Part 4: r4c3, 729#425 (117 484 863 groups) -> q425
* (a) Reductions (`validation/r4c3_425/notes.md`).  The Z-mover filter, with bits 1 (G1 fails; such groups are
  kept), 2 II.0, 4 II.2(i), 8 II.2(ii), 16 II.3, 32 I.2-3, 64 I.2-4: "Mask 0: no such F" (section "State of the
  reduction (8 December 2026, 01:35 UTC)"); proof: the case list of section 3.1.  Version 2: "writing it up found a
  gap in test II.2(ii) (case A.2*), fixed in version 2 of the filter" (notes, lines 8-9); the rerun leaves the same
  425 047 survivors.  Lemma II.0 removes mask 2; the refinement of I.2-4 (version 3) and the transvection lemma
  (version 4) are in section 3.2, the characteristic-subgroup test before Stage 1b in section 3.6.
* (b) [final] 117 484 863 orbits, the number of descendants.  425 047 survivors: mask 8: 124 980, 2: 91 890,
  1: 84 119, 64: 74 237, 16: 34 111, 4: 5 868, several bits: 9 842 ("State of the reduction", "Enumeration"; each
  single-bit count is of the groups with that bit only, and a group with several bits is counted once, under
  "several bits").
  425 047 - 91 890 (Lemma II.0) = 333 157 = q425, in 112 units of 3000.  Versions 3 and 4 set 28 743 + 45 494 =
  74 237 of these to mask 0; the units write "reject" lines for them without computing, so "258 920 are left for
  Stage 1a" (README, 9 December 02:25 UTC).
* (c) Stage 1a and the Stage 1b prefilter run in one process (`unit425b.g`, from 8 December 20:47 UTC).  Stage 1b
  and 2 run in the follow loop, and from 13 December 17:00 UTC on three side workers (README, 13 December 17:00 UTC).
* (d) "Stage 1a 60 of 112 units done, 177157 of 333 157 groups treated, 12272 survive; Stage 1b 10121 done, 1770
  survive; Stage 2 1677 done, no systems" (table).  [changing]
  * Units done (my reading of the unit records): 1-8 (helper B), 61-94 (helper C), 95-112 (here).  Units 9-60 are
    open: "helper C, whose units are finished, takes units 60 down to 41 of helper B's list; helper B keeps units
    1-40" (README, 13 December 15:05 UTC).
  * q425.201465 and q425.201784 (helper C, unit 68): the hyperfocal bound decides the trivial Borel subgroup (section
    3.5).  The other Borel subgroups are "in Borel subgroups 2 of 16 and 2 of 5 after 70 minutes" (README,
    13 December 16:50 UTC).  There are no result logs yet (my check of `logs/`).  Update 21:40 UTC:
    `logs/stage2_q425.201784_result.log` is "q425.201784;0;2293364;" (0 systems, written 18:35 UTC); q425.201465 has
    finished 6 of its 16 Borel subgroups, 0 systems so far (`validation/q425_trivial_borel/stage2_201465.log`).
    Update 14 December 03:51 UTC: q425.201465 has finished all 16 Borel subgroups with 0 systems (3 of them skipped
    by the bound of `hypbound2.g`); `logs/stage2_q425.201465_result.log` is "q425.201465;0;5679745;"
    (`validation/q425_trivial_borel/notes.md`, last section).
* (e) Update 14 December 19:00 UTC, table of README.md "Last update: 14 December 2026, 18:56 UTC": "Stage 1a 112 of
  112 units done, 333157 of 333 157 groups treated, 27190 survive; Stage 1b 27190 done, 2914 survive; Stage 2 2914
  done, no systems".  So part 4 is finished, with no systems.  [final]  My checks: `logs/stage2_unfinished.txt` has
  no q425 line; none of the 1841 result logs `logs/stage2_q425.*_result.log` here is INCOMPLETE or has k > 0 (the
  other 1073 groups are in the S records of the helpers, `data/helpers/q425.txt`).

### Part 5: r4c3, 729#469, #453, #440 (60 557 120 groups) -> q469, q453, q440
* (a) Reductions (`validation/r4c3_big/notes.md`; lemmas in sections 3.1, 3.3): the Z-mover filter, with cases A,
  B0 and B (sections "Lemmas", "The configurations of a Z-mover", "The rules", "The tested configurations
  (filt39.h)"; `cases39.g` finds "no configuration left open"); Lemma U, for #440 orbit 2; (A0), (A1), Lemmas N, P,
  T469 and #440 M4 (alpha)/(beta), which exclude the groups with Aut(S) a 3-group, except the #453 groups with the
  M1 bit 4.
* (b) The table of the notes' introduction ("Status (8 December 2026, 06:30 UTC)").  [final]

| parent | orbit (length) | descendants | filter survivors | Aut(S) a 3-group, excluded | left |
|---|---|---|---|---|---|
| 729#469 | one (40) | 12 120 699 | 50 424 | 49 106 | 1 318 (q469) |
| 729#453 | 1 (8) | 6 122 942 | 18 595 | 9 492 | 9 103 (q453; 1 310 with the M1 bit 4) |
| 729#453 | 2 (32) | 24 257 718 | 23 154 | 20 964 | 2 190 (q453) |
| 729#440 | 1 (4) | 1 840 263 | 19 332 | 16 248 | 3 084 (q440) |
| 729#440 | 2 (36) | 16 215 498 | 22 704 | - | 0 (Lemma U) |
| total | | 60 557 120 | 134 209 | 95 810 | 15 695 |

* Arithmetic: 134 209 - 22 704 = 111 505; 111 505 - 95 810 = 15 695 = 1 318 + 11 293 + 3 084.
* The 3'-parts of |Aut(S)| of the groups left ("Counts"): q469 "2: 1 195, 4: 103, 8: 16, 16: 3, 32: 1"; q453 "1 (M1
  bit 4): 657, 2: 8 948, 4: 1 411, 8: 228, 16: 39, 32: 7, 64: 3"; q440 "2: 2 844, 4: 231, 8: 9".
* (c) Units of 500 (`units469p` u1-u3, `units453p` u1-u23, `units440p` u1-u7); Stage 1a `unit39.g`, Stage 1b/2
  `helper_follow.sh q<PID>` ("Ladder, enumeration and units"); side workers on the Stage 1b/2 backlogs of q453 (from
  16:45 UTC) and q469 (from 17:00 UTC) (README, 13 December 16:50 and 17:00 UTC).  |Aut(S)|_{3'} comes from the
  ladder; of the autpgrp check the notes say "the result will be recorded here" (line 391), and it is not.  My count
  over `validation/r4c3_big/aut/*_u*.txt`: 111 505 lines, none with column 4 different from column 5 (`aut/log.txt`:
  "all workers finished Tue Dec 8 19:32:20 UTC 2026").
* (d) Table: q469 "Stage 1a 3 of 3 units done, 1318 groups treated, 1318 survive; Stage 1b 707 done, 136 survive;
  Stage 2 122 done, no systems" [changing]; q453 "Stage 1a 21 of 23 units done, 11096 groups treated, 7543 survive;
  Stage 1b 2191 done, 181 survive; Stage 2 177 done, no systems" [changing]; q440 "Stage 1a 7 of 7 units done, 3084
  groups treated, 493 survive; Stage 1b 493 done, 0 survive", so q440 is finished, with no systems [final].
* (e) Update 14 December 19:00 UTC, table of README.md "Last update: 14 December 2026, 18:56 UTC": q469 "Stage 1a 3
  of 3 units done, 1318 groups treated, 1318 survive; Stage 1b 1318 done, 270 survive; Stage 2 270 done, no systems";
  q453 "Stage 1a 23 of 23 units done, 11293 groups treated, 7670 survive; Stage 1b 7670 done, 513 survive; Stage 2
  513 done, no systems".  With q440, part 5 is finished, with no systems.  [final]  My checks:
  `logs/stage2_unfinished.txt` has no q469, q453 or q440 line; none of the result logs here (270 of q469, 345 of
  q453) is INCOMPLETE or has k > 0 (the other 168 of q453 are in `data/helpers/q453.txt`).

### Part 6: r4c3, |P_2(S)| = 9 (281 parents of order 3^7, 68 652 567 groups) -> p9
* (a) The U-level filter of `validation/c3gen/notes.md`: Lemma R3Z (section 1), decided by the tier-1 tests
  (section 2, table "The tests, in the order of tier1()"); ladder `ladder9.g` (`lev0.c` for dim N >= 7), `enum9.c`.
* (b) "281 of the 281 of r4c3" (table).  My count of their `res9x` files: 105 154 residual U.  [final: the three `rerun9g`
  lists, the reruns of section 5 of the c3gen notes, finished on 9 December at 00:21 UTC, `rerun9g.log`]  2187#6576: "COUNT OK: all 1856 nodes, 12715279 orbits, expected 12715279"
  (`validation/c3gen/enum9x_2187_6576.log`), 14 185 U (p9 units 138-142).  2187#6010: 1 950 121 orbits, residual
  "1 019 255 -> 24 780" after A5 and GLT (c3gen notes, line 702).
* (c) The residual U become the groups of family p9 (`setup9.g`); Stage 1a with the Stage 1b prefilter (`stage9b.g`,
  from 9 December 06:46 UTC; README, 9 December 06:50 UTC), then Stage 1b and 2.  (d) See "Families p9 and p3".

### Part 7: r5c3, |P_2(S)| = 3 (4 255 parents of order 3^8, 100 451 014 groups) -> p3
* (a), (c) As in part 2.  The parent list is `parents3_all.txt`, "with the 911 parents that have 78 732 descendants
  each first" (c3p3 notes, introduction).
* [final, 25 December] (b), (d): 23 605 groups from 2 023 parents (`units3s_manifest.txt`, parents in
  `parents3_all.txt`; the same from the `res3x_6561_<id>.txt` files).  All 4 255 parents done (c3p3 notes, section 4).
* (b), (d) "1564 of 4255 parents done (91557977 groups), 854 left over for the family `p3`" (table).  [changing]  My
  arithmetic: 2 691 parents and 8 893 037 groups remain.
* Validation (c3p3 notes, section 3): ten parents, all COUNT OK, "48 of the 152 503 groups (0.03%) are left over".
  Random-U checks against `r3zlib.g` on 6561#802121 and #267026 gave 0 mismatches.

### Part 8: r5c3, |P_2(S)| = 9 (25 parents of order 3^7, 584 439 916 groups) -> p9
* (a), (c) As in part 6.  (b), (d) "16 of the 25 of r5c3" (table).  [changing]  My reading of
  `validation/c3gen/enum9x_2187_<id>.log` (COUNT OK) and `res9x_2187_<id>.txt` at 16:58 UTC, as parent: groups ->
  residual U:
  * Done: 9093: 131 -> 0; 9094: 8 428 -> 147; 9095: 59 693 -> 757; 9099: 233 -> 0; 9109: 326 765 -> 1 621;
    9112: 47 610 -> 183; 9113: 306 672 -> 309; 9114: 130 809 -> 138; 9118: 17 096 697 -> 790;
    9121: 41 048 852 -> 874; 9128: 12 732 955 -> 10; 9131: 328 132 998 -> 777; 9134: 49 569 732 -> 915;
    9135: 98 929 998 -> 0; 9138: 12 740 694 -> 0; 9140: 4 255 662 -> 348.  Total: 565 387 929 groups, 6 869 U.
  * Not done: 9106: 937 274; 9107: 1 273 495; 9108: 631 897; 9110: 2 140 869; 9115: 3 021 414; 9116: 2 200 644;
    9117: 2 181 423; 9125: 780 735 (none of these has a log yet); 9126: 5 884 236 (running).  Total: 19 051 987.
  * 565 387 929 + 19 051 987 = 584 439 916.  README, 13 December 16:50 UTC: "2187#9126 is running and 8 parents of
    r5c3 are waiting".
  * Update, my reading at 20:40 UTC (COUNT OK lines; residual = lines of `res9x_2187_<id>.txt`; p9 units from
    `units9s_manifest.txt`): 9126: 5 884 236 -> 159 (unit 179); 9115: 3 021 414 -> 841 (unit 180); 9116:
    2 200 644 -> 418 (unit 181); 9117: 2 181 423 -> 922 (unit 182); 9110: 2 140 869 -> 330 (unit 183).  Done: 21
    parents, 580 816 515 groups, 9 539 U.  Not done: 9106, 9107, 9108, 9125, 3 623 401 groups.
    580 816 515 + 3 623 401 = 584 439 916.
  * Update, my reading at 21:25 UTC (`run9allx.log`, manifest): 9107: 1 273 495 -> 2 067 (unit 184, offset
    118 473); 9125: 780 735 -> 1 283 (unit 185, offset 120 540).  Done: 23 parents, 582 870 745 groups, 12 889 U.
    Not done: 9106 (937 274, in cand9), 9108 (631 897, in cand9), 1 569 171 groups.
    582 870 745 + 1 569 171 = 584 439 916.
  * Update, my reading at 23:05 UTC (`run9allx.log`, `enum9x_2187_<id>.log`, manifest) [final for part 8's filter]:
    9108: 631 897 -> 1 941 (114 nodes, unit 186, offset 121 823); 9106: 937 274 -> 11 691 (m = 18, 1 920 nodes,
    "complete in tier 1 925583", units 187-190 of at most 3 000 lines, offset 123 764).  Done: all 25 parents,
    584 439 916 groups, 12 889 + 1 941 + 11 691 = 26 521 U.  The family p9 then has 123 764 + 11 691 = 135 455
    groups (with the r4c3 and r3c3 residuals).
  * known.4 = Syl_3(Alt(21)) is line 452 of `res9x_2187_9107.txt` (`validation/r5c3_psu8/find_known4_9107_try1.out`:
    direct factors C_3, C3 wr C3, C3 wr C3; that first run stopped with an error after line 452, since IdGroup does
    not cover order 6561; the rerun with the fixed `find_known4.g`, `find_known4_9107.out`, scanned all 2 067 lines by
    21:43 UTC: "# lines isomorphic to known.4: [ 452 ]", so exactly one group matches), so it is p9.118925; `logs/stage2_p9.118925_result.log` is the known.4
    result (72 systems) with the label changed (`validation/c3gen/alt21/README.md`).  The candidate data of the
    production run of 9107 has the md5 of the positive-control run (b6dba89286b37f2937e87a6c81b00199).
* Special parents: 2187#9131, `enum9` in 8 chunks, COUNT OK, 777 U = p9 unit 173 (c3gen notes, section 5; README,
  9 December 06:45 UTC).  2187#9135: "98 929 998 orbits in 12 934 s, residual 0, so no groups for Stage 1a" (README,
  9 December 08:25 UTC).  2187#9093: "The descendant computation of ANUPQ fails (its subspace table is too large), so
  it went through the ladder with G_M as a permutation group ... COUNT OK, 131 orbits, all complete in tier 1, 0
  residual U" (c3gen notes, section 5).  2187#9128 and #9140 gave p9 units 177 (10 groups) and 178 (348) (README,
  13 December 16:28 and 16:50 UTC).

### Families p9 and p3
* p9 (table): "115803 groups of 159 parents): Stage 1a 154 of 178 units done, 92283 groups treated, 28612 survive;
  Stage 1b 4174 done, 105 survive; Stage 2 105 done, no systems".  "The U-level filter has done 308 of the 317
  parents (281 of the 281 of r4c3, 16 of the 25 of r5c3, 11 of the 11 of r3c3; 634400344 groups, one per isomorphism
  class; 115803 left over ...)".  [changing]
  * Check: 359 848 (r3c3) + 68 652 567 + 565 387 929 = 634 400 344.  My split of the 115 803
    (`validation/c3gen/units9s_manifest.txt`, `res9x` files): r4c3 105 154, r5c3 6 869, r3c3 3 780.
  * Units not complete (my reading; 24 units, some partly done): 11-13 (2187#6010); 157-171 (15 units of 12 r4c3
    parents: 6048, 6059, 6082, 6131, 6164, 6242, 6578, 6579, 6581, 6587, 6662, 6807); 173-178 (r5c3: 9131, 9134,
    9121, 9118, 9128, 9140).
  * The Stage 1b/2 backlog of 2187#6576 (units 138-142, "about 13300 groups through the prefilter"; README,
    13 December 15:05 UTC): "The estimate for the backlog is 39 h of CPU with the filter and 87 h without" (README,
    13 December 16:50 UTC).
* p3 (table): "2263 groups of 672 parents in 672 units; Stage 1a 583 units done, 2139 groups treated, 345 survive;
  Stage 1b 345 done, 0 survive".  [changing]  2 263 = 854 (r5c3) + 1 409 (r4c3).
  * [final, 25 December] p3 has 25 486 groups (2 396 units) = 1 881 (r4c3) + 23 605 (r5c3): Stage 1a 25 486 done,
    6 403 survive, 0 errors; Stage 1b 6 403 done, 388 survive; Stage 2 388 done (the last two, p3.21840 and
    p3.21759, on 25 December, `validation/p3_stage2/notes.md`), 136 systems, on p3.20218 and p3.20223
    (`writeup/totals39.py`).

## 3. Lemmas used only in these families

Notation: Z = P_2(S); E is essential and fully normalized; L = O^{3'}(Aut_F(E)); W = E/Phi(E); T = Out_S(E).
For 729#425: Phi = Phi(S), R = <Phi, y> (the preimage of Z(Q)), and Ahat is the preimage of the abelian maximal
subgroup A of Q.

### 3.1 Z-movers (parts 4 and 5)
Source: `validation/r4c3_425/notes.md`, "Z-movers: the case list behind the filter (8 December 2026)", paragraph
"Lemmas"; reused in `validation/r4c3_big/notes.md`, "Lemmas".
* Lemma Z.  If O_3(F) = 1, some E has L not normalizing Z (a "Z-mover") (AKO Thm I.3.5; Z char S, Z <= every E).
* Lemma Mov.  Let X be characteristic in E with Z <= X, and let 1 = X_0 <= ... <= X_k = X be characteristic in E
  with [X_i, N_S(E)] <= X_{i-1}.  Then L centralizes Z.
* Lemma C.  If g is in N_S(E) with [E, g] <= Z(E) and [Z(E), g] = 1, then g is in E.  (Rad): no g in N_S(E) \ E
  acts trivially on the factors of a characteristic series of E.  (C3): R and Phi normalize E; E cap R = C_R(Z(E)).
* Lemma P.  If G has a strongly 3-embedded subgroup and N_1, N_2 are normal in G with N_1 cap N_2 = 1, then one of
  them is a 3'-group.
* Henke, (H1)-(H3).  Let 1 <> A <= Out_F(E) be elementary abelian with |W : C_W(A)| <= |A|.  Then
  L/C_L(W) = SL_2(3^n) and W/C_W(O^3(L)) is natural; (H1) 3^n = |Out_S(E)|, and A is a Sylow subgroup; (H2)
  |[W, u]| >= 3^n for every 3-element u <> 1 of L; (H3) for n = 2 (and for n = 1 if some u has |[W, u]| = 3),
  W = N_W + T_W with N_W natural and T_W = C_W(L).
* The case list for 729#425 ends with this "Conclusion": "If S satisfies G1 and carries a saturated F with
  O_3(F) = 1, then the Z-mover is of type A.2, E = Ahat, B2(a) with k = 1 or B2(c) with rk = 1, and the
  corresponding test flags S (version 2 of the filter).  So a group of mask 0 carries no such F, and neither does a
  group whose only bits are among 2 (Lemma II.0) and 4 (B1)."  Here G1 means C_S(R) = R.
* For #469, #453 and #440 the analogue is the case split A/B0/B with the rules A01 ... Mov3 and the tested
  configurations of `r4c3_big/notes.md`; `cases39.g` finds "no configuration left open".

### 3.2 Only for 729#425 (`validation/r4c3_425/notes.md`)
* Lemma II.0 (section "State of the reduction (8 December 2026, 01:35 UTC)").  R is not essential in any saturated
  fusion system on a descendant of 729#425.  General form: let |S| = 3^9 and let E be an abelian normal subgroup of
  S with C_S(E) = E and S/E elementary abelian of order 27; then E is essential in a saturated fusion system on S
  only if S is isomorphic to UT_3(27).  Proof: O^{3'}(Aut_F(R)) = SL_2(27) on the natural module, the extension
  splits, and S would have exponent 3 and rank 6.
* Refinement of I.2-4, first step (section "Refinement of I.2-4 (9 December 2026; i24/)").  In case B2(c) with
  rk = 1, if sigma(h, .) = 0, then E is not essential.  Proof: N_S(E) = S and Out_S(E) = 3^2.  Either the Jordan
  types on W of the four subgroups of order 3 split 1 + 3, which `pattern32.g` excludes, or y acts trivially on W,
  which contradicts O_3(Out_F(E)) = 1.
* Transvection lemma (section "Refinement of I.2-4, second step (9 December 2026; i24/)").  Let E be as in test I.2-4
  with sigma(h, .) <> 0, so N_S(E) = Ahat and Out_S(E) = <t>, t = c_{r0}, of order 3.  If [W, t] has order at most
  3, then E is not essential; this always holds when |Phi(E)| = 9.  Proof: Henke gives L = SL_2(3), and its central
  involution extends to a reflection of A = Ahat/Z; Case A and Case B both give a contradiction.  `i24/refl.g`
  checks the two facts used over all 8748 reflections.

### 3.3 Only for 729#469, #453, #440 (`validation/r4c3_big/notes.md`)
* Lemma R (section "Lemmas").  Suppose L/O_{3'}(L) is simple of order divisible by a prime r, and E has a
  characteristic series with elementary abelian factors of rank at most m, where r divides no |GL_d(3)| with
  d <= m.  Then E is not essential.  Used for (T, r, m) = (3^2, 5, 3) ("Lemma Q"), (order 27, 7, 5), (3^4, 41, 7).
* Lemma U ("Lemmas").  Let E be an elementary abelian normal subgroup of order 3^6 with C_S(E) = E and
  S/E = 3^{1+2}_+.  If E is essential, then |C_E(S)| = 9.  This excludes #440 orbit 2.
* (A0), (A1) (section "Aut(S) a 3-group: Lemmas N, P and T469 ...").  If Aut(S) is a 3-group, then
  Aut_F(S) = Inn(S); for R normal in S, Aut_S(R) is self-normalizing in Aut_F(R) and in its image on any
  characteristic section.
* Lemma N (same section).  Let E be a Z-mover normal in S, Aut(S) a 3-group, and A a characteristic elementary
  abelian section of E on which Inn(E) acts trivially and Aut_S(E) acts as a group <tau> of transvections of order
  3.  Then L acts on A as <tau>.
* Same section, all with Aut(S) a 3-group: Lemma P (no Z-mover is a pure point of #453); Lemma T469 (a descendant
  of #469 has no F); #440 orbit 1, cases (alpha) and (beta) (M4 is not a Z-mover).

### 3.4 The U-level filters (`validation/c3gen/notes.md`; codimension 1: `validation/c3p3/notes.md`, section 1)
* Gautam, Theorem 3.6 (c3gen 1.1).  Let 1 = Z_0 < ... < Z_n = [S, S] be normal in S with factors of order 3.  Every
  F-essential E is F-conjugate to some E_0 = {s : [s, x] in Z_i} that is essential in the saturated subsystem
  SC_F(Z_i).
* Lemma R3Z (c3gen section 1, proof in 1.3).  "Let F be a saturated fusion system on S.  Suppose that every
  candidate E_0 (section 1.1) either fails a necessary condition (section 1.2) or has a certificate (section 1.4).
  Then Z is normal in F, so O_3(F) <> 1."  For codimension 1, c3p3 section 1: "Lemma R3Z (c3gen 1) holds as stated."
* Necessary conditions (1.2): centric, type, |E_0/Phi(E_0)| >= |T|^2, stability (kPhi, kO1).  Certificates (1.4):
  (i) Z characteristic in E_0; (iii') a characteristic chain through Z with factors of order at most 3^safe(T); (ii)
  a Mov chain.  Lemma NN covers E_0 not normal in S.
* X1, X1i, X1ia, X1ib (1.4, 2.2).  If T = 3^2, a 2-element of Aut_F(N_S(E)) normalizing E and Z acts on T with
  order 4; so if a line invariant takes some value on an odd number of the 4 lines of T, E is not essential (for E
  not normal, also rank(E) < 6, or neither 13 nor 8 divides ord3p = |Aut(S)|_{3'}).
* Lemma GC (2.1).  Let E be normal and essential, Aut(S) a 3-group.  GCnc: T abelian, not cyclic => E not essential.
  GC3, GC3t: T = C_3 and dim Omega_1(Z(E)) <= 3 (<= 2 in c3p3) or (tau - 1)^2 = 0 on it => Aut_F(E) centralizes Z.
* Lemma GCo (2.3).  If E is normal and essential with T = 3^2, 3^3 or 3^{1+2}_+, then 4, 13 or 8 divides ord3p.
* Lemma X2 (2.4).  Let T = <t> have order 3, and let W be characteristic in E with Z <= W <= Omega_1(Z(E)) and
  [W, t] = <c> of order 3.  Then Aut_F(E) normalizes Z, with one exception: c is in Z, and some 2-element of
  Aut_F(N_S(E)) acts on W as an involution z with |[W, z]| = 9, z(c) = -c and det(z on Z) = -1.  The full statement
  is in 2.4; its proof uses McLaughlin's theorem.  Tier-1 forms: X2c, X2d, X2e, X2m, X2n (in c3p3, X2e = X2d).
* kO1F (2.5).  If some tau in N_S(E) \ E has [E, tau] <= Omega_1(Z(E)) Phi(E) and [Omega_1(Z(E)), tau] <= Phi(E),
  then E is not essential.
* Lemma QF (2.5).  "Let Aut(S) be a 3-group, let P be a maximal subgroup of S and let t be in S \ P.  If
  [P, t, t] <= Phi(P), then P is not essential in any saturated fusion system on S."  It gives the tests kQ, X1F, kQn.
* A5 and GLT (2.6), for T = 3^2.  A5: if |E| = 3^5 and rank(E) = 4, E is not essential.  GLT: if 4 <= rank(E) <= 6,
  the signature of T on E/Phi(E) must be that of an admissible T0 of the GL_n(3) tables of the 3^8 project.

### 3.5 Lemmas of 13 December
* SL_2(9) and the centre (`validation/p9_6576/notes.md`, "Lemma (SL_2(9) and the centre)"; `scripts/sl29.g`, used in
  Stage 2 and in the prefilter of Stage 1b).  "Let E be an F-essential subgroup of a saturated fusion system F on S
  with E' <= Z(E), E' elementary abelian of order 9, |E : Z(E)| = 3^4, |Z(E)| = 27, an anisotropic commutator pencil
  on E/Z(E) and |N_S(E) : E| = 9.  Then O^{3'}(Out_F(E)) = SL_2(9), and N_S(E) centralizes Z(E)."
* Hyperfocal bound (`validation/q425_trivial_borel/notes.md`, "Lemma (hyperfocal bound)").  "Let F be a saturated
  fusion system on a p-group S with Aut_F(S) = Inn(S).  Let H be the normal closure in S of the subgroups
  [E, O^p(Aut_F(E))], E running over the fully normalized F-essential subgroups.  Then hyp(F) = H.  In particular,
  if H < S then O^p(F) < F."  `hypbound.g` bounds H by the U(P) of the section "The bound U(P) in the computation".
* Hyperfocal bound for every Borel subgroup (same notes, "General Borel subgroups"; `hypbound2.g`).  Lemma 2: "Let F
  be a saturated fusion system on S with Aut_F(S) = B = Inn(S) K, where K is a p'-subgroup of Aut(S).  Let H be a
  subgroup of S that is normal in S and K-invariant.  Suppose [S, K] <= H and [E, O^p(Aut_F(E))] <= H for every
  fully normalized F-essential subgroup E.  Then hyp(F) <= H."  Lemma 3: if N_S(E) lies in no proto-essential
  subgroup, then N_{Aut_F(E)}(T) = Aut_B(E).  So only the closures K0 with N_{K0}(T) W-conjugate into Aut_B(E)
  occur, and [E, O^p(Aut_F(E))] <= H as soon as H contains the W-closure of their [E, O^p(K0)].
* Lemma U51 (`validation/q425_u51/notes.md`; q425 unit 51 only).  "Let E <= S be abelian of order 3^6 with
  A = N_S(E) normal of index 3 in S, C_S(A) <= A, C_S(E) = E, A/E elementary abelian of order 9, Z(A) <= E,
  C_E(A) = Z(A), |E : Z(A)| = 9, |A : Z(A)| = 3^4 and A' <= Z(A).  Let M = A/Z(A), l = E/Z(A), X the similitudes of
  the commutator map on M and P the image of Aut_S(A) in X.  If every phi in X with l phi = l, of order 8 on l and of
  order 4 on M/l, has |<phi, P>|_3 >= 9, then E is not a fully normalized F-essential subgroup."  Proof by Henke's
  theorem (H1), a torus element of SL_2(9) extended to A by receptivity, and |Out_F(A)|_3 = 3.

### 3.7 Routes for the INCOMPLETE groups of p9 and p3 (14 December; snapshot 13:39 UTC)  [changing]
The package stops ("|G| = 951132948480: too large for the enumeration of automizer candidates", or the memory
limit) for a few groups of the families p9 and p3.  They are decided here as follows.
* Lemma C9E5 (`validation/p9_29515/notes.md`, "Lemma C9E5 (the automizer candidates)"; `scripts/c9e5.g`,
  `scripts/c9e5_orbits.g`).  Setting: P = C9 x 3^5 abelian, normal in S, T = Out_S(P) = 3^2, every t in T# of Jordan
  type [3, 2] on U = Omega_1(P)/Agemo_1(P).  "Let A <= Aut(P) have T as a Sylow 3-subgroup and a strongly 3-embedded
  subgroup.  Then O_3(A) = 1 ..."; conclusion: "every candidate is found, up to N_G6(T)-conjugacy, among the
  candidates in N_G6(M11) (the subgroup lattice), for the conjugates of M11 that contain T as a Sylow subgroup, and
  in the stabilizers G1" (of a T-invariant line or hyperplane of U).  The candidates in G6 depend only on the
  T6-class of T and are stored per class (class 1: `c9e5_cache/`, 21 candidates; class 2: `c9e5_cache_u145/`,
  0 candidates; class 3: `c9e5_cache_u145/p9.86614_*`, 118 candidates).
  * Decided with 0 systems, complete (lines of `validation/p9_29515/c9e5s2_runs.txt`): p9.29515 (8 585 341 ms),
    p9.29516 (191 548 ms) [class 1]; p9.89873 (199 583 ms), p9.89819 (563 387 ms), p9.89866 (117 873 ms), p9.89880
    (49 478 ms) [class 2, helper A, u145]; p9.86594 (142 574 ms), p9.86604 (49 727 ms), p9.86626 (360 631 ms)
    [class 2, helper B, u142]; p3.6450 (68 691 ms) [class 2, helper C]; p3.6453 (623 012 ms) [class 3, helper C,
    from the class-3 store: "#P p3.6453: 0 systems, incomplete false, 623012 ms", C's p3 report 5]; p9.89938
    (747 192 ms) [class 3, helper A, u145, from the class-3 store; line "p9.89938 14.12:56 5100 s: #P p9.89938: 0
    systems, incomplete false, 747192 ms [orbits]"]; p9.86614 (5 163 335 ms) [class 3, helper B, u142; this run computed
    the class-3 store; line "p9.86614 14.13:38 9717 s: #P p9.86614: 0 systems, incomplete false, 5163335 ms [orbits]";
    line "p9.86614;0;5163335;" sent to B at 13:39 UTC]; p9.89929 (1 902 589 ms) [class 3, helper A, u145, from the
    class-3 store; line "p9.89929 14.15:07 7916 s: #P p9.89929: 0 systems, incomplete false, 1902589 ms [orbits]";
    line "p9.89929;0;1902589;" sent to A at 15:08 UTC]; p9.86581 (4 903 555 ms) [class 3, helper B, u142, from the
    class-3 store; line "p9.86581 14.15:26 6445 s: #P p9.86581: 0 systems, incomplete false, 4903555 ms [orbits]";
    line "p9.86581;0;4903555;" sent to B at 15:40 UTC]; p9.89887 (1 844 184 ms) [class 3, helper A, u145, from the
    class-3 store; line "p9.89887 14.16:23 4528 s: #P p9.89887: 0 systems, incomplete false, 1844184 ms [orbits]"].
  * No C9E5 run is left here (14 December, 16:24 UTC).
* Lemma (automizers of E_1) (`validation/p9_89815/notes.md`; `scripts/e7r4.g`).  "Let V = GF(3)^7 and T <= GL(V)
  elementary abelian of order 9, every t in T# of Jordan type J3 + J3 + J1, and dim C_V(T) = 3.  Let A <= GL(V) have
  T as a Sylow 3-subgroup, a strongly 3-embedded subgroup and O_3(A) = 1, and let K = O^{3'}(A).  Then A leaves
  invariant a hyperplane H of V (which contains [V, T], as V/H is a trivial T-module)."  So the candidates come from
  the T-invariant hyperplanes and the GL_6(3) table.
  * p9.89815 (helper A, u145): "#P p9.89815 seed 1: 0 systems, incomplete false, 713907 ms"; "seed 2: 0 systems,
    incomplete false, 675943 ms" (225 candidates for E_1, 497 Borel subgroups).
  * p9.86633 (helper B, u142; `validation/p9_6576_sys/notes_86633.md`): the class of order 3^7 satisfies the
    hypotheses (T = 3^2, "rank(t - 1) = 4 and rank (t - 1)^2 = 2", dim C_E(T) = 3); E/[E, T] has dimension 2, so 4
    hyperplanes contain [E, T], one orbit under N(T).  "#P p9.86633 seed 1: 0 systems, incomplete false, 1607330 ms"
    (11:04-12:10 UTC; "#P e7r4: 0 candidates for E1, 1540453 ms", 34 Borel subgroups); line "p9.86633;0;1607330;"
    sent to B.  Seed 2 (12:10-13:01 UTC): "#P p9.86633 seed 2: 0 systems, incomplete false, 1544225 ms" (0
    candidates for E1, the same 34 Borel subgroups).
  * p9.89799 (helper A, u145; Stage 2 there ended "p9.89799;0;51049;;INCOMPLETE", |G| = |GL_7(3)|):
    `validation/p9_89799/analyse.out` shows the hypotheses of the lemma ("rank(t-1) 4, rank (t-1)^2 2" for all 8
    elements of T#, "dim C_E(T) = 3"; |Aut(S)| = 12397455648 as in A's Stage 1b line).  Seed 1
    (`validation/p9_89799/stage2_e7r4_seed1.out`, 11:49-12:11 UTC): "#P e7r4: 0 candidates for E1, 420379 ms" (the 13
    hyperplanes containing [V, T] in 2 orbits, 9 + 4), the other classes as in A's run (34 Borel subgroups), "#P
    p9.89799 seed 1: 0 systems, incomplete false, 483992 ms"; line "p9.89799;0;483992;" sent to A at 12:11 UTC.  Seed 2
    (12:11-12:41 UTC): "#P p9.89799 seed 2: 0 systems, incomplete false, 799086 ms" (0 candidates for E1, the same 34
    Borel subgroups).  `validation/p9_89799/e7cands.out`: on the 9 hyperplanes of the first orbit every t in T# has
    type J3 + J3 and the GL_6(3) table has no candidate; on the 4 of the second orbit (type J3 + J2 + J1) the table
    has 21 candidates, 83 Levi candidates, and none of them lifts to a group containing T ("lifts containing T: 0"
    each); "#E 0 candidates (446577 ms)" (`validation/p9_89799/notes.md`).
* Lemma (automizers of a class 3^7 with dim C_E(T) = 4) (`validation/p9_131054_e7/notes.md`; `scripts/e7gen.g`).
  For p9.131054 (parent 2187#9106): E = 3^7 elementary abelian, normal in S, T = Aut_S(E) = 3^2, every t in T# of type
  J3 + J2 + 2 J1, dim C_E(T) = 4, |Aut(S)|_{3'} = 2^9.  The package gives E no candidates ("too large for the
  enumeration", |GL_7(3)|), and the U-test for incomplete classes fails; so the earlier runs (C's Borel subgroups 1-38,
  parts w1-w3) could only end INCOMPLETE and were stopped on 25 December.  Lemma: "V = GF(3)^7, T <= GL(V) elementary
  abelian of order 9 with rank(t - 1) <= 3 for t in T# and dim C_V(T) = 4; A <= GL(V) with T as a Sylow 3-subgroup, a
  strongly 3-embedded subgroup, O_3(A) = 1, and A/K a 2-group for K = O^{3'}(A).  Then (L) A leaves a line in C_V(T)
  invariant, or (M) V = V0 + M' with dim V0 = 2, K = M11 on the 5-dimensional M', and A = K x Q with Q a 2-group
  irreducible on V0."  (K perfect with one non-trivial composition factor M, by part 4 of
  `validation/incomplete_r6c3/README.md`; V/C_V(K) = M in each of the cases A6, SL(2,9), M11; A/K is a 2-group since
  |Aut(S)|_{3'} = 2^9 and N_A(T) extends to S.)
  * Enumeration (`scripts/e7gen.g`): (L) by duality, the hyperplanes of V* containing [V*, T] (40, in N(T)-orbits
    [2, 2, 36]) with the GL_6(3) table and a lift of each Levi candidate by complement classes, matched by a
    cohomology label; (M) from the GL_5(3) table row with M11 subgroups (18 2-subgroups Q).  On p9.89815 the line
    method gives the same 225 candidates as `scripts/e7r4.g` up to conjugation under C(T) (`check89815b.out`,
    `check89815c.out`).
  * p9.131054 (`validation/p9_131054_e7/cands.out`, 25 December, ended 17:51 UTC): 467 candidates (449 of kind (L),
    18 of kind (M)); orders 360·2^a (a = 0..6) and 7920·2^b (b = 0..5); cache `cands_cache.g` (sha256-16
    d1a5cba5bef11acd).  A first run, stopped after 517 of the 1631 Levi candidates, gave the same numbers of
    complement classes and lifts for each of them (`cands_try1.out`).
  * The Borel loop of p9.131054 (1816 Borel subgroups, "H 1816 642961271") runs again in parts e1-e8
    (`validation/borel_split/p9_131054/launch_e.sh`): setup "proto-essential of order 2187: 467 classes of
    automizer candidates" (e1, 25 December 18:11 UTC). [Result to be added.]
* Hyperfocal bound for every Borel subgroup (section 3.5; `scripts/hypbound2.g`): p9.30641 (helper A's handover,
  memory limit at 8 GB and at 7 GB in the Borel subgroup with |Out_F(S)| = 1): "H of order 6561 of 19683 (10069 ms):
  hyp(F) <= H < S, so O^3(F) < F for every saturated F here; Borel subgroup skipped" (`validation/p9_30641/stage2_hb2.log`).
  That run spent more than 45 minutes in Borel 2 building the coset actions of 11 closures K that meet Aut_B(P) in
  no W-conjugate of N_K(T) (FS_ClosureMeetsAutB false; such K give no candidate, since N_A(T) = Aut_B(P) would contain
  N_K(T)^w); it was stopped at 12:39 UTC.  Rerun `validation/p9_30641/run_hb3.g` (from 12:39 UTC) removes these closures
  before FS_MaxenoughClosureCandidates (the same filter as `scripts/maxenough_meets.g`): Borel 1 skipped by the bound
  again, Borel 2 "4 of 26 closures kept", maxenough step 75192 ms, 243 candidates; the other Borel subgroups running
  at the snapshot.
* p3.8051 (helper C, u1203; memory limit at 3 GB and 10 GB in the flag lift by elements of the second proto-essential
  class of order 6561, |C| = 3^10): rerun with `FS39_FLAG_CONJ_MAXC := 50000`, so that this lift takes the coset route
  (the two routes were validated against each other on 26 November).  Decided at helper C (run 11:44:54-11:58:25 UTC,
  -o 6g, from scratch; C's p3 report 6, S 1203 all:0): result log "p3.8051;0;783066;", 0 systems, complete.  After the
  lift ("2 closures of Out(P)/O_3 of orders [3,24], 1 closure of Out(P), 441810 ms") the U-test holds: log_3 |Z(S)| = 4
  exceeds 3, the sum of the bounds over the S-classes [6561,1,2], [6561,1,0], [2187,1,1].

### 3.6 General filters also used here (not specific to these families)
* pattern32 (`scripts/pattern32.g`, header; check `validation/pattern32_check.txt`): if T = 3^2 is Sylow in a group
  with a strongly 3-embedded subgroup acting on a GF(3)-module with 3'-kernel, the Jordan types of the four
  subgroups of order 3 of T are all equal or equal in two pairs.  e34: `writeup/filters39_draft.tex`, Lemma l:e34.
* The characteristic-subgroup test before Stage 1b (r4c3_425 notes, "State of the reduction", bullet of
  8 December 20:35 UTC): a subgroup W <> 1 of all candidates left by the filters that is characteristic in S and in
  each of them is normal in F (Alperin), against O_3(F) = 1.  Rule (R6) of Stage 1b: if the candidates and
  [S, Aut(S)] do not generate S, then O^3(F) < F (r4c3_big notes, "Checks").
* Transvection rule (`validation/incomplete_r4c3/README.md`, "Lemma"; in Stage 2 from 8 December 17:54 UTC):
  "Let P be centric in S, with Out_S(P) = N_S(P)/P elementary abelian of order 9.  Let V be P/Phi(P), or Omega_1(P)
  if P is abelian.  If an element of Out_S(P) acts on V as a transvection, then P is not essential ...".

## 4. Positive controls

* Syl_3(Alt(21)) = (C3 wr C3)^2 x C3 (group known.4): rank 5, 3-class 3, |P_2(S)| = 9, so in r5c3; its quotient
  S/P_2(S) is SmallGroup(2187, 9107), a parent of part 8 (`validation/c3gen/alt21/README.md`, which wrote S/P_3(S),
  counting the terms of GAP's `PCentralSeries` from 1, until 21:40 UTC).
  * c3gen (README, 9 December 06:45 UTC): the reference implementation gives "verdict `FAIL` ... R3Z does not hold, S
    is kept"; tier 1 on the U of S gives "`T1=false;R3Z=false`, with `ord3p=64`" ("24 upper and 18 972 lower
    candidates", "mismatches 0").  So the filter keeps S, as it must.
  * Production: 2187#9107 is "still in the queue of c3gen"; `validation/c3gen/alt21/find_known4.g` will look for
    known.4 among its left-over groups (invariants, then direct factors with IdGroup [3,1], [81,7], [81,7],
    "Krull-Remak-Schmidt"); "the p9 index of that group gets the Stage 2 result of `known.4` (72 systems) instead of
    a second Stage 2 run of about 11 hours.  That exactly one group matches is part of the positive control.  A
    trial run on the 10 groups left over by 2187#9128 found no match, as expected" (README, 13 December 17:00 UTC).
  * Stage 2 on S: "72 saturated fusion systems with O_3(F) = 1 and O^3(F) = F on Syl_3(Alt(21))", in 21 of 331 Borel
    subgroups; |Out_F(S)| = 8 for 15, 16 for 40, 32 for 15, 64 for 2; essential subgroups of order 3^7
    (|Z(E)| = 81) or 3^8 (|Z(E)| = 243 or 27) (README, 13 December 15:05 UTC).  The automizers of the elementary
    abelian E of order 3^7 were classified by hand (32 groups; `validation/known4_a6/README.md`, `scripts/e3std7.g`).
  * The 72 systems are in the sources: `data/systems/known.4.g` ("The systems file reads back in GAP (72 records)",
    same entry), `logs/stage2_known.4_result.log` ("known.4;72;40246103;..."), the README table of known groups.
    Identification [final, 14 December 00:07 UTC]: `validation/known4_ident/run1.out` (FSP_Identify3 of
    `ident4.g`, ended 00:05 UTC) splits known.4 as "direct factors: [ [ 3, 1 ], [ 81, 7 ], [ 81, 7 ] ]", takes the
    "systems on [ 81, 7 ]: 6, on [ 243, 51 ]: 9" (C3 wr C3 and (C3 wr C3) x C3) and ends with "known.4: 54 products and
    12 diagonal systems among the stored ones; each stored system matched at most once: true; not matched (further):
    [ 54, 56, 57, 58, 71, 72 ]".  `validation/known4_ident/ref4.out` matches these six with fusion systems of
    simple groups (`ref4.g`): "PSU8(2)" "= stored [ 54 ]", "PSU8(2).2 (field)" "[ 58 ]", "POmega14-(2)" "[ 57 ]",
    "PSp14(2)" "[ 71 ]" (also "O14-(2)"), "Alt(22)" "[ 56 ]", "Alt(23)" "[ 72 ]" (also "Sym(23)"); and
    `ref4_test.out` (13 December): "Alt(21): degree 21" "= stored [ 56 ]", "Sym(21): degree 21" "= stored [ 72 ]".
    So the fusion systems of Alt(21) and Sym(21) are stored systems 56 and 72 (those of Alt(22) and Alt(23)).  All 72
    systems are identified: 54 products F1 x F2 and 12 diagonal systems (F1 x F2)_diag of systems on the factors (the
    constructions of `validation/r4c4_products/README.md`, Proposition p:products of the addendum), and 6 fusion
    systems of the simple groups above.  `run_ref4.sh` was stopped by hand at 00:07 UTC during "PSL14(2)" (no output
    for 3 h 50 min after "PSL14(2): degree 16383, |G|_3 = 3^9"); the references after the six were cross-checks only
    (note at the end of `ref4.out`).
* SL_2(9) filter (`validation/p9_6576/notes.md`, "Checks"; README, 13 December 16:28 UTC).  In Syl_3(Sp_4(9)) x C_3
  the essential subgroup 9^{1+2} x C_3 satisfies the hypotheses and is kept.  The 21 groups with stored systems (441
  systems, 1417 essential subgroups) never meet the hypotheses.
* Characteristic-subgroup test: "all 17 groups of p-class > 2 with known systems ... are kept" (r4c3_425 notes,
  bullet of 8 December 20:35 UTC).  e34 and the other two tests before the Stage 2 setup: "None of the three tests
  removes an essential subgroup of the fusion systems of order 3^9 found before 7 December 2026"
  (`writeup/filters39_draft.tex`, line 31).
* Hyperfocal bound (q425_trivial_borel notes, lines 71-81): on the groups of order 3^4 and 3^5, 6 systems in
  trivial Borel subgroups, none p-perfect, all with foc(F) <= H [S, S]; "In 3^5#13 the bound is proper".
* A second example in r5c3: the Sylow 3-subgroup of (PSU_3(8) x PSU_3(8))<sigma, t> with sigma = (phi, phi^-1)
  (`validation/r3c4_systems/README.md`, lines 78-81): rank 5, 3-class 3, with a realizable system with
  |Out_F(S)| = 8.  "The campaign should find it when r5c3 is treated."  `validation/r5c3_psu8/id.out` (13 December):
  "|S| = 3^9, rank 5, 3-class 3, |Z(S)| = 9", "|P_2(S)| = 9, parent order 2187, rank 5, 3-class 2", so part 8
  (c3gen).  `id3.out`: "all invariants match for: [ 9107 ]" (centre, derived subgroup, class sizes, maximal
  subgroups, among the 25 parents of part 8), so the parent is 2187#9107, the parent of known.4 too.
  `id2.out` (IsIsomorphicPGroup, finished 20:34 UTC): "9107: invariants match; isomorphic: true".
  Update 23:25 UTC [final]: S_2 is p9.119983.  `validation/r5c3_psu8/find_psu8c_9107.out`: "# line 1510: all
  invariants of S; standard presentations equal (isomorphic): true" (GAP broke the line after "# line").  Line 1510
  of `res9x_2187_9107.txt` is p9.119983 (unit 184, offset 118 473 in `validation/c3gen/units9s_manifest.txt`).
  Lines 1-1509 are not isomorphic to S_2: `find_psu8_9107.out` (lines 1-1436, ANUPQ for 1435 and 1436) and
  `find_psu8b_9107.out` (lines 1437-1509: the |Aut(S)| filter, ANUPQ for 1468; the run ended at line 1510 when the
  memory limit killed pq).  Lines 1510-2067: `find_psu8c_9107.out`, final line (23:31 UTC): "# lines 1510 .. 2067: 9
  with the invariants of S, 1 also with |Aut(S)| and its maximal subgroups, 1 compared by ANUPQ; isomorphic to S:
  [ 1510 ]".  So exactly one of the 2 067 groups left for 2187#9107 is isomorphic to S_2 [final].
  Stage 1a of p9.119983 (unit 184, `work/p9/u184.txt`, 23:32 UTC): "119983;survive;[ 9, 3, 5, 9, 81, 81 ]", with 6
  candidates of order 6561 and 6 of order 2187; the prefilter before Stage 1b (`u184_pre1b.txt`, which lists only the
  groups it rejects) keeps it [final].  Stage 1b and Stage 2: `validation/r5c3_psu8/s2_one.g`, started 23:33 UTC
  (output `s2_one_119983.out`).  Stage 1b (`work/p9/psu8_1b2.txt`, added to `data/stage1b/p9.txt`):
  "119983;survive;|Aut(S)|=1377495072;|Aut:O^3|=3;[6561,3,false,false,5,6][2187,3,false,false,5,6]" (|Aut(S)| =
  2^5 3^16) [final].  Stage 2 (`logs/stage2_p9.119983.log`, finished 23:40 UTC): "65 Borel subgroups", "# 13 fusion
  systems (170956 ms)", in Borel subgroups 54 (|Out_F(S)| = 8, 3 systems), 59 and 61 (16, 3 each) and 65 (32, 4);
  `logs/stage2_p9.119983_result.log` begins "p9.119983;13;170956;"; the systems are in `data/systems/p9.119983.g`
  [final].  System 1: "|Out_F(S)| = 8 (D8); essentials: 3^7 (|Z|=27, cl 3, exp 9) [2 S-class(es), N:E=3,
  Out_F(E) = C2 x SL(2,3) of order 48]" three times, the description of F_S(G) in
  `validation/r3c4_systems/realize_field_only_psu8.out`.  Systems 2 and 3: |Out_F(S)| = 8 with two and one of these
  F-classes; systems 4-9: |Out_F(S)| = 16 (C2 x D8 or (C4 x C2):C2) with essential subgroups of order 3^7 in two
  F-classes (2 S-classes, Out_F(E) = C2 x GL(2,3); 4 S-classes, C2 x SL(2,3)) or one of them; systems 10-13:
  |Out_F(S)| = 32, the same pattern with Out_F(E) = C2 x C2 x GL(2,3) and C2 x C2 x SL(2,3), and in system 10 the
  first class has order 3^8 (|Z| = 9).  `validation/r5c3_psu8/realize_s2.g` (14 December, `realize_s2.out`): "39
  S-classes of proto-essential subgroups, 6 essential", "saturated: true; O_3(F) = 1: true; O^3(F) = F: true", the
  description of system 1 above, and "S isomorphic to p9.119983: true" (IsIsomorphicPGroup); its next step,
  IsomorphismGroups( F!.S, S0 ), stopped at 00:22 UTC with "Error, failed to find any more of line (iostream dead?)":
  the memory-cgroup limit killed its pq process (kernel log: "Killed process 8906 (pq) total-vm:3453428kB,
  anon-rss:3131872kB").  So the comparison with the 13 stored systems is not made there.  Update 14 December [final]:
  the 13 systems are identified; 5 are realizable and 8 are exotic.  (a) Realizations.
  `validation/r5c3_psu8/overgroups_s2.g` (finished 01:11 UTC, `overgroups_s2.out`) treats all groups L x L <= H <=
  Aut(L x L) with |H : L x L|_3 = 3, L = PSU_3(8), by the lemma in its header: Out(L x L) = O : D with O = <delta_1,
  phi_1, delta_2, phi_2> = 3^4 and D = <psi_1, psi_2, t> = D_8, and H/(L x L) is conjugate to Y K for a line Y of O
  and a subgroup K of Stab_D(Y); O^3(F) = F needs an element of K inverting Y.  "40 lines of O in 12 D-orbits"; "Y = [
  0, 1, 0, 2 ] (orbit length 1): invariants of S_2; Sylow isomorphic to S_2 (ANUPQ): true" (this Y is <sigma>); the
  lines [ 0, 0, 0, 1 ] and [ 0, 1, 0, 1 ] have the invariants of S_2 but "Sylow isomorphic to S_2 (ANUPQ): false", and
  the other 9 lines differ in the invariants.  Stab_D(<sigma>) = D, and 4 of the 8 classes of subgroups K of D contain
  an element inverting sigma: K = <t> (H = G), C2 x C2, C4 and D8.  The four fusion systems are saturated with O_3(F)
  = 1 and O^3(F) = F; for K = <t>: "isomorphic to the stored systems [ 1 ]"; for the other three: |Out_F(S)| = 16 (C2
  x D8), 16 ((C4 x C2) : C2) and 32, two F-classes of essential subgroups of order 3^7 (4 S-classes with Out_F(E) = C2
  x SL(2,3), or C2 x C2 x SL(2,3) for K = D8, and 2 S-classes with C2 x GL(2,3), or C2 x C2 x GL(2,3)), and
  "isomorphic to the stored systems [  ]".  The empty lists come from the script: it tests isomorphism only with the
  stored systems that have the same description string, and FS38_Describe lists the two classes in the other order
  than the stored descriptions do.  With the classes sorted, the three descriptions are those of systems 4, 7 and 11.
  `validation/r5c3_psu8/iso_s2.g` (`iso_s2.out`, finished 03:03 UTC) recomputes the four systems, compares sorted
  descriptions and then tests isomorphism (an explicit isomorphism S -> p9.119983 from ANUPQ standard presentations,
  then FS_IsomorphismFusionSystemsSameS): "(a) Sylow 3-subgroup isomorphic to S_2 (ANUPQ standard presentations):
  true", and "K = C2: isomorphic to the stored system(s) [ 1 ]", "K = C2 x C2: ... [ 4 ]", "K = C4: ... [ 7 ]", "K =
  D8: ... [ 11 ]".  It also computes F_S(G') for G' = (M x M)<sigma', t>, M = 3D4(2), the group of
  `validation/r5c3_psu8/y81.g` (`y81.out`: "|G : L x L| = 6", the invariants of Syl_3(G') equal those of S_2,
  "saturated true, O_3 = 1 true, O^3 = F true", |Out_F(S)| = 32 with essential subgroups of order 3^8 (2 S-classes,
  Out_F(E) = C2 x C2 x GL(2,3)) and 3^7 (4 S-classes, C2 x C2 x SL(2,3)), "stored systems with this description: [ 10
  ]"): "(b) Sylow 3-subgroup isomorphic to S_2 (ANUPQ standard presentations): true", "F_S(G) is isomorphic to the
  stored system(s) [ 10 ]".  "The 13 stored systems have pairwise different sorted descriptions: true", so each of the
  five groups gives exactly one of the stored systems.  So systems 1, 4, 7, 10 and 11 are realizable [final].  (b)
  Exotic systems.  `validation/r5c3_psu8/sc_s2.g` (`sc_s2.out`): in all 13 systems the normal subgroup Q of order 3^8
  with abelian invariants [ 3, 3, 3, 3 ] and |Z(Q)| = 9 is strongly closed ("proper non-trivial strongly closed
  subgroups: [ 6561 ]", and "[ 6561, 2187, 729 ]" in systems 3, 5, 8 and 12).  `validation/r5c3_psu8/nfy1.g`
  (`nfy1.out`): "18 normal subgroups SmallGroup(81,9) of S in Q; 81 pairs with trivial intersection", so Q = Y_1 x Y_2
  with Y_i normal in S and Y_i = SmallGroup(81,9), a Sylow 3-subgroup of PSU_3(8).  `y81.out`: "7 fusion systems on
  SmallGroup(81,9) with O_3 = 1 = O^3": Y[1] with three classes of V = C3 x C3 with Out_F(V) = SL(2,3) (the system of
  PSU_3(8) and of PSL_3(19)), Y[2] and Y[3] with two and one such classes, Y[4] with 3^{1+2}_+ (Out_F = GL(2,3)) and
  two classes of V with SL(2,3) (the system of 3D4(2)), Y[5] with one class of V with GL(2,3) and two with SL(2,3),
  Y[6] with one class of V with GL(2,3), Y[7] with two classes of V with SL(2,3) and |Out_F(S)| = 4.  In the notation
  of the addendum (Y_j = F(3^4, 9, j) of [PS]), Y[1], Y[4] and Y[5] are the realizable systems Y_1, Y_4 and Y_5, and
  Y[2], Y[3], Y[6] and Y[7] are the exotic systems Y_3, Y_2, Y_6 and Y_7.  If F = F_S(H) for a finite group H, then
  N_F(Y_1) = F_S(N_H(Y_1)), N_F(Y_1)/Y_1 = F_{S/Y_1}(N_H(Y_1)/Y_1), and O^3(N_F(Y_1)/Y_1) is the fusion system of
  O^3(N_H(Y_1)/Y_1), so it is realizable.  nfy1.g computes N = N_F(Y_i)/Y_i on S/Y_i (Aut_N(R/Y_i) induced by the
  stabilizer of Y_i in Aut_F(R)), its hyperfocal subgroup T ("hyp(N_F(Y)/Y) of order 81 = SmallGroup[ 81, 9 ]" in all
  26 cases, 13 systems and i = 1, 2), and for each T-class of subgroups P = V and P = 3^{1+2}_+ of T the bounds LB =
  O^3(Aut_N(P)) Aut_T(P) <= Aut_{O^3(N)}(P) <= UB = Aut_N(P).  In all 182 cases LB and UB have the same order and
  induce the same group on P/Phi(P) (S3, C6, D12, SL(2,3) or GL(2,3)), so the essential subgroups of O^3(N) among them
  are determined.  O^3(N) is saturated on T with O^3 equal to itself, and O_3(O^3(N)) = 1 because an essential V
  exists (O_3 is contained in V and normalized by Aut(V) >= SL(2,3), and V is not normal in T).  So O^3(N) is one of
  Y[1]-Y[7], and the numbers [ nV, nE0 ] of T-classes of essential V and 3^{1+2}_+ decide it up to: [ 3, 0 ]: Y[1] or
  Y[5]; [ 2, 1 ]: Y[4]; [ 2, 0 ]: Y[2] or Y[7]; [ 1, 0 ]: Y[3] or Y[6].  "summary" (the same numbers for Y_1 and Y_2):
  [ 3, 0 ] for systems 1, 4, 7 and 11, [ 2, 1 ] for system 10, [ 2, 0 ] for systems 2, 6, 9 and 13, [ 1, 0 ] for
  systems 3, 5, 8 and 12.  So systems 2, 3, 5, 6, 8, 9, 12 and 13 are exotic [final], and the numbers for the other
  five agree with (a).  So S_2 has 13 systems with O_3(F) = 1 and O^3(F) = F: 5 realizable (1, 4, 7, 10, 11) and 8
  exotic [final].
* For the Z-mover filters (parts 4, 5) and for c3p3, no positive control (a group of the family with a known system)
  was found in the sources.  Their checks compare with Stage 1a: Lemma II.0, 13 of 13 sampled groups rejected; the
  two I.2-4 steps, none of 72 and none of 60 sampled groups kept; r4c3_big, "1 539 of 1 539" mask-0 samples rejected.

## 4a. Groups with systems found by the computation (14 December)

* p9.89817 (unit 145, parent 2187#9109 of part 8, so r5c3; d(S) = 5; `validation/p9_89817/notes.md`,
  `invariants.out`).  Helper A's Stage 2 found 3 systems; Stage 2 here with seeds 1 and 2 gives the same 3
  ("#P seed 1: 3 systems, incomplete false, 12931 ms", "#P seed 2: 3 systems, incomplete false, 9911 ms",
  `rerun.out`), recorded as `logs/stage2_p9.89817_result.log` and `data/systems/p9.89817.g`.
  * S: "|Z(S)| = 9, |S'| = 81, |Phi(S)| = 81, exponent 9, class 3", "direct factors: [ 19683 ]" (`ident.out`); no
    abelian maximal subgroup (`invariants.out`).
  * Each system has one class of essential subgroups E = 3^5, |N_S(E)| = 3^7, with O^{3'}(Aut_F(E)) = SL(2,9)
    acting as natural 4 + trivial 1; Out_F(S) = C8 x C4, C8 : C4, C8 : Q8 (|Aut_F(E)| = 2880, 2880, 5760).
  * Exotic [final]: O_3(F) = 1, and the proper non-trivial strongly closed subgroups are the same three in each system
    (`exotic.out`: T1 of order 3^8, indecomposable, class 3; T2 = N_S(E) = 3 x X of order 3^7, exponent 3; T3 of
    order 3^6, indecomposable, exponent 3).  If G realises F with O_{3'}(G) = 1, then S meet E(G) is S, T1, T2 or T3
    (Lemma exoticbasic of the 3^8 addendum), and each case is impossible: no simple group with |L|_3 = 3^9 has a
    Sylow 3-subgroup isomorphic to S (the list in the notes: all are decomposable, or have |Z| = 3 or 27, or exponent
    81); T1 forces L = PSp_4(9) (Proposition prop:simple of the 3^8 addendum; Out(L) = 2^2, so S <= L); T2 needs a
    simple group with |L|_3 = 3^7 and a non-abelian Sylow subgroup of exponent 3 (none: Suz, Co3, Ly and the groups of
    Lie type in cross characteristic have elements of order 9, PSL_2(3^7) has abelian Sylow subgroups), or L_1 x L_2
    with |L_1|_3 = 3 and L_2 = PSL_3(9) or PSU_3(9), whose outer automorphism groups have no element of order 3;
    T3 gives L = PSL_3(9) or PSU_3(9) and |S : T3| = 27.  So 3 exotic systems.
* Helper B's 13 groups with systems in unit 142 (parent 2187#6576 of part 6, so r4c3; d(S) = 4;
  `validation/p9_6576_sys/notes.md`): with 1 system p9.86070, 86076, 86250, 86252, 86254, 86256, 86257, 86258, 86654;
  with 2 systems p9.86064, 86074, 86078, 86658; 17 systems (B's messages of 09:41 and 09:45 UTC; the message of 09:21
  named only the first three).  Rebuilt here from res9x_2187_6576.txt (line = index - 72483); Stage 2 with seeds 1 and
  2 gives B's numbers and the same descriptions for every group ("#P p9.86064 seed 1: 2 systems, incomplete false,
  13987 ms", "seed 2: 2 systems, incomplete false, 7934 ms", and so on; `rerun.out` for 86064, 86076, 86257,
  `rerun2.out` for the other ten), recorded as `logs/stage2_p9.<index>_result.log` and `data/systems/p9.<index>.g`.
  * S (all 13): |Z(S)| = 9, |S'| = |Phi(S)| = 3^5, exponent 9, class 3, d(S) = 4, 328 normal subgroups,
    "direct factors [ 19683 ]" (`exotic_<index>.out`).
  * One class of essential subgroups E = 3^5, |N_S(E)| = 3^7, O^{3'}(Aut_F(E)) = SL(2,9) on E as 4 + 1;
    Out_F(S) = C8 (Aut_F(E) = SL(2,9)), or QD16 (SL(2,9) : C2) for the second system on 86064, 86074, 86078, 86658.
  * Exotic [final]: in each of the 17 systems O_3(F) = 1 and the only proper non-trivial strongly closed subgroup is
    N_S(E) = 3 x 729#469 (729#469 = Syl_3(PSL_3(9)) = Syl_3(PSU_3(9))) ("IdGroup of the direct factors of order <=
    3^6: [ [ 729, 469 ], [ 3, 1 ] ]", `exotic_<index>.out`).  S meet E(G) = S is impossible as for p9.89817;
    S meet E(G) = N_S(E) needs k = 2, |L_1|_3 = 3, L_2 = PSL_3(9) or PSU_3(9), and S/N_S(E) of order 9 in
    Out(L_1) x Out(L_2), whose order is prime to 3.  So 17 exotic systems.
* Helper B's groups p9.86657 (1 system) and p9.86661 (2 systems), unit 142 as above (B's messages of 10:17 and
  10:30 UTC): rebuilt the same way, Stage 2 with seeds 1 and 2 gives B's numbers and the same descriptions
  ("#P p9.86657 seed 1: 1 systems, incomplete false, 7910 ms", "seed 2: 1 systems, incomplete false, 4939 ms",
  "#P p9.86661 seed 1: 2 systems, incomplete false, 9421 ms", "seed 2: 2 systems, incomplete false, 6407 ms";
  `rerun3.out`), recorded at 11:05 UTC as `logs/stage2_p9.<index>_result.log` and `data/systems/p9.<index>.g`.
  Same invariants as the 13 ("[ 19683, 9, 3, 9, 243, 4, false ], direct factors [ 19683 ]", 328 normal
  subgroups, `exotic_<index>.out`); Out_F(S) = C8, and C8 or QD16 on 86661; exotic test as for the 13
  ("IdGroup of the direct factors of order <= 3^6: [ [ 729, 469 ], [ 3, 1 ] ]"), so the same argument applies:
  3 exotic systems.  Unit 142 then has 15 groups with 20 systems.
* Helper B's groups p9.86079, 86235, 86247 and 86259 (1 system each), unit 142 as above (B's message of 11:02 UTC):
  rebuilt the same way, Stage 2 with seeds 1 and 2 gives B's numbers and the same descriptions ("#P p9.86079 seed 1:
  1 systems, incomplete false, 9665 ms", "seed 2: 1 systems, incomplete false, 4852 ms"; 86235: 10136, 4909 ms; 86247:
  8631, 5326 ms; 86259: 9656, 4743 ms; `rerun4.out`), recorded at 11:16 UTC as `logs/stage2_p9.<index>_result.log` and
  `data/systems/p9.<index>.g`.  Same invariants as the others ("[ 19683, 9, 3, 9, 243, 4, false ], direct factors
  [ 19683 ]", `exotic_<index>.out`); Out_F(S) = C8, Aut_F(E) = SL(2,9); exotic test as for the others ("IdGroup of
  the direct factors of order <= 3^6: [ [ 729, 469 ], [ 3, 1 ] ]"), so 4 exotic systems.  Unit 142 then has 19 groups
  with 24 systems.
* Helper B's groups p9.86644 (2 systems) and p9.86660 (1 system), unit 142 as above (B's p9 report seq=2 of 12:00 UTC,
  not ingested because B found miscopied base64 lines in it; the groups again in B's message of 12:16 UTC): rebuilt the
  same way, with codes equal to B's ("#CODE p9.86644 equal to B's P CODE line: true", the same for 86660); Stage 2
  with seeds 1 and 2 gives B's numbers and the same descriptions ("#P p9.86644 seed 1: 2 systems, incomplete false,
  11303 ms", "seed 2: 2 systems, incomplete false, 6865 ms"; 86660: 1 system, 7856 and 4720 ms; `rerun5.out`), recorded
  at 12:22 UTC as `logs/stage2_p9.<index>_result.log` and `data/systems/p9.<index>.g` (`chain5.sh`).  Same invariants as the
  others (`exotic_<index>.out`; `invariants_fast5.out`: 3-rank 5, sectional rank 5); Out_F(S) = C8, and C8 or QD16 on
  86644; exotic test as for the others ("IdGroup of the direct factors of order <= 3^6: [ [ 729, 469 ], [ 3, 1 ] ]"),
  so 3 exotic systems.  Unit 142 then has 21 groups with 27 systems.
* Helper B's groups p9.119950 (4 systems) and p9.119975 (4 systems) in unit 184 (parent 2187#9107 of part 8, so r5c3;
  d(S) = 5; B's progress message of 13:35 UTC; `validation/p9_9107_sys/notes.md`).  Rebuilt from res9x_2187_9107.txt
  (line = index - 118473), with codes equal to the lines of u184_codes.txt ("#CODE p9.119950 equal to the line of
  u184_codes.txt: true", the same for p9.119975); Stage 2 with seeds 1 and 2 gives B's numbers and the same
  descriptions ("#P p9.119950 seed 1: 4 systems, incomplete false, 44638 ms", "seed 2: 4 systems, incomplete false,
  31205 ms"; p9.119975: 41266 and 31028 ms; `rerun.out`), recorded at 13:50 UTC as `logs/stage2_p9.<index>_result.log`
  and `data/systems/p9.<index>.g` (`record_b6.py`; both files read back in GAP at 14:01 UTC).  In the theorem: S_25 =
  p9.119950 and S_26 = p9.119975.
  * S: |Z(S)| = 9, class 3, exponent 9, d(S) = 5, S' = SmallGroup(81,15), no abelian maximal subgroup, 3103 normal
    subgroups, "direct factors [ 19683 ]"; 3-rank and sectional rank 6 for p9.119950 and 5 for p9.119975
    (`invariants_fast.out`, `explore.out`).  As S_2 = p9.119983, except for the normal subgroups of order 81:
    p9.119950 has 18 isomorphic to SmallGroup(81,7) = C3 wr C3, p9.119975 18 isomorphic to SmallGroup(81,8), and
    neither has one isomorphic to SmallGroup(81,9) (S_2 has 18); so neither is a Sylow 3-subgroup of an extension of
    PSU_3(8) x PSU_3(8).  The Aut_F(S)-invariant normal subgroup Q of order 3^8 with abelian invariants [3,3,3,3] and
    |Z(Q)| = 9 is W_1 x W_2 with W_i normal in S and isomorphic to SmallGroup(81,7), resp. (81,8) ("Q = W1 x W2:
    true", `nfy_w_<index>.out`).
  * The 4 systems (both groups): |Out_F(S)| = 8 (D8), 16 (C2 x D8), 16 ((C4 x C2) : C2), 32 ((C2)^4 : C2); one
    Aut_F(S)-class of essential subgroups E of order 3^7 (|Z(E)| = 27, class 3, exponent 9; 2 S-classes,
    |N_S(E) : E| = 3) with Out_F(E) = C2 x SL(2,3), C2 x GL(2,3), C2 x GL(2,3), C2 x C2 x GL(2,3).  Proper
    non-trivial strongly closed subgroups "[ 6561, 2187, 729 ]" in each system (`sc_nfy_<index>.out`), as in systems
    3, 5, 8 and 12 of S_2.
  * Exotic [final], by the constituent argument used for S_2 (section 4): if F = F_S(G), then N' = O^3(N_F(W)/W) is
    the fusion system of O^3(N_G(W)/W), so realizable with O^3(N') = N'.
    In all 16 cases (4 systems, W = W_1 and W = W_2; `nfy_w2.g`, run at 14:06 UTC,
    `nfy_w2_<index>.out`) T = hyp(N_F(W)/W) is isomorphic to W (SmallGroup(81,7), resp. (81,8)).  With N = N_F(W)/W,
    LB(P) = O^3(Aut_N(P)) Aut_T(P) <= Aut_{N'}(P) <= UB(P) = Aut_N(P), and UB(P) is not 3-closed for exactly one of the
    T-classes of non-trivial subgroups (19 for p9.119950, 13 for p9.119975): a class of subgroups V of order 9 with
    C_T(V) = V and |N_T(V)| = 27, where |LB| = |UB| = 24 (system 1) or 48 (systems 2-4).  The bounds differ at T
    (|UB : LB| = 3) and at 2 classes of proper subgroups with UB 3-closed, which are not N'-essential.  So N' is
    generated by Aut_N(V) and Aut_{N'}(T) = LB(T) or UB(T).  With UB(T) the generated system is not saturated (the
    3-part of |UB(T)| is 81, |Inn(T)| = 27); with LB(T) it is saturated, with O_3 = 1 and O^3 = itself, and it is M2
    (system 1) or M6 (systems 2-4) of the 6 reference systems on C3 wr C3 for p9.119950, and M1 (system 1) or M2
    (systems 2-4) of the 2 on SmallGroup(81,8) for p9.119975, for W = W_1 and W = W_2 (summary lines of
    `nfy_w2_<index>.out`).  The fusion systems of Alt(9), Sym(9), PSp_4(3) and PSp_4(3).2 are M1, M5, M3 and M4, the
    four realizable ones of [PS], so M2 and M6 are the exotic W_2 < W_6 of the 3^8 addendum (section "Direct
    products"), and SmallGroup(81,8) = X is a Sylow 3-subgroup of no finite group, so its M1 = X_1 and M2 = X_2 are
    exotic.  So N' is exotic, a contradiction.
    So 8 exotic systems.
* p9.118932 (22 systems), found by the p9 loop here (unit 184, parent 2187#9107 of part 8, so r5c3; d(S) = 5;
  `validation/p9_118932_sys/notes.md`): "22 fusion systems (750804 ms)" at 14:36 UTC (`logs/stage2_p9.118932.log`,
  recorded in `logs/stage2_p9.118932_result.log` and `data/systems/p9.118932.g`).  Rebuilt from res9x_2187_9107.txt
  (line 459 = index - 118473), with code equal to the line of u184_codes.txt ("#CODE p9.118932 equal to the line of
  u184_codes.txt: true"); Stage 2 with seed 2 gives the same number of systems ("#P p9.118932 seed 2: 22 systems, incomplete false, 721998 ms", `rerun.out`)
  and the same descriptions, except that StructureDescription names one Out_F(E) of order 1536 differently in the
  two runs; the two groups are isomorphic (`desc_iso.g`, `desc_iso.out`: "Out_F(E) of seed 1 and seed 2 isomorphic:
  true").  In the theorem: S_27 = p9.118932.
  * S = C3 x W x X with W = SmallGroup(81,7) = C3 wr C3 and X = SmallGroup(81,8) = B(3,4;0,0,2,0) ("direct factors
    [ [ 3, [ 3, 1 ] ], [ 81, [ 81, 7 ] ], [ 81, [ 81, 8 ] ] ]", `explore.out`), so S = C x X with C = C3 x W =
    SmallGroup(243,51), a Sylow 3-subgroup of Alt(12) (the factor C of the 3^8 addendum, section "Direct products",
    with the systems C_1, ..., C_9).  |Z(S)| = 27, class 3, exponent 9, d(S) = 5, |S'| = 81, no abelian maximal
    subgroup, 3-rank and sectional rank 6 (`invariants_fast.out`).
  * The 22 systems are the 9 x 2 = 18 products C_i x X_j and the 4 diagonal systems (C_i x X_2)_diag of index 2,
    i = 6, ..., 9 (the C_i with a normal subsystem of index 2: C_1 < C_6, C_2 < C_7, C_5 < C_8, C_4 < C_9; X_1 < X_2):
    each constructed system is isomorphic to exactly one of the 22 found by Stage 2 ("p9.118932: 18 products and 4 diagonal systems among the stored ones; each stored system matched at most once: true;
    not matched (further): [  ]",
    `ident_118932.g`, `ident_118932.out`; the test is IsomorphismFusionSystems, and for one product the stored
    system has another StructureDescription string for an isomorphic Out_F(E) of order 1536).  Out_F(S) has order 8
    (5 systems), 16 (13) or 32 (4).
  * Exotic [final]: X_1 and X_2 are exotic (X is a Sylow 3-subgroup of no finite group), so by Proposition
    p:products of the 3^8 addendum every product and diagonal system with a constituent X_j is exotic.  So 22
    exotic systems.
* p9.89816 (4 systems), p9.90082 (3) and p9.90184 (1), helper A's groups of unit 145 (parent 2187#9109 of part 8, so
  r5c3, as p9.89817; d(S) = 5; `validation/p9_u145_sys/notes.md`; the D records of A's first seq=8 report of 15:09 UTC, which was not
  recorded: they come again with S 145 in seq=9).
  Rebuilt here from res9x_2187_9109.txt (line = index - 88572); Stage 2 with seeds 1 and 2 gives A's numbers and the
  same descriptions ("#P p9.89816 seed 1: 4 systems, incomplete false, 11748 ms", "seed 2: 4 systems, incomplete
  false, 8026 ms", "#P p9.90082 seed 1: 3 systems, incomplete false, 13760 ms", "seed 2: 3 systems, incomplete
  false, 8267 ms", "#P p9.90184 seed 1: 1 systems, incomplete false, 8372 ms", "seed 2: 1 systems, incomplete
  false, 5445 ms"; `rerun.out`), recorded at 16:10 UTC as `logs/stage2_p9.<index>_result.log` and
  `data/systems/p9.<index>.g` (read back in GAP: `readback.out`, "same descriptions true, same data true").
  In the theorem: S_28 = p9.89816, S_29 = p9.90082, S_30 = p9.90184.
  * S (all three): |Z(S)| = 9, |S'| = |Phi(S)| = 81, exponent 9, class 3, d(S) = 5, "direct factors [ 19683 ]", 2695
    normal subgroups (`exotic_<index>.out`, `ident_<index>.out`), no abelian maximal subgroup; 3-rank and sectional
    rank 6 for p9.89816, 5 for p9.90082 and p9.90184 (`invariants_fast.out`).
  * One class of essential subgroups E = 3^5, |N_S(E)| = 3^7, O^{3'}(Aut_F(E)) = SL(2,9) with composition factors
    1 and 4 on E ("O^{3'}(Aut_F(E)): order 720, SL(2,9)", "under K: composition factors [ [ 1, true ], [ 4, false ] ]",
    `ident_<index>.out`).  Out_F(S): QD16, C2 x QD16, C8 x C4, (C2 x QD16) : C2 on p9.89816 (|Out_F(E)| = 1440, 2880,
    2880, 5760); QD16, QD16, C2 x QD16 on p9.90082 (1440, 1440, 2880); C8 : C4 on p9.90184 (2880).
  * Exotic [final]: in each of the 8 systems O_3(F) = 1 and the proper non-trivial strongly closed subgroups are the
    three of p9.89817 (`exotic_<index>.out`): T1 of order 3^8, indecomposable, class 3, exponent 9, 161 classes; T2 of
    order 3^7, "IdGroup of the direct factors of order <= 3^6: [ [ 3, 1 ], [ 729, 469 ] ]"; T3 with "IdGroup
    [ 729, 469 ]".  T1 is isomorphic to SmallGroup(6561,704128) = Syl_3(PSp_4(9)) for p9.89816 ("N isomorphic to
    SmallGroup(6561,704128): true") and not for the other two ("false"); by Proposition prop:simple of the 3^8
    addendum the case S meet E(G) = T1 gives L = PSp_4(9) in both cases, and then a contradiction (Out(L) = 2^2), or
    a contradiction at once.  The other cases are as for p9.89817.  So 8 exotic systems.
* p9.118625 (10 systems), helper B's job p9k (unit 184, parent 2187#9107 of part 8, so r5c3; d(S) = 5;
  `validation/p9_118625_sys/notes.md`).  B's line has k = 10; the batch here had stopped at Borel 150 of 238
  (time limit).  Seed 1 here, resumed from that checkpoint: "#P p9.118625 seed 1 (here, resumed from Borel 151):
  10 systems, incomplete false", "same descriptions in the same order: true" as B's line; seed 2 from scratch:
  "#P p9.118625 seed 2: 10 systems, incomplete false, 245553 ms", the descriptions the same up to the order of the
  direct factors in names of Out_F(E): in some places seed 2 has GL(2,3) x D8 and GL(2,3) x QD16 where seed 1 has
  D8 x GL(2,3) and QD16 x GL(2,3) (`rerun.out`); recorded as
  `logs/stage2_p9.118625_result.log` and `data/systems/p9.118625.g`.  In the theorem: S_31 = p9.118625.
  * S = 3^{1+2}_+ x X with X = SmallGroup(729,149) ("direct factors: [ [ 27, 3 ], [ 729, 149 ] ]",
    `ident_118625.out`).  |Z(S)| = 27, class 3, exponent 9, d(S) = 5, |S'| = 81, no abelian maximal subgroup,
    3-rank and sectional rank 6 (`invariants_fast.out`).  X is a Sylow 3-subgroup of G_2(3) (`realize_g23.out`:
    "Sylow IdGroup [ 729, 149 ]" for G_2(3) and G_2(3).2 on 756 points).
  * The 10 systems are the 4 x 2 = 8 products E_i x X_j and the 2 diagonal systems (E_3 x X_2)_diag and
    (E_4 x X_2)_diag (E_1 < E_3, E_2 < E_4 and X_1 < X_2 of index 2): "p9.118625: 8 products and 2 diagonal systems
    among the stored ones; each stored system matched at most once: true; not matched (further): [  ]"
    (`ident_118625.g`, `ident_118625.out`; the test is IsomorphismFusionSystems).  Seed 2: the same result ("8 products and 2 diagonal systems among the stored ones; each stored system matched at most once: true; not matched (further): [  ]"), with the same stored numbers
    (`ident_118625_seed2.out`).  Out_F(S) has order 16 (1 system), 32 (4), 64 (4) or 128 (1).
  * Realizable [final]: X_1 = F_S(G_2(3)) and X_2 = F_S(G_2(3):2) ("F_S((G2(3).2)') is isomorphic to the systems
    [ 1 ]", "F_S(G2(3).2) is isomorphic to the systems [ 2 ]", `realize_g23.out`, with G_2(3) the derived
    subgroup of the ATLAS group G2(3).2), and E_1, ..., E_4 are the systems of PSL_3(3), 2F4(2)', Aut(PSL_3(3)) and
    2F4(2); by Proposition p:products of the 3^8 addendum all 10 systems are realizable (by L_i x G_j and by
    subgroups of index 2 of (Aut(PSL_3(3)) or 2F4(2)) x G_2(3):2 for the diagonal systems).
* p9.118929 (75 systems), the p9 loop here (Stage 1b+2 batch of unit 184, parent 2187#9107 of part 8, so r5c3;
  d(S) = 5; `validation/p9_118929_sys/notes.md`).  The batch time limit stopped Stage 2 at Borel subgroup 5 of 374
  (14:08 UTC); the loop resumed it from the checkpoint at 14:46 UTC and it ended with "# 75 fusion systems (1166441 ms)" at 15:44 UTC,
  recorded as `logs/stage2_p9.118929_result.log` and `data/systems/p9.118929.g`.  Seed 2 from scratch (`rerun.out`):
  "#P p9.118929 seed 2: 75 systems, incomplete false, 1147200 ms"; the descriptions agree with seed 1 as multisets once one StructureDescription string is replaced by
  that of an isomorphic group (Out_F(E) of order 1536 in 8 systems; `desc_iso.out`: "#P all 16 groups Out_F(E) of order 1536 isomorphic: true").  In the theorem:
  S_32 = p9.118929.
  * S = C x Y with C = C3 x (C3 wr C3) = SmallGroup(243,51) and Y = SmallGroup(81,9) ("direct factors [ [ 3, 1 ], [ 81, 7 ], [ 81, 9 ] ], |Z| = 27, class 3, exponent 9", `explore.out`;
    SmallGroup(81,7) = C3 wr C3).  C and Y are the factors of the direct products of order 3^8 in the 3^8 addendum
    (section "Direct products"): C3 wr C3 is a Sylow 3-subgroup of Alt(12) and Y one of PSL_3(19).  "#I p9.118929: |Z(S)| = 27, class 3, exponent 9, d(S) = 5, |S'| = 81, abelian maximal subgroups: 0, 3-rank 6, sectional rank 6"
    (`invariants_fast.out`).
  * The 75 systems are the 9 x 7 = 63 products #i x #j of the systems on C and on Y and the 12 diagonal systems
    (#i x #j)_diag, i = 6, ..., 9, j = 5, 6, 7: "p9.118929: 63 products and 12 diagonal systems among the stored ones; each stored system matched at most once: true; not matched (further): [  ]" (`ident_118929.g`, `ident_118929.out`; the test
    is IsomorphismFusionSystems).  Out_F(S) has order 8 (15 systems), 16 (44) or 32 (16).
  * Realizable [final]: on C the systems #1, #4, #5, #6, #7, #9 are those of POmega_8^+(2), Alt(12), PSU_5(2),
    PSU_5(2):2, SO_8^+(2) and Sym(12), and #2, #3, #8 are exotic; on Y the systems #1, #4, #5 are those of
    PSL_3(19), ^3D_4(2) and PSL_3(19):2, and #2, #3, #6, #7 are exotic (`order38/addendum/tables/sys_factors.tex`).
    By Proposition p:products of the 3^8 addendum, the 18 products of realizable systems and the 3 diagonal systems
    (#i x #5)_diag, i = 6, 7, 9, are realizable (the latter by the subgroup of index 2 of G1 x PSL_3(19):2 that maps
    onto the diagonal of C2 x C2, G1 = PSU_5(2):2, SO_8^+(2) or Sym(12)), and the other 54 systems have an exotic
    constituent and are exotic.  So 21 realizable and 54 exotic systems.
* p3.20223 (78 systems), the p3 Stage 2 here (unit 2111, parent 3^8#1379028 of part 7, so r5c3; d(S) = 5;
  `validation/p3_20223/notes.md`).  The time limit of a Stage 1b+2 batch of the local p3 loop (3600 s) stopped
  Stage 2 with 1342 of its 1816 Borel subgroups in the checkpoint; `resume.sh` continued it from the checkpoint, and it
  ended at 21:10:07 UTC: "p3.20223: 78 systems, incomplete false, 10889396 ms (this run 9054879 ms)" (`resume.out`),
  recorded as `logs/stage2_p3.20223_result.log` and `data/systems/p3.20223.g`.  Seed 2 from scratch (`rerun_seed2.g`)
  ran at helper B (result reported 23:53 UTC 14 Dec: 78 systems); `compare_seed2.g` (helper B, 00:24 UTC 15 Dec):
  "#C RESULT: 78 and 78 systems; keys agree: true; every key with differing descriptions has a bijection by
  isomorphism: true (3 keys, 164 isomorphism tests, 99396 ms)", so both runs give the same 78 isomorphism classes
  (the descriptions differ only in the names of Out_F(E) in 8 systems; `validation/p3_20223/notes.md`).  [final]
  In the theorem: S_33 = p3.20223.
  * S = 3^{1+2}_+ x SmallGroup(729,321) ("direct factors: [ [ 729, 321 ], [ 27, 3 ] ]", `explore.out`), a Sylow
    3-subgroup of PSL_3(3) x PSU_4(3) (the Sylow 3-subgroup of PSU(4,3) has IdGroup [729,321], `syl_u43.out`).
    "#I p3.20223: |Z(S)| = 9, class 3, exponent 9, d(S) = 5, |S'| = 81, abelian maximal subgroups: 0, 3-rank 6,
    sectional rank 6" (`invariants_fast.out`).
  * The 78 systems are the 4 x 13 = 52 products E_i x F_j of the systems on 3^{1+2}_+ and on SmallGroup(729,321) and
    26 diagonal systems (30 constructions, i = 3, 4; four stored systems are matched by two each): "p3.20223: 52
    products and 26 diagonal systems among the stored ones; each stored system matched at most once: true; not
    matched (further): [  ]" (`ident_20223.g`, `ident_20223.out`; the test is IsomorphismFusionSystems).  |Out_F(S)|
    is 16 (1 system), 32 (10), 64 (26), 128 (27), 256 (12) or 512 (2).
  * Realizable [final]: the 13 systems F_j on SmallGroup(729,321) are those of [PS, Table 18], determined in [BFM19]
    (Baccanelli, Franchi, Mainardis, J. Group Theory 22 (2019)), all realizable: by PSU_4(3), its extensions .2_1,
    .2_2, .2_3, .(2^2)_122, .(2^2)_133, .4, .D8, and PSU_6(2), PSU_6(2):2, McL, McL:2, Co_2 (the matching with
    `factors_729_321.out` is in the notes); E_1, ..., E_4 are the systems of PSL_3(3), 2F4(2)', Aut(PSL_3(3)) and
    2F4(2).  By Proposition p:products of the 3^8 addendum all 78 systems are realizable.
* p3.20218 (58 systems), the p3 Stage 2 here (unit 2111, parent 3^8#1379028 of part 7, as S_33; d(S) = 5;
  `validation/p3_20218/notes.md`).  Stage 2 ran in the local p3 loop and was continued from its checkpoint by lane w4
  of `validation/p3_stage2/queue.sh` (`list_r1.txt`); it ended at 03:02:21 UTC on 15 December, after all sessions had
  stopped: "p3.20218: 58 systems, incomplete false, 21175085 ms (this run 8104578 ms)" (`run_20218.out`, `queue_w4.log`),
  recorded as `logs/stage2_p3.20218_result.log` and `data/systems/p3.20218.g` (published 03:33 UTC 15 December).
  [final]  In the theorem: S_34 = p3.20218.
  * S = SmallGroup(729,307) x 3^{1+2}_+ (`explore.out`), SmallGroup(729,307) = UT_4(3) a Sylow 3-subgroup of PSL_4(3).
    "#I p3.20218: |Z(S)| = 9, class 3, exponent 9, d(S) = 5, |S'| = 81, abelian maximal subgroups: 0, 3-rank 6,
    sectional rank 6" (`invariants_fast.out`).
  * The 58 systems are the 10 x 4 = 40 products F_j x E_i of the systems on SmallGroup(729,307) and on 3^{1+2}_+ and
    18 diagonal systems (i = 3, 4 with j in {2, 4, 5, 6, 9, 10}, and three for j = 8): "p3.20218: 40 products and
    18 diagonal systems among the stored ones; each stored system matched at most once: true; not matched (further):
    [  ]" (`ident_20218.g`, `ident_20218.out`, run 25 December 07:47-08:02 UTC; the matched stored numbers are
    1, ..., 58, each once).  |Out_F(S)| is 16 (1 system), 32 (12), 64 (25), 128 (17) or 256 (3).
  * Realizable [final]: the ten systems F_j on SmallGroup(729,307) are those of [PS, Table 17], all realizable: by
    PSL_4(3), its extensions .2_1, .2_2, .2_3, .2^2, HN, Aut(HN), Omega_8^+(2):Sym(3), F_4(2) and Aut(F_4(2)) (the
    matching with `factors_729_307.out` and `realize_l43.out` is in the notes); E_1, ..., E_4 are the systems of
    PSL_3(3), 2F4(2)', Aut(PSL_3(3)) and 2F4(2).  By Proposition p:products of the 3^8 addendum all 58 systems are
    realizable.
  * Seed 2 from scratch (`rerun_seed2.g`): running here from 08:03:30 UTC on 25 December.  [changing]
* Running totals for Theorem Thmp^9 (25 December, 08:06 UTC; provisional): 52 groups and 734 systems, 412 realizable
  and 322 exotic (with S_34 = p3.20218: 58 realizable systems).  Before it (14 December, 21:33 UTC): 51 groups and
  676 systems, 354 realizable
  and 322 exotic (with S_33 = p3.20223: 78 realizable systems).  Before it (14 December, 20:45 UTC): 50 groups and
  598 systems, 276 realizable
  and 322 exotic (with S_32 = p9.118929: 21 realizable and 54 exotic systems).  Before it (14 December, 18:03
  UTC): 49 groups and 523 systems, 255 realizable
  and 268 exotic (with S_31 = p9.118625: 10 realizable systems).  Before it (14 December, 16:24 UTC): 48 groups
  and 513 systems, 245 realizable
  and 268 exotic (with S_28 = p9.89816, S_29 = p9.90082 and S_30 = p9.90184: 4, 3 and 1 exotic systems).  Before
  them (14 December, 15:50 UTC): 45 groups and 505 systems, 245 realizable and 260 exotic (with S_27 = p9.118932, 22
  exotic systems).  Before it (14 December, 14:15 UTC): 44 groups and 483
  systems, 245 realizable and 238 exotic (with S_25 = p9.119950 and S_26 = p9.119975, 4 exotic systems each).  Before
  them, with the 22 groups
  above (14 December, 12:22 UTC): 42 groups and
  475 systems, 245 realizable and 230 exotic (20 groups and 445 systems before; + p9.89817 with 3 and B's 21
  groups with 27, all exotic).  At 11:16 UTC (before 86644 and 86660): 40 groups and 472 systems, 245 realizable
  and 227 exotic.  At 11:06 UTC (before the four): 36 groups and 468 systems, 245 realizable and
  223 exotic.  Before 86657 and 86661 (10:29 UTC): 34 groups and 465 systems, 245 realizable
  and 220 exotic; `writeup/totals39.py` at 10:27 UTC: p9 had 105 systems on 16 groups (p9.118925 72,
  p9.119983 13, p9.89817 3, B's 13 groups 17).

## 5. Open points (quoted)

Proofs and filters
1. "**M1 (#453 orbit 1, bit 4) is not covered.** ... all groups with bit 4 stay in the pipeline" (r4c3_big notes,
   lines 378-381).  These groups are computed, not excluded.
2. Autpgrp check of |Aut(S)|_{3'}: closed.  The r4c3_big notes now record it: "It finished on 8 December 2026 at
   19:32 UTC ... 111 505 lines, as many as the manifests list, and no difference (checked 13 December 2026)" (section
   "Counts").
3. "A second necessary condition could exclude them too: ... It is not implemented." (p9_6576 notes, lines 70-71).
4. c3gen "5. Still to do" (status 22:25 UTC, 8 December): reruns of parents finished before A5/GLT (`rerun9g.sh`),
   and "If the residual rates need it, tier-1 forms of X2a (...), kst and Mov2.4".
5. c3gen section 3, run qfv: closed.  The notes now record the result: the reference computation "finished at 17:11
   UTC with all 23 U of the sample file"; the three U with Aut(S) not a 3-group have T1 = false, so tier 1 keeps
   them, "and there is no mismatch" (three U, not six as first written).
6. c3gen 2.1: the old certificate GCc "is not proved"; "it was removed on 8 December from both `cand9.g` and
   `filt9.h`".
7. c3p3 "5. Still to do": "Random-U checks on parents with residual (e.g. 802170, 803084) and on a parent of the r3c3
   list"; "Possibly B's remaining r4c3 units (u123-u223, ...)"; "Rates and the residual distribution ...".
8. r4c3_425 notes, exploratory part of 7 December (line 441): "Open: E <= Ahat with |EPhi/Phi| = 9 and y not in EPhi
   (sample 125) or EPhi = Ahat; E not containing Phi with y' in yPhi (case gamma); E containing Phi with |S : E| = 3
   or 9 ...".  The notes' header (lines 7-10) calls these sections exploratory; the 8 December case list covers
   every Z-mover.
9. Hyperfocal control on order 3^6: "stopped at 16:45 UTC after about an hour, before the end ... It can be run
   again later if there is time." (q425_trivial_borel notes, lines 82-84).

Computations not finished at 17:12 UTC  [changing]
10. c3p3 on 94 of the 223 units (part 2) and on 2 691 r5c3 parents (part 7); p3 Stage 1a (583 of 672 units).
    Update 19:25 UTC: B's records of part 1 are all recorded (part 1 is final); c3p3 at 4 016 of 7 220 r4c3 parents
    and 1 708 of 4 255 r5c3 parents, with helper C on the tails of both lists from 19:12 UTC
    (`validation/c3p3/notes.md`, section 4); p3 Stage 1a 672 of 672 units at 18:55 UTC.
11. q425 units 9-60, and Stage 2 of q425.201465 and q425.201784 ("Open: q425.201465 and 201784 ... are to be decided
    here", README, 13 December 15:05 UTC).  q469 Stage 1b (707 of 1 318); q453 units 22-23 and its backlog.
    Update 14 December 03:58 UTC: q425.201465 and q425.201784 have 0 systems each, and helper B's last q425 report
    (seq=4: Stage 1a of units 36-40, Stage 1b/2 of units 21-23, 25, 26 and 35-40) is recorded.
12. c3gen on 9 r5c3 parents (part 8), the p9 units listed above, and the 2187#6576 backlog.
    Update 14 December 20:45 UTC: c3p3 has done all 7 220 r4c3 and 4 255 r5c3 parents, and the U-level filter
    of c3gen all 317 parents; q425, q469, q453 and q440 are finished, and so is Stage 1b of p3.  Open are
    Stage 1b of 203 p9 groups (helper C), and Stage 2 of 17 p3 and 21 p9 groups (the progress table of
    `README.md` at 20:45 UTC).
13. known.4: the identification of the 72 systems, and the match in the production run of 2187#9107.
    Update 14 December 00:07 UTC: both done (section 4: known.4 is p9.118925; all 72 systems identified).
    Update 14 December 03:06 UTC: the 13 systems on S_2 = p9.119983 are identified as well (section 4: 5 realizable,
    8 exotic).
14. The text: "At the end of the campaign (about 17 December): rebuild with the final state of r4c3/r5c3"
    (`writeup/README.md`, lines 26-27).

## 6. Disagreements and snapshot differences

* The README table of 16:32 UTC (commit d6cfc52b) against the one used here (17:12 UTC): p9 "Stage 1a 21 of 177
  units done, 90489 groups treated" against "154 of 178 units done, 92283"; c3gen "The U-level filter has done 307
  of the 306 parents" against "308 of the 317 parents (281 of the 281 of r4c3, 16 of the 25 of r5c3, 11 of the 11 of
  r3c3 ...)"; p3 "2112 groups of 565 parents in 565 units" against "2263 groups of 672 parents in 672 units".  The
  entry of 16:50 UTC explains it: `scripts/progress.py` now counts helper A's p9 units and counts parents by family.
* r5c3 c3p3 at 16:50 UTC: table "1542 of 4255 parents done (91194449 groups)", log entry "1540 of the 4255 parents
  of r5c3 done (91 161 401 groups)".
* q453: table of 16:55 UTC (commit ef099bbe) "11005 groups treated, 7452 survive; Stage 1b 2165 done"; log entry of
  16:50 UTC "q453 had 4308 of its 6452 Stage 1a survivors waiting for Stage 1b/2".  Reconciled: the log entry was
  corrected at 17:30 UTC to "about 5300 of its 7452", with the note "this line first said 4308 of 6452; the table of
  16:56 UTC has 7452 survivors and 2165 Stage 1b lines".
* r4c3 Stage 1b survivors: the table had 79 (records so far); B reports 90 for units 1-223 (README, 13 December
  15:05 UTC).  Reconciled at 19:05 UTC: with all of B's records the table has 90.
* 3'-parts: README, 8 December 06:30 UTC: "In every group left, the 3'-part is a power of 2 between 2 and 64"; the
  r4c3_big notes ("Counts"): q453 "1 (M1 bit 4): 657"; the same README entry: "657 of them only because of M1".
* Alt(21): `writeup/scope39_draft.tex` (line 16): "among them are the fusion systems of Alt(21) and Sym(21)"; README,
  13 December 15:05 UTC: "among them are presumably the systems of Alt(21) and Sym(21)" (identification running).
  Settled by README, 13 December 18:55 UTC: "the reference systems so far are Alt(21) = #56, Sym(21) = #72,
  PSU8(2) = #54 and PSU8(2).2 (field)", so "are" is right.
* c3gen notes (introduction): "306 parents and 653 092 483 groups" (r4c3 and r5c3 only); the table: 317 parents,
  with the 11 r3c3 parents.  Consistent: 68 652 567 + 584 439 916 = 653 092 483.
