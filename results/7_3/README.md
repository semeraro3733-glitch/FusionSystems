<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 7^3 = 343

1 of the 5 groups S of this order has saturated fusion systems F with O_7(F) = 1 and O^7(F) = F.  There are **13** such fusion systems up to isomorphism; **10** are fusion systems of finite groups and
**3** are exotic; **2** of the exotic ones are simple.

This classification is not new.  It was obtained by A. Ruiz and A. Viruel, *The classification of p-local finite groups over the extraspecial group of order p^3 and exponent p* (Math. Z. 248, 2004).
The fusion systems were computed again with the programs of this repository, with the same result, and they are stored here in the same format as those of the larger orders.  The columns `simple` and O^{p'}(F)
of [`../index.tsv`](../index.tsv) are explained in Section 11.10 of the [paper](../../writing/addendum/addendum.pdf).

The number in the file name is the number of the group in the SmallGroups library.  The fusion systems 1, ..., 13 are called E_1, ..., E_13 in the paper.

| group | Sylow subgroup of, or name | fusion systems | exotic | simple exotic |
|---|---|--:|--:|--:|
| [3](3.g) | PSL_3(7), 7^{1+2}_+ | 13 | 3 | 2 |

* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).
* [`systems.md`](systems.md): a description of every fusion system in one line, with finite groups.
* The computation: [`computations/small_orders`](../../computations/small_orders/README.md).
