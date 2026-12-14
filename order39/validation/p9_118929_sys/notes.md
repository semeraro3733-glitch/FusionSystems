# p9.118929 = C3 x (C3 wr C3) x SmallGroup(81,9) (parent 2187#9107): 75 systems, 21 realizable and 54 exotic (14 December 2026)

The p9 loop here (`scripts/helper_follow.sh p9`, Stage 1b+2 batch on the local survivors of unit 184, parent 2187#9107
of part 8 of `writeup/r4c3r5c3_facts.md`, so r5c3; d(S) = 5) found 75 saturated fusion systems F with O_3(F) = 1 and
O^3(F) = F on p9.118929.  The batch time limit stopped its Stage 2 at Borel subgroup 5 of 374 at 14:08 UTC; the
loop resumed it from the checkpoint at 14:46 UTC and it ended with "# 75 fusion systems (1166441 ms)" at 15:44 UTC
(`logs/stage2_p9.118929.log`; recorded as `logs/stage2_p9.118929_result.log` and `data/systems/p9.118929.g`).
Of the candidates left by Stage 1a, pattern32.g excluded three of order 2187 ("pattern32.g: the candidates of orders [ 2187, 2187, 2187 ] are excluded by the fusion-pattern test; 9 candidates are left"); the 9 left form
5 Aut(S)-classes of proto-essential subgroups, of orders 6561, 6561, 6561, 2187, 2187 ("374 Borel subgroups, 5 of them in the checkpoint (setup 230877 ms)").  In the theorem the group is S_32.

## Verification (`rerun.g`, `rerun.out`; `desc_iso.g`, `desc_iso.out`)

The group is rebuilt from `validation/c3gen/res9x_2187_9107.txt`, line 456 (index - 118473, `units9s_manifest.txt`),
and its code is compared with the line of `data/stage1a/p9/u184_codes.txt` ("#CODE p9.118929 equal to the line of u184_codes.txt: true"; "#S p9.118929: |Z(S)| = 27, exponent 9, nilpotency class 3, rank 5, abelian invariants [ 3, 3, 3, 3, 3 ]").
Stage 2 with the random seed 2 (systems in `systems_118929_seed2.g`, log and checkpoint `stage2_118929_seed2*`):

"#P p9.118929 seed 2: 75 systems, incomplete false, 1147200 ms" and "#P seed 1 (data/systems/p9.118929.g): 75 systems; seed 2: 75; same multiset of descriptions: false".  The descriptions differ in one string only, as for p9.118932
(`validation/p9_118932_sys/notes.md`): in the 8 systems with |Out_F(S)| = 32 whose essential subgroup E of order 3^8
with |Z(E)| = 243 has |Out_F(E)| = 1536, StructureDescription names Out_F(E) as
"C2 x C2 x (((((C2 x C2 x C2 x C2) : C2) : C2) : C3) : C2)" in seed 1 and as
"C2 x C2 x (((((C2 x C2 x C2) : (C2 x C2)) : C3) : C2) : C2)" in seed 2; with the first string replaced by the second,
the two lists of descriptions are equal as multisets.  `desc_iso.g` checks that these 16 groups are isomorphic:
"#P systems with d1 in seed 1: 8, with d2 in seed 1: 0; with d2 in seed 2: 8, with d1 in seed 2: 0" and "#P all 16 groups Out_F(E) of order 1536 isomorphic: true".

## The group (`explore.g`, `explore.out`; `invariants_fast.g`, `invariants_fast.out`)

"#D p9.118929: direct factors [ [ 3, 1 ], [ 81, 7 ], [ 81, 9 ] ], |Z| = 27, class 3, exponent 9": S = C x Y with C = C3 x W = SmallGroup(243,51), W = C3 wr C3, a Sylow 3-subgroup of Alt(12), and
Y = SmallGroup(81,9), a Sylow 3-subgroup of PSL_3(19) (the factors C and Y of the direct products of order 3^8 in the
3^8 addendum, section "Direct products").  "#I p9.118929: |Z(S)| = 27, class 3, exponent 9, d(S) = 5, |S'| = 81, abelian maximal subgroups: 0, 3-rank 6, sectional rank 6".

## The systems are products and diagonal systems (`ident_118929.g`, `ident_118929.out`)

`ident_118929.g` is `validation/p9_118932_sys/ident_118932.g` for this group: S = S1 x S2 with S1 = C and S2 = Y.  It
computes the saturated fusion systems with O_3 = 1 and O^3 = itself on the factors with the package (9 on
SmallGroup(243,51) and 7 on SmallGroup(81,9), as in [PS]), forms the 9 x 7 = 63 products and the diagonal systems
(F1 x F2)_diag for the pairs in which both groups Gamma_{3'}(F_i) have order 2 (systems #6, ..., #9 on C and #5, #6, #7
on Y), and tests each for isomorphism with the 75 stored systems (IsomorphismFusionSystems; the descriptions only order
the tests).

"p9.118929: 63 products and 12 diagonal systems among the stored ones; each stored system matched at most once: true; not matched (further): [  ]".  So the 75 stored systems are exactly the 63 products #i x #j and the 12 diagonal systems
(#i x #j)_diag, i = 6, ..., 9, j = 5, 6, 7; every stored system is matched by exactly one construction.  |Out_F(S)| is 8
for the 15 products with |Out(#i)| = 4 and |Out(#j)| = 2, 32 for the 16 products with |Out(#i)| = 8 and |Out(#j)| = 4,
and 16 for the other 32 products and the 12 diagonal systems: 15, 44 and 16 systems, as in the stored list.

Here #i is the i-th system on the factor as computed by the package.  This is the numbering of the table of factor
systems of the 3^8 addendum in `order38/addendum/tables/sys_factors.tex` (checked here on the essential subgroups and
their automizers): on C, #1 = F(POmega_8^+(2)), #4 = F(Alt(12)), #5 = F(PSU_5(2)), #6 = F(PSU_5(2):2),
#7 = F(SO_8^+(2)), #9 = F(Sym(12)) are realizable and #2, #3, #8 are exotic (with #1 < #7, #4 < #9, #5 < #6, #3 < #8 of
index 2); on Y, #1 = F(PSL_3(19)), #4 = F(^3D_4(2)), #5 = F(PSL_3(19):2) are realizable and #2, #3, #6, #7 are exotic
(with #1 < #5, #3 < #6, #2 < #7).  In the numbering of [PS] used in `order38/addendum_v2` the realizable systems on C
are C_1, C_2, C_5, C_6, C_7, C_8, and on Y they are Y_1, Y_4, Y_5 as here.

## Realizability

By Proposition p:products of the 3^8 addendum, a product or diagonal system is realizable if and only if its
constituents are.  So the realizable systems are the 6 x 3 = 18 products of realizable systems and the 3 diagonal
systems (#i x #5)_diag, i = 6, 7, 9 (for the latter, the subgroup of index 2 of G1 x PSL_3(19):2, G1 = PSU_5(2):2,
SO_8^+(2) or Sym(12), that maps onto the diagonal of the quotient C2 x C2): 21 systems, the stored systems
[3, 10, 13, 16, 17, 21, 26, 31, 34, 41, 42, 45, 48, 49, 51, 60, 61, 62, 63, 65, 67].  The other 54 have an exotic constituent and are exotic.
