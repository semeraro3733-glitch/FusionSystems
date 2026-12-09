# Checks of scripts/e34.g (7 December 2026)

`scripts/e34.g` drops some candidates of order 3^7 before the Stage 2 setup.
They are the candidates P with |Z(P)| = 3^5, |Phi(P)| = 3 and |N_S(P) : P| = 9.
Such P is 3^{1+2}_+ x 3^4, 3^{1+2}_- x 3^4 or (3^{1+2}_+ o C9) x 3^3.
Let T = Out_S(P), V1 = P/Z(P) (dimension 2) and V2 = Z(P)/Phi(P)
(dimension 4). P is dropped in two cases:

- T acts non-trivially on V1 (extension of the afternoon of 7 December;
  `FS39_E34_NONTRIVIAL`);
- T acts trivially on V1, and its image T2 in GL(V2) = GL_4(3) has order < 9,
  is cyclic, or lies in a class of GL_4(3) without automizer candidates.

The proof is in the header of the script. It uses only:

- that the kernel of psi: Out(P) -> GL(V1) x GL(V2) is a 3-group, so an
  automizer X = Out_F(P) is isomorphic to its image in GL_2(3) x GL_4(3);
- for trivial action on V1: that a strongly 3-embedded subgroup passes to
  X/N when N is a normal 3'-subgroup centralised by a Sylow 3-subgroup, and
  the GL_4(3) table of ../order38/data/gl4_table.g;
- for non-trivial action on V1: the classification of groups with a
  strongly p-embedded subgroup and p-rank 2 (O^{3'}(X/O_{3'}(X)) is simple,
  so the 3-elements of X lie in a perfect subgroup, which projects trivially
  to the soluble GL_2(3)), and for cyclic T the check below that no subgroup
  of GL_4(3) has a non-normal cyclic Sylow 3-subgroup of order 9. The table of
  all 31 classes of subgroups of order 9 of GL_2(3) x GL_4(3) confirms the
  conclusion by computation (check_product.g below).

Before the change, the package spent 25-110 s on each such P. It computed
Out(P), then searched Out(P)/O_3(Out(P)) = GL_2(3) x GL_4(3) (or
C2 x GL_4(3)) and found no candidate.

The same script holds two more filters. `FS39_EabTest` (`FS39_USE_EAB`)
drops an abelian candidate P = C9 x 3^4 with |N_S(P) : P| = 9, unless the
image T2 of Aut_S(P) on W = Omega_1(P)/Agemo_1(P) is a non-cyclic group of
order 9 in row 8 or row 10 of the GL_4(3) table. Aut(P) acts on the factors of
P > Omega_1(P) > Agemo_1(P) > 1 with a 3-group as kernel and with image
GL_1(3) x GL_4(3), where the GL_4(3) part acts on W. So an automizer embeds in
GL_1(3) x GL_4(3), and its image in GL(W) has T2 as Sylow 3-subgroup and a
strongly 3-embedded subgroup, because the GL_1(3) part is a central 2-group.
The argument is the same as for trivial action on V1 above.

