# The smaller orders

The saturated fusion systems F with O_p(F) = 1 and O^p(F) = F on the groups of order 3^3, ..., 3^7, 5^3, ..., 5^6 and 7^3, ..., 7^5.  Their classification is not new:

* order p^3: A. Ruiz and A. Viruel, *The classification of p-local finite groups over the extraspecial group of order p^3 and exponent p* (Math. Z. 248, 2004), called [RV04] below;
* the other orders: C. Parker and J. Semeraro, *Algorithms for fusion systems with applications to p-groups of small order* (Math. Comp. 90, 2021; [arXiv:2011.05011](https://arxiv.org/abs/2011.05011)), called [PS21].

Here the fusion systems were computed again with the programs of this repository, in order to have all of them in the folder [`results`](../../results/README.md) in one format, with generators, and with the same
additional information as for the larger orders: which of them are simple, and what O^{p'}(F) is.  The numbers of groups and of fusion systems are those of [RV04] and [PS21].

## What was done

| orders | groups | programs | fusion systems with generators |
|---|---|---|---|
| 3^3, ..., 3^7 | all groups | `scripts/all_groups.g`, `scripts/systems.g`, which use Stage 1a and Stage 2 of the orders 3^8 and 3^9 | `data/3_<n>/` |
| 5^3, ..., 5^6 | all groups | see [`../order57/README.md`](../order57/README.md) | `../order57/validation/5_<n>/data/systems/` |
| 7^3, 7^4, 7^5 | all groups | see [`../order76/README.md`](../order76/README.md) | `../order76/validation/7_<n>/data/systems/` |

* `logs/all_3_<n>.txt`: one line for every group of order 3^n, n = 4, ..., 7, with the reason for its rejection or the number of fusion systems.
* The numbers of the fusion systems in `results/` are those of the tables in the appendix of [PS21].  On the direct products and on the four groups of type PSL_3(9), PSL_3(25), PSL_4(5) and PSU_4(5), for which there is no
  table, they are the numbers of the computation.  `results/build/make_results.g` contains the permutations.
* The finite groups are those in the tables of [RV04] and [PS21] (`results/build/small.tsv`).  On the four groups without a table every fusion system is that of an extension of the simple group; the program
  `scripts/extensions.g` finds out which one (`logs/extensions.txt`).
* Checks: every fusion system in `results/` was tested for saturation, O_p(F) = 1 and O^p(F) = F (`results/check.g` with `SAT := 1`, no failures).  The orders of Out_F(S), the types of the essential subgroups and the
  orders of their automizers were compared with the tables of [PS21].  Simple finite groups in the tables give simple fusion systems, and for the extensions L.X in the tables, with L simple and X a group of order prime to p,
  the computed O^{p'}(F) is the fusion system of L.

## Differences from the tables of [PS21]

At the following places the tables (in the version on arXiv) and the computed fusion systems do not agree.  These seem to be misprints; the last column says how one can see it.  The numbers of fusion systems, and so the theorems
of [PS21], are not affected.

| group | row | in the table | computed | reason |
|---|---|---|---|---|
| 3^6, 95 | 4, 5, 6 | V_1 and V_2 are not marked as F-conjugate | V_1 and V_2 are F-conjugate | an element of Out_F(S) = 2 x 2 interchanges them, as in the table for the group 9 of order 3^4 |
| 3^6, 100 | all | the essential subgroups are called V_1 and V_2 | with the presentation in [PS21] they are V_0 and V_2 | the elements s, s s_1, s s_1^2 have the orders 3, 9, 3 |
| 3^6, 321 | 13 | Out_F(R) = SL_2(3) o SDih(16), of order 192 | order 384 | Out_F(S) has order 32, and a group Out_F(R) with four Sylow 3-subgroups then has order 4 * 3 * 32 |
| 5^6, 631 | 4 | A and V_0 are essential | A and E_0 are essential | Out_F(A) = Sym(5) acts irreducibly on A.  An element that acts on S/A as a, of order 4, acts on Z(S) as 1 or -1; for V_0 it would have to act as a^-1 |
| 5^6, 643 | 3 | Out_F(Q) = 4 o 2^{1+4}_-.Alt(5) | 4 o 2^{1+4}_-.Sym(5), of order 7680 | the Baby Monster has a subgroup 5^{1+4}_+ : 2^{1+4}_-.Alt(5).4 |
| 3^7, 8713 | 1 | Out_F(S) = 2 x SDih(16) | 2 x Dih(8) | Out_F(A) = 2 x Sym(6), where the normalizer of a Sylow 3-subgroup is 2 x 3^2:Dih(8) |
| 3^7, 9035 | 1 | Out_F(S) = 2 x Dih(8) | 2 x SDih(16) | Out_F(A) = 2 x M_11, where the normalizer of a Sylow 3-subgroup is 2 x 3^2:SDih(16) |
