# p9.118932 = C3 x (C3 wr C3) x SmallGroup(81,8) (parent 2187#9107): 22 systems, all exotic (14 December 2026)

The p9 loop here (`scripts/helper_follow.sh p9`, Stage 1b+2 batch started at 14:11 UTC on the local survivors of
unit 184, parent 2187#9107 of part 8 of `writeup/r4c3r5c3_facts.md`, so r5c3; d(S) = 5) found 22 saturated fusion
systems F with O_3(F) = 1 and O^3(F) = F on p9.118932: "22 fusion systems (750804 ms)" at 14:36 UTC
(`logs/stage2_p9.118932.log`; recorded as `logs/stage2_p9.118932_result.log` and `data/systems/p9.118932.g`).
Stage 1a left 6 candidates (orders 6561, 6561, 6561, 2187, 2187, 2187); pattern32.g excluded one of order 2187, and the
other 5 form 5 Aut(S)-classes; 374 Borel subgroups (setup 230582 ms).  In the theorem the group is S_27.

## Verification (`rerun.g`, `rerun.out`)

The group is rebuilt from `validation/c3gen/res9x_2187_9107.txt`, line 459 (index - 118473, `units9s_manifest.txt`),
and its code is compared with the line of `data/stage1a/p9/u184_codes.txt` ("#CODE p9.118932 equal to the line of
u184_codes.txt: true"; "#S p9.118932: |Z(S)| = 27, exponent 9, nilpotency class 3, rank 5, abelian invariants
[ 3, 3, 3, 3, 3 ]").  Stage 2 with the random seed 2 (systems in `systems_118932_seed2.g`, log and checkpoint
`stage2_118932_seed2*`):

"#P p9.118932 seed 2: 22 systems, incomplete false, 721998 ms" and "#P seed 1 (data/systems/p9.118932.g): 22
systems; seed 2: 22; same multiset of descriptions: false".  The descriptions differ in one string only.  In one system
with |Out_F(S)| = 32, take the essential subgroup E of order 3^8 with |Z(E)| = 243.  StructureDescription gives its
Out_F(E), of order 1536, as "C2 x C2 x (((((C2 x C2 x C2 x C2) : C2) : C2) : C3) : C2)" in seed 1 and as
"C2 x C2 x (((((C2 x C2 x C2) : (C2 x C2)) : C3) : C2) : C2)" in seed 2.  StructureDescription does not name groups
canonically.  `desc_iso.g` (`desc_iso.out`) checks that the two groups are isomorphic: "#P Out_F(E) of seed 1 and
seed 2 isomorphic: true (4935 ms)".  StructureDescription, called again there on the seed-1 group, gives the seed-2
string ("#P StructureDescription now: ...").

## The group (`explore.g`, `explore.out`; `invariants_fast.g`, `invariants_fast.out`)

S = C3 x W x X with W = SmallGroup(81,7) = C3 wr C3 and X = SmallGroup(81,8) = B(3,4;0,0,2,0) ("direct factors
[ [ 3, [ 3, 1 ] ], [ 81, [ 81, 7 ] ], [ 81, [ 81, 8 ] ] ]").  So S = C x X with C = C3 x W = SmallGroup(243,51), a
Sylow 3-subgroup of Alt(12).  In the 3^8 addendum (section "Direct products"), C and X are factors of the direct
products of order 3^8, with the systems C_1, ..., C_9 = F(3^5,51,j) and X_1, X_2 = F(3^4,8,j) of [PS]; C_1, C_2,
C_5, C_6, C_7, C_8 are realizable, C_3, C_4, C_9, X_1 and X_2 are exotic (X is a Sylow 3-subgroup of no finite group),
and C_1 < C_6, C_2 < C_7, C_4 < C_9, C_5 < C_8, X_1 < X_2 are the inclusions of index 2.

| Group | Z(S) | class | exponent | d(S) | S' | abelian maximal subgroups | 3-rank | sectional rank |
|---|---|---|---|---|---|---|---|---|
| p9.118932 = S_27 | [3, 3, 3] | 3 | 9 | 5 | order 81 | 0 | 6 | 6 |
| p9.118925 = S_1 = known.4 | [3, 3, 3] | 3 | 9 | 5 | order 81 | 0 | 7 | 7 |

S_1 = known.4 = Syl_3(Alt(21)) = C3 x W x W has the same parent, and so has p9.118929 = C3 x W x SmallGroup(81,9)
(`validation/p9_118929_sys/explore.out`), whose Stage 2 was cut off by the batch time limit at Borel 5 of 374 at
14:08 UTC, resumed at 14:46 UTC and found 75 systems at 15:44 UTC.  `explore.out` also lists the normal subgroups of S_27 of orders 81, 243 and 3^8
by isomorphism type, next to those of S_1.

## The systems are products and diagonal systems (`ident_118932.g`, `ident_118932.out`)

`ident_118932.g` is `validation/r4c4_products/ident_products.g` (used for the direct products of r4c4, r4c5 and
r6c3.52310 in Section 3^9.products of the draft) with one change: S, with three direct factors, is treated as S1 x S2
with S1 = C3 x W ("S1 = C3 x W: [ 243, 51 ], S2 = X: [ 81, 8 ], S = S1 x S2: true").  It computes the saturated fusion
systems with O_3 = 1 and O^3 = itself on the factors with the package (9 on SmallGroup(243,51), 2 on SmallGroup(81,8),
as in [PS]), forms the 9 x 2 products and the diagonal systems (F1 x F2)_diag for the pairs in which both groups
Gamma_{3'}(F_i) have order 2, and tests each for isomorphism with the 22 stored systems.

"p9.118932: 18 products and 4 diagonal systems among the stored ones; each stored system matched at most once: true;
not matched (further): [  ]".  So the 22 stored systems are exactly the 18 products #i x #j and the 4 diagonal systems
(#i x #2)_diag, i = 6, ..., 9 ("diagonal (#6 x #2)_diag: |Out_D(S)| = 16, contained in the product: true; stored [ 10 ]",
and so on).  Here #i is the i-th system on the factor as computed by the package, which need not be the numbering of
[PS].  The systems #6, ..., #9 on C are those with |Out_F(S)| = 8 and |Gamma_{3'}| = 2, and #2 on X is X_2.

Each match is a test with IsomorphismFusionSystems; the descriptions only order the tests.  One match was found among
the stored systems with another description: the product #7 x #2 and the stored system 22.  The constructed system
names Out_F(E), of order 1536, as "C2 x C2 x (((((C2 x C2 x C2 x C2) : C2) : C2) : C3) : C2)" and the stored one as
"C2 x C2 x (((((C2 x C2 x C2) : (C2 x C2)) : C3) : C2) : C2)"; this is the same naming effect as in the seed-2 run.

|Out_F(S)| is 8 for the 5 products #i x #1 with i <= 5, and 32 for the 4 products #i x #2 with i >= 6.  It is 16 for
the other 9 products and for the 4 diagonal systems.  This gives 5, 13 and 4 systems, as in the stored list and in
seed 2.

## Realizability

By Proposition p:products of the 3^8 addendum, a product or diagonal system is realizable if and only if its
constituents are.  Every system here has a constituent X_1 or X_2 on X, and both are exotic.  So all 22 systems on
S_27 are exotic, and the theorem count becomes 45 groups and 505 systems, 245 realizable and 260 exotic
(provisional while p9 and p3 are running).
