<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 5^6 = 15625

15 of the 684 groups S of this order have saturated fusion systems F with O_5(F) = 1 and O^5(F) = F.  There are **102** such fusion systems up to isomorphism; **48** are fusion systems of finite groups and
**54** are exotic; **23** of the exotic ones are simple.

This classification is not new.  It was obtained by C. Parker and J. Semeraro, *Algorithms for fusion systems with applications to p-groups of small order* (Math. Comp. 90, 2021; [arXiv:2011.05011](https://arxiv.org/abs/2011.05011)), Theorem 5.5.
The fusion systems were computed again with the programs of this repository, with the same result, and they are stored here in the same format as those of the larger orders.  The columns `simple` and O^{p'}(F)
of [`../index.tsv`](../index.tsv) are explained in Section 11.10 of the [paper](../../writing/addendum/addendum.pdf).

The number in the file name is the number of the group in the SmallGroups library.  The column `section` refers to the appendix of the article of Parker and Semeraro.  The number of a fusion system
in the file is the number in the table given there.  On the groups without a table (the direct products and the types PSL_3(9), PSL_3(25), PSL_4(5) and PSU_4(5)) the numbers are those of the computation.  A few entries in the tables of the article do not agree with the computed fusion systems; they are listed in
[`computations/small_orders`](../../computations/small_orders/README.md).

| group | Sylow subgroup of, or name | fusion systems | exotic | simple exotic | section |
|---|---|--:|--:|--:|---|
| [240](240.g) | PSL_3(5) x PSL_3(5) | 12 | 0 | 0 | A.5.12 |
| [276](276.g) | PSL_3(25) | 10 | 0 | 0 | A.5.13 |
| [609](609.g) | PSL_4(5) | 8 | 0 | 0 | A.5.14 |
| [616](616.g) | PSU_4(5) | 5 | 0 | 0 | A.5.15 |
| [630](630.g) | B(5,6;0,0,0,0) | 5 | 5 | 2 | A.5.16 |
| [631](631.g) | Alt(25), 5 wr 5 | 37 | 29 | 10 | A.5.17 |
| [632](632.g) | B(5,6;0,0,2,0) | 5 | 5 | 2 | A.5.18 |
| [633](633.g) | B(5,6;0,0,3,0) | 5 | 5 | 2 | A.5.19 |
| [634](634.g) | B(5,6;0,0,4,0) | 5 | 5 | 2 | A.5.20 |
| [636](636.g) | B(5,6;0,1,0,0) | 1 | 1 | 1 | A.5.21 |
| [639](639.g) | B(5,6;0,1,1,0) | 1 | 1 | 1 | A.5.22 |
| [640](640.g) | B(5,6;0,1,2,0) | 1 | 1 | 1 | A.5.23 |
| [641](641.g) | B(5,6;0,1,3,0) | 1 | 1 | 1 | A.5.24 |
| [642](642.g) | B(5,6;0,1,4,0) | 1 | 1 | 1 | A.5.25 |
| [643](643.g) | G_2(5) | 5 | 0 | 0 | A.5.26 |
| **15 groups** | | **102** | **54** | **23** | |

* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).
* [`systems.md`](systems.md): a description of every fusion system in one line, with finite groups.
* The computation: [`computations/small_orders`](../../computations/small_orders/README.md).
