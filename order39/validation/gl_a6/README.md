# The A6 candidates missing from the GL_5(3) and GL_6(3) look-up tables (14 December 2026)

## The finding

Stage 2 takes the automizer candidates of an elementary abelian candidate E of
rank 5 or 6 with Aut_S(E) = T elementary abelian of order 9 from the look-up
tables `../../../order38/data/gl5_3x3_table.g` and `gl6_3x3_table.g`
(`FS38_TableCandidates` in `order38/scripts/reduce.g`). The tables were built by
`order38/scripts/gl5direct.g` and `gl6direct.g` from a list of the possible
residua O^{3'}(H) and their modules. For A6 = Omega_4^-(3) these scripts assumed
that Ext^1 of the trivial module by the natural module 4 is one-dimensional,
which gives one non-split module 1/4 and its dual 4/1 (the quotient of the
permutation module of A6 on 6 points by the constants, and the augmentation
module).

In fact H^1(A6, 4) has dimension 2. For SL_2(9), the module 4 is
L(1) (x) L(1)^(3), and this is the one non-trivial module of SL_2(3^2) with
H^1 = F_9. Checked directly: M4:A6 has 9 classes of complements to M4
(`h1.g`; `a6ext.g` with output `a6ext.out` sorts the 9 complements of M4 in M4:A6 into GL_5(3)-classes; `gla6.g` below enumerates the complements).
So there are four non-split extensions in each direction up to scalars, and
the outer automorphisms of A6 leave two classes in each direction.

## The audit (`gla6.g`, output `gla6.out`)

`gla6.g` enumerates the GL_n(3)-classes of subgroups Y = A6 with composition
factors 4, 1 (n = 5) and 4, 1, 1 (n = 6):
- every module with a trivial quotient comes from a complement in the affine
  group of a 5-dimensional class;
- the others are duals of these.

The classes are compared up to GL_n(3)-conjugacy: modules agree up to a twist
by Aut(A6).

| n | Classes of A6 | Already residua in the tables | Missing |
|---|---|---|---|
| 5 | 5 | 3 | 2 (all of T# of Jordan type J3+J2; socle 4 or 1) |
| 6 | 9 | 4 (+ the irreducible 6) | 5 |

The 5 missing classes in GL_6(3) are:
- 5'' + 1 and 5''' + 1, from the two new 5-dimensional classes;
- (1+1)/4 and 4/(1+1);
- a uniserial 1/4/1 other than the permutation module, with all of T# of type J3+J3.

For each missing class, the candidates are the groups H with Y <= H <= N(Y),
|H|_3 = 9 and a strongly 3-embedded subgroup, one per N(Y)-class (as in the
tables, one per N_{GL}(T)-class).

The Sylow 3-subgroup T of every missing class is conjugate to the group T of a
row that the tables already have:

| Table | Rows | Old candidates | Extra candidates |
|---|---|---|---|
| GL_5 | 3, 4 | M11, 2 x M11 | 5 each |
| GL_6 | 7, 8 | M11 5 + 1 | 16 each |
| GL_6 | 9, 10 | M11 6-dimensional | 8 each |
| GL_6 | 5 | the irreducible 6 of A6, 2.L3(4), ... | 5 |

So the admissible classes of T are unchanged:
- the Stage 1a test (`FS38_GLAdmissibleMats`) is unaffected;
- `FS39_TableTest` and `FS39_ExtraspecialExcluded` are unaffected (both only
  ask whether a row has candidates);
- `pattern32.g` is unaffected (it rests on the classification of the groups
  with a strongly 3-embedded subgroup, not on the tables);
- the C3 closure tables are unaffected (A6 has Sylow 3^2).

Only Stage 2 can have missed automizer candidates, for E with T in one of the
grown rows.

## The correction

- `order38/data/gl56_a6_extra.g` contains the extra candidates; it is a copy of
  `gla6_extra.g` with a header.
- `order38/scripts/reduce.g` (`FS38_AddA6Extra`) appends them to the rows when
  the tables are read. `FS38_NO_A6_EXTRA := true` gives the old tables.
- `check_tables.g` (output `check_tables.out`) checks the grown rows. Every
  candidate contains T as its Sylow 3-subgroup and has a strongly 3-embedded
  subgroup, and no two candidates of a row are N_{GL_n(3)}(T)-conjugate. Row
  sizes are now:
  - GL_5: rows 3 and 4 have 7 candidates each;
  - GL_6: row 5 has 44, rows 7 and 8 have 21 each, rows 9 and 10 have 10 each.
- Installed at 08:52 UTC on 14 December 2026 and merged in PR 488 (bce45f5).
  Stage 2 runs started after that use the corrected tables. Helpers A, B and C
  were asked to update the two files in their worktrees (08:57 UTC).

## Affected results

`scan1a.py` (output `scan1a.out`) lists the Stage 1a survivors with an
elementary abelian candidate of rank 5 or 6 and N_S(E)/E = 3^2. The local
record files gave:

| Data | Groups | Stage 1b survivors |
|---|---|---|
| 3^8 (`order38/data/archive`) | 70 | 70 |
| q469 | 1318 | 270 |
| r3c3 | 4 | 4 |
| p9 u189/u190 | 47 | Stage 1b pending |

The helpers scan their own records.

`probe.g` computes, for these groups, the table row of each such E. A group is
affected when some E has its T in a grown row. Probe outputs are `probe1.out`
(3^8, r3c3, p9) and `probe2.out` (q469). The affected groups get a new Stage 2
run:
- 3^8: `order38/scripts/rerun_stage2_a6.g`, results in
  `order38/data/stage2_a6_<k>.txt`;
- 3^9: `FS39_RunStage2`.

### Results (complete, 11:20 UTC 14 December)

3^8 (`probe1.out`, all 70 groups): four groups have an E with T in a grown
GL_6 row; the other 66 only use GL_5 row 1 or GL_6 rows 2 and 6.

All four reruns give the old number of systems (logs in `order38/logs/stage2a6/`), so the
correction of the tables changes no 3^8 result.

| Group | Row | Old k | New k |
|---|---|---|---|
| 40881 | GL_6 row 9 | 0 | 0 (`stage2_a6_1.txt`, 16.6 s) |
| 390249 | GL_6 row 7 | 0 | 0 (`stage2_a6_3.txt`, 1030.6 s; finished 11:13 UTC) |
| 704128 = Syl_3(PSp_4(9)) | GL_6 row 5 | 25 | 25 (`stage2_a6_2.txt`, 73.9 s); the 25 descriptions equal the old ones |
| 1387989 | GL_6 row 8 | 0 | 0 (`stage2_a6_2.txt`, 23.6 s) |

`probe1.out` stopped at the first r3c3 group with an error: here
`data/groups/r3c3.txt` is empty, and the r3c3 codes are in
`data/stage1a/r3c3/u*_codes.txt`. The 4 r3c3 groups and the 47 p9 groups are
probed again in `probe1b.out`: the code lines are read from the unit files into
`FS39_FamilyCache` first. `probe1b.out` is complete (#DONE, 10:10 UTC): all 51
groups (r3c3 241624, 241625, 241700, 374093 and p9 131054-133371) have three
classes of E with T in GL_6 row 6, which did not grow. So none is affected.

q469 (`probe2.out`): complete (#DONE, about 10:30 UTC). All 270 groups give
only GL_5 row 1 (226 with one such E, 44 with two), so none is affected.

Helpers (from their messages; their scans cover their own record files):
- A, p9: 17347 hits (17318 rank 5, 29 rank 6). `probe.g` ran over all 9084
  groups that were Stage 1b survivors (8849) or pending (235) at 09:10 UTC, from 09:07
  to 18:15 UTC on 14 December (A's message of 18:16 UTC). GL_5 row 1 for 9055 groups
  (9004 with one such E, 45 with two, 6 with three; 9112 E in all), GL_6 row 6 for
  29 groups (three E each; 87 E). No group has T in a grown row, so none is affected.
- B, p9 u141/u142 (2187#6576): 4801 hits. `probe.g` runs over 4641 groups. So
  far all are GL_5 row 1 or have no such E, including the 3 groups with systems
  (86257, 86064, 86076).
- C, p9 u167/u168: 5022 hits, with 60 Stage 1b survivors. All 60, including
  106293-106298, give only GL_5 row 1: not affected, and k = 0 stands.
  C's q425 u51 block (126 hits): Stage 2 there was decided by Lemma U51 and the
  e34 tables, not by these rows. `probe.g` gives GL_6 row 6, which did not
  grow, for the 56 groups done so far.
- No hits in r3c4, r4c3, r4c4, r3c5, q453 or p3.

### The builder's other assumptions (`h1_others.g`, output `h1_others.out`)

`gl5direct.g` and `gl6direct.g` also assume H^1 values for the other residua
with modules of dimension at most 6 that have trivial composition factors.
`h1_others.g` computes dim H^1 with `OneCocycles` in the affine group:

| Residuum | Module | dim H^1 | Builder |
|---|---|---|---|
| A6 | 4 | 2 | assumed 1: the error above |
| SL_2(9) | 4 (faithful) | 0 | 0 |
| M11 | 5, 5' | 0, 1 | 0, 1 |

The perfect groups of order 20160·2^k (k <= 4) whose quotient by the centre is
L3(4) have no non-trivial irreducible GF(3)-module of dimension at most 5:
- 20160#4, #5;
- 40320#3, #4;
- 80640#2, #3, #4;
- 161280#2;
- 322560#6.

So there are no other missing candidates of this kind.

### 7^6

The 7^6 tables are unaffected. The GL_4(7) table with T = 7^2
(`order76/scripts/noncyclic_tables.g`) is the only one with T non-cyclic. A
group with Sylow 7-subgroup 7^2 and a strongly 7-embedded subgroup in GL_4(7)
has O^{7'} = SL_2(49) or L_2(49) = Omega_4^-(7). Both act irreducibly on the
4-dimensional space, so there are no trivial composition factors. An E of rank
5 in a group of order 7^6 has T cyclic.

### Publishing note

PR 488 (bce45f5) contained only the order39 part of the correction, because
`scripts/publish.sh` stages only order39. `publish.sh` now also stages
`order38/scripts`, `order38/data/gl56_a6_extra.g`,
`order38/data/stage2_a6_*.txt` and `order38/logs/stage2a6`. PR 489 (merge
f4bbcde5) contains the order38 files.

## Other uses of the tables

- `scripts/e7r4.g` (p9.89815) takes the GL_6(3) candidates of the hyperplane
  through `FS38_GLTables[6]`, so it now uses the corrected rows.
- The 7^6 tables (GL_n(7), n <= 5) are not affected: see the section 7^6
  above. (For SL_2(49) the module with non-zero H^1 is L(5) (x) L(1)^(7), of
  dimension 12; the 4-dimensional module L(1) (x) L(1)^(7) has H^1 = 0.)
