<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 3^6 = 729

11 of the 504 groups S of this order have saturated fusion systems F with O_3(F) = 1 and O^3(F) = F.  There are **70** such fusion systems up to isomorphism; **58** are fusion systems of finite groups and
**12** are exotic; **8** of the exotic ones are simple.

This classification is not new.  It was obtained by C. Parker and J. Semeraro, *Algorithms for fusion systems with applications to p-groups of small order* (Math. Comp. 90, 2021; [arXiv:2011.05011](https://arxiv.org/abs/2011.05011)), Theorem 5.5.
The fusion systems were computed again with the programs of this repository, with the same result, and they are stored here in the same format as those of the larger orders.  The columns `simple` and O^{p'}(F)
of [`../index.tsv`](../index.tsv) are explained in Section 11.10 of the [paper](../../writing/addendum/addendum.pdf).

The number in the file name is the number of the group in the SmallGroups library.  The column `section` refers to the appendix of the article of Parker and Semeraro.  The number of a fusion system
in the file is the number in the table given there.  On the groups without a table (the direct products and the types PSL_3(9), PSL_3(25), PSL_4(5) and PSU_4(5)) the numbers are those of the computation.  A few entries in the tables of the article do not agree with the computed fusion systems; they are listed in
[`computations/small_orders`](../../computations/small_orders/README.md).

| group | Sylow subgroup of, or name | fusion systems | exotic | simple exotic | section |
|---|---|--:|--:|--:|---|
| [95](95.g) | PSL_3(109), B(3,6;0,0,0,0) | 7 | 4 | 2 | A.5.1 |
| [97](97.g) | B(3,6;0,0,1,0) | 2 | 2 | 1 | A.5.2 |
| [98](98.g) | B(3,6;0,0,2,0) | 2 | 2 | 1 | A.5.3 |
| [99](99.g) | B(3,6;0,1,0,0) | 1 | 1 | 1 | A.5.4 |
| [100](100.g) | B(3,6;0,1,1,0) | 3 | 3 | 3 | A.5.5 |
| [149](149.g) | G_2(3) | 2 | 0 | 0 | A.5.6 |
| [307](307.g) | PSL_4(3) | 10 | 0 | 0 | A.5.7 |
| [321](321.g) | PSU_4(3) | 13 | 0 | 0 | A.5.8 |
| [453](453.g) | PSL_3(3) x PSL_3(3) | 21 | 0 | 0 | A.5.9 |
| [469](469.g) | PSL_3(9) | 5 | 0 | 0 | A.5.10 |
| [479](479.g) | Alt(15), (3 wr 3) x 3^2 | 4 | 0 | 0 | A.5.11 |
| **11 groups** | | **70** | **12** | **8** | |

* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).
* [`systems.md`](systems.md): a description of every fusion system in one line, with finite groups.
* The computation: [`computations/small_orders`](../../computations/small_orders/README.md).