The other filter is `FS39_TableTest`
(`FS39_USE_TABLEFILTER`). It drops an elementary abelian candidate for which
the GL_n(3) tables of Stage 2 give no automizer candidate. These are the same
functions that the candidates function of the setup calls for such P
(`FS39_TableCandidates27`, then `FS38_TableCandidates`). So the setup would
reject P anyway, but only after Out(P) and the automizers of all the other
candidates; dropping P first lets the rules (R3a), (R3), (R3') act on what is
left. Both tests work on a fresh copy of P (`SubgroupNC`). With attributes
cached on the candidate objects, the setup took a different path: one r4c3
group went from 35 s to over 500 s.

## The GL_4(3) table (check_table.g, check_table.txt; check_c9.g, check_c9.txt)

- The ten rows of type 3^2 are pairwise non-conjugate under the test
  `FS39_E34Conjugate` used in Stage 2. Their class sizes |GL_4(3)|/|N(T)| add
  up to 188500. The same number comes from counting commuting pairs of
  elements of order 3, so the rows are all the classes of 3^2. The row C9
  likewise accounts for all 74880 cyclic subgroups of order 9.
- Second method: the perfect-subgroup method of the package
  (`FS_PerfectCandidates`) finds candidates exactly for the two rows the table
  has them for. Row 8 is SL_2(9) on GF(9)^2 (10 groups) and row 10 is
  A_6 = Omega^-_4(3) (8 groups); the other 8 rows have none. For non-cyclic T
  of order 9 this method is complete.
- C9: the package's search for 3-soluble candidates gives up here. So
  check_c9.g shows directly that no subgroup of GL_4(3) has a non-normal
  cyclic Sylow 3-subgroup of order 9. For every g outside N(T) (578 double
  cosets N(T) g N(T)), the 3-part of |<T, T^g>| is 27, 81, 243 or 729,
  never 9.
- Random conjugates of the rows are recognised in their own row only (50 of
  50).

## The product table (check_product.g, check_product.txt)

`scripts/e34_product_table.g` (about 13 minutes) computes the 31 classes of
subgroups Tb of order 9 of G = GL_2(3) x GL_4(3), in a permutation
representation of degree 88. It fuses the 463 classes of the Sylow
3-subgroup by invariants and `RepresentativeAction`. For each class it lists
the automizer candidates (`FS_CandidatesInGroup`), stored in
`data/e34_gl2xgl4_table.g`. Only two classes have candidates: 1 x T2 for
T2 in row 8 (311 candidates) and in row 10 (238). The search is complete for
the 29 non-cyclic classes, and marked incomplete for the 2 cyclic ones.

check_product.g verifies:

- Every class size |G|/|N_G(Tb)| is recomputed from normalisers in GL_4(3)
  alone, by Goursat's description of the subgroups of a direct product.
  All 31 agree. They add up to 7058740, the number of subgroups of order 9
  of G counted from the factors: 33 s + 4 n3 elementary abelian ones and
  9 e9/6 cyclic ones, with s = 188500 (check_table.txt), n3 = 41080 and
  e9 = 449280. So the 31 rows are all the classes, each once.
- The 11 classes with pi1(Tb) = 1 are 1 x T2 for the ten rows of type 3^2
  and the row C9 of the GL_4(3) table, each once.
- In all 31 classes, the table has candidates exactly when the rule of
  `FS39_E34Test` keeps the candidate. The two cyclic classes, where the
  package search is incomplete, are excluded by the argument in the header.

## Controls for the abelian test (check_eab.g, check_eab.txt)

The groups S = (C9 x 3^4) : T of order 3^8, for 12 choices of T of order 9
acting on P = C9 x 3^4:

- T acting on 3^4 as each of the ten rows of type 3^2;
- the row C9;
- a T containing the automorphism a -> a^4 of the C9 factor (an element of
  the kernel), so that T2 has order 3.

In each case `FS39_EabTest` agrees with the package's own search for
automizer candidates of P (`ProtoEssentialAutomizerCandidates` without the
Stage 2 candidates function). For rows 8 and 10 the package finds 34 and 27
classes of candidates, and the test keeps P. In the other 10 cases the package
finds none, and the test excludes P. The test takes 4-511 ms; the package's
search takes 13-35 s (0.8 s in the kernel case).

## The known systems (check_systems.g, check_systems.txt)

No essential subgroup of a stored system of order 3^9 (data/systems, 20
groups, 742 essentials counted with multiplicity) is excluded. All three
tests (`FS39_E34Test` with both parts of the rule, `FS39_EabTest`,
`FS39_TableTest`) run on every essential. Among the 742 essentials, 42 have
the type of the e34 rule, 7 are elementary abelian, and none is abelian of
type C9 x 3^4.

- known.5 = UT_3(3) x UT_3(9) has 42 essentials of exactly this type. All
  have Out_S(E) trivial on E/Z(E) and T2 in row 8 (SL_2(9)), so the test
  keeps them.
- The five groups whose codes are kept only by the helpers (r3c4.116444,
  r3c4.124374, r4c4.6980491, r4c4.6981759, r4c4.6984357) have, by the
  descriptions of their systems, no essential of order 3^7 with |Z| = 3^5,
  class 2 and |N:E| = 9, and no abelian essential of order 3^6 with
  |N:E| = 9.

## The candidates of this type in r4c3

In the 35 groups of the r4c3 sample which reach Stage 2 (the reference run
of 7 December, 1279 s), 28 candidates have this type. In 25 of them T acts
non-trivially on V1, with T2 in row 2. In the other 3, T acts trivially on V1,
with T2 in row 6. The first version of the test (trivial action only)
excluded only those 3.

## Stage 2 with and without the filters

The runs use the Stage 2 driver of the r4c3 profile (Stage 1b, then Stage 2,
on one core of a loaded machine). The times are Stage 2 times, summed over
the groups that reach Stage 2.

r4c3 sample (the 55 Stage 1a survivors of the profile, 35 of them in Stage 2;
reference run of 7 December without the filters: 1279 s):

| filters | Stage 2 time | results |
|---|---|---|
| e34 (trivial action on P/Z(P) only) and the table filter | 443 s | the same k and status for all 55 |
| e34 with non-trivial action, table filter | 222 s | the same |
| all three (e34, abelian C9 x 3^4, table filter), the defaults | 4.9 s | the same |

With all three, the reasons in the 35 Stage 2 logs are:

- 31 elementary abelian 3^6 without table candidates;
- 16 classes of 3^7 with non-trivial action on P/Z(P);
- 3 classes of 3^7 with trivial action and T2 in row 6;
- 2 groups with C9 x 3^4 (three classes each), T2 in row 2.

After the exclusions, 23 groups have no candidate left, and 10 are rejected by
(R3a), with a single normal and characteristic candidate left. The slowest
group now takes 1.1 s (p306_16; 137 s before).

r4c4: the 18 groups of the survivor cluster profiled on 7 December. All give
k = 0, as before. The first version of the test excluded the candidate 2187 in
4 groups, whose Stage 2 time dropped from 41-44 s to 0.4-0.8 s; pattern32.g
already excludes it in 11 groups, and 3 groups have none. With all three
filters the 18 groups take 1.8-2.5 s in all.

The filters are on by default from 7 December, 17:35 UTC (`FS39_USE_E34`,
`FS39_USE_EAB`, `FS39_USE_TABLEFILTER` and `FS39_E34_NONTRIVIAL` in
scripts/e34.g).

## The conjugacy test, faster (check_conj.g, check_conj.txt; 9 December 2026)

`FS39_E34Conjugate( basis, Tm )` decides whether the image T2 of Out_S(P) in GL_4(3) (of order 9, not cyclic)
is conjugate to a row of the table: it tried the 48 ordered bases [c, d] of T2 against the basis [a, b] of the
row with `MTX.IsomorphismModules`. A call took about 0.3 s. In Stage 1a, where the tests of this file run
before the automorphism step since 9 December (`validation/stage1a_lazy/README.md`), this was 12.1 s of the
13.1 s of the tests on 2187#9134, lines 41-80 (38 calls from FS39_EabTest;
`validation/stage1a_lazy/e34prof_9134_funcs.txt`).

From 13:06 UTC on 9 December the test compares Jordan types first. A module isomorphism between [a, b] and
[c, d] is a matrix conjugating a^i b^j to c^i d^j, so these elements have the same ranks of x - 1, (x - 1)^2
and (x - 1)^3 (`FS39_E34JT`). The isomorphism test is made only for the bases [c, d] for which these agree for
all eight [i, j] <> [0, 0]. When |Tm| = 9 it is skipped altogether if the multisets of Jordan types of the
elements <> 1 of Tm and of <a, b> differ. Only bases that cannot give an isomorphism are skipped, so the answer
is the same.

check_conj.g compares the new test with the old one (kept in the script as `FS39_E34ConjugateOld`) against the
bases of all ten rows, on: the ten rows themselves, 10 random conjugates of each row, 100 random elementary
abelian subgroups of order 9 of GL_4(3), 20 cyclic subgroups of order 9 and 20 subgroups of order 27. Result:
2500 comparisons, 263 of them conjugate, 0 different; the old test took 802.2 s, the new one 62.2 s.
(The run read the copy of scripts/e34.g before installation, which is identical to the installed file.)
