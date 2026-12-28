<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 5^5 = 3125

1 of the 77 groups S of this order has saturated fusion systems F with O_5(F) = 1 and O^5(F) = F.  There are **58** such fusion systems up to isomorphism; **3** are fusion systems of finite groups and
**55** are exotic; **45** of the exotic ones are simple.

This classification is not new.  It was obtained by C. Parker and J. Semeraro, *Algorithms for fusion systems with applications to p-groups of small order* (Math. Comp. 90, 2021; [arXiv:2011.05011](https://arxiv.org/abs/2011.05011)), Theorem 5.2.
The fusion systems were computed again with the programs of this repository, with the same result, and they are stored here in the same format as those of the larger orders.  The columns `simple` and O^{p'}(F)
of [`../index.tsv`](../index.tsv) are explained in Section 11.10 of the [paper](../../writing/addendum/addendum.pdf).

The number in the file name is the number of the group in the SmallGroups library.  The column `section` refers to the appendix of the article of Parker and Semeraro.  The number of a fusion system
in the file is the number in the table given there.  On the groups without a table (the direct products and the types PSL_3(9), PSL_3(25), PSL_4(5) and PSU_4(5)) the numbers are those of the computation.

| group | Sylow subgroup of, or name | fusion systems | exotic | simple exotic | section |
|---|---|--:|--:|--:|---|
| [30](30.g) | PGL_5(11), B(5,5;0,0,0,0) | 58 | 55 | 45 | A.4.3 |

* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).
* [`systems.md`](systems.md): a description of every fusion system in one line, with finite groups.
* The computation: [`computations/small_orders`](../../computations/small_orders/README.md).
