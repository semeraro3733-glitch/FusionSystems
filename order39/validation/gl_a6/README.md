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

Results: (to be filled in)

## Other uses of the tables

- `scripts/e7r4.g` (p9.89815) takes the GL_6(3) candidates of the hyperplane
  through `FS38_GLTables[6]`, so it now uses the corrected rows.
- The 7^6 tables (GL_n(7), n <= 5) are not affected by this point. For
  SL_2(49) the module with non-zero H^1 is L(5) (x) L(1)^(7), of dimension 12,
  and the 4-dimensional module L(1) (x) L(1)^(7) has H^1 = 0. To be
  rechecked against the builder of those tables.
