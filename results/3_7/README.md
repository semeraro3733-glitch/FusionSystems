<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 3^7 = 2187

8 of the 9 310 groups S of this order have saturated fusion systems F with O_3(F) = 1 and O^3(F) = F.  There are **88** such fusion systems up to isomorphism; **43** are fusion systems of finite groups and
**45** are exotic; **5** of the exotic ones are simple.

This classification is not new.  It was obtained by C. Parker and J. Semeraro, *Algorithms for fusion systems with applications to p-groups of small order* (Math. Comp. 90, 2021; [arXiv:2011.05011](https://arxiv.org/abs/2011.05011)), Theorem 5.7.
The fusion systems were computed again with the programs of this repository, with the same result, and they are stored here in the same format as those of the larger orders.  The columns `simple` and O^{p'}(F)
of [`../index.tsv`](../index.tsv) are explained in Section 11.10 of the [paper](../../writing/addendum/addendum.pdf).

The number in the file name is the number of the group in the SmallGroups library.  The column `section` refers to the appendix of the article of Parker and Semeraro.  The number of a fusion system
in the file is the number in the table given there.  On the groups without a table (the direct products and the types PSL_3(9), PSL_3(25), PSL_4(5) and PSU_4(5)) the numbers are those of the computation.  A few entries in the tables of the article do not agree with the computed fusion systems; they are listed in
[`computations/small_orders`](../../computations/small_orders/README.md).

| group | Sylow subgroup of, or name | fusion systems | exotic | simple exotic | section |
|---|---|--:|--:|--:|---|
| [366](366.g) | PSU_4(8), 9 wr 3 | 2 | 0 | 0 | A.6.1 |
| [386](386.g) | PGU_3(53), B(3,7;0,0,0,0) | 7 | 5 | 5 | A.6.2 |
| [2007](2007.g) | Suz, Ly | 3 | 0 | 0 | A.6.3 |
| [8705](8705.g) | PSL_3(3) x PSp_4(3) | 30 | 10 | 0 | A.6.4 |
| [8707](8707.g) | PSL_3(3) x B(3,4;0,0,2,0) | 10 | 10 | 0 | A.6.5 |
| [8709](8709.g) | PSL_3(3) x PSL_3(19) | 34 | 20 | 0 | A.6.6 |
| [8713](8713.g) | PGammaL_6(4) | 1 | 0 | 0 | A.6.7 |
| [9035](9035.g) | Co_3 | 1 | 0 | 0 | A.6.8 |
| **8 groups** | | **88** | **45** | **5** | |

* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).
* [`systems.md`](systems.md): a description of every fusion system in one line, with finite groups.
* The computation: [`computations/small_orders`](../../computations/small_orders/README.md).
