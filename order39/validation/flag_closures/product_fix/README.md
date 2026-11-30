# The product route of the flag closures: correction of 30 November 2026

`FS39_FlagProductClosures` (scripts/flag_closures.g) gives the t-closures of x = psi(t) in the image Gm of Out(P) on
the layers of the fixed-point flag of O_3(Out(P)) on P/Phi(P). It applies when x is non-trivial on exactly two layers
and Gm is the direct product of its projections G1, G2 (and the rest).

A closure K is a fibre product of closures K1 <= G1 and K2 <= G2 over an isomorphism th: K1/N1 -> K2/N2:
* N1 and N2 are normal 3'-subgroups;
* th maps x1 N1 to x2 N2.

Conjugation by (c1, c2), with ci in N_{C_Gi(xi)}(Ki), gives the fibre product for (N1^c1, N2^c2, g1^-1 th g2), where
gi is the automorphism induced by ci. With th = be * th0 (be in the stabiliser St of x1 N1 in Aut(K1/N1)), the
closures up to C_Gm(x) are therefore:
* one N1 per N_C1(K1)-orbit and one N2 per N_C2(K2)-orbit;
* be up to the double cosets A1 be A2, where Ai are the automorphisms induced by N_{N_Ci(Ki)}(Ni).

## The two faults

The code before the correction (`product_old.g`):
1. took every normal 3'-subgroup N1 and N2, not one per orbit;
2. called `DoubleCosetRepsAndSizes( St, A2, A1 )`. That gives the double cosets A2 g A1: in GAP,
   `DoubleCosetRepsAndSizes( G, U, V )` lists the double cosets U g V (checked on S5, `dc_test.g`).

## The case: r3c4.1611815

Helper A, unit u538. The check against the descent (`FS39_FLAG_TABLES_CHECK`, for images of order at most 10^8)
stopped the group with "the table closures differ from the descent", 15 against 12. The case data are in
`case_1611815.g`, written by a debug copy of flag_closures.g. `compare.g` gives `compare.out`:
* the layers are [2, 4] and |Gm| = 221184 = 48 * 4608, with G1 = GL(2,3);
* x has Jordan type J2 on the first layer and J2 + J2 on the second;
* the old route gives 15 closures. All are closures, and all 12 classes of the descent occur. One class of order 384
  occurs three times and one of order 192 twice (fault 1);
* the corrected route gives 12 closures, pairwise non-conjugate, with the same classes as the descent.

Stage 2 of r3c4.1611815 with the corrected code: 0 systems in 202 s (`stage2_r3c4.1611815.run`, with the check
against the descent passed; result in logs/stage2_r3c4.1611815_result.log).

## Fault 2 never lost a closure

`stab_check.g` gives `stab_check.out`. It covers every t-closure K of an element t of order 3 in GL(d,3), d = 2..5
(the tables CC_ClosuresGL), and every normal 3'-subgroup N of K. It reports when the stabiliser St of tN in
Aut(K/N) is not abelian:
* for d = 2 and d = 3 all these stabilisers are abelian;
* for d = 4 and d = 5 some are not. For example K/N = 2^4:3 has St = GL(2,4).

Why this settles fault 2:
* FS39_FlagClosures does not treat elementary abelian P, and |P| <= 3^8. So dim P/Phi(P) <= 7.
* The two layers on which x acts have dimensions d1, d2 >= 2 with d1 + d2 <= 7, so one of them has dimension at
  most 3.
* K1/N1 and K2/N2 are isomorphic by an isomorphism mapping x1 N1 to x2 N2, so the two stabilisers are isomorphic.
  Each pair (Ki/Ni, xi Ni) is isomorphic to a pair from the tables, since a closure of xi in Gi <= GL(di,3) is a
  closure in GL(di,3).
* So St is abelian. In an abelian group A1 g A2 = g A1 A2 = A2 g A1, and the two kinds of double cosets coincide.

So the old route found every closure; its only fault was conjugate duplicates.

The duplicates were harmless before FS39_FLAG_DEDUP_ORIGIN (29 November, 22:18 UTC): conjugates under C_Out(P)(t)
were removed after the lift. Since then they are removed only among lifts of the same closure of the image, so
duplicates in the image could leave conjugate closures of Out(P). That means extra work, with no loss of closures.
The correction removes the duplicates at the source. With it, all routes into FS39_FlagLift (tables, transvection
lemma, product route, descent followed by FS_DedupConjugates) give pairwise non-conjugate closures of the image,
which is the assumption of FS39_FLAG_DEDUP_ORIGIN.

## The table route meets the same assumption

`tables_distinct.g` gives `tables_distinct.out`. It covers the tables CC_ClosuresGL for d = 2..5 (every Jordan type
of order 3), which the table route uses:
* every entry is a t-closure;
* no two entries are conjugate under C_GL(d,3)(t).

So the table route also gives pairwise non-conjugate closures of the image.
