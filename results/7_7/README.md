<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 7^7 = 823543

2 of the 113 147 groups S of this order have saturated fusion systems F with O_7(F) = 1 and O^7(F) = F.  There are **219** such fusion systems up to isomorphism; **28** are fusion systems of finite groups and
**191** are exotic.  This is Theorem 1.6 of the [paper](../../writing/addendum/addendum.pdf); the column `section` gives the section in which the fusion systems on the group are described.

The number in the file name is the number of the group in the SmallGroups library.

| group | Sylow subgroup of, or name | fusion systems | exotic | section |
|---|---|--:|--:|---|
| [2393](2393.g) | PGL_7(8), B(7,7;0,0,0,0) | 89 | 86 | 8.1 |
| [111015](111015.g) | PSL_3(7) x PSp_4(7) | 130 | 105 | 8.2 |
| **2 groups** | | **219** | **191** | |

* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).
* [`systems.md`](systems.md): a description of every fusion system in one line.
* If the paper has a table for a group, the number of a fusion system in the file is the number in this table.  On the direct products the fusion systems are described in the paper by their constituents
  (Section 2.2), and the numbers in the files are those of the computation. Their descriptions in `systems.md`
  begin with the name of the fusion system, for example `F_1 x F_2`, `(F_1 x F_2)_diag` or `F_1 wr 2`; these names are explained in [`../README.md`](../README.md).
* In the file `2393` the fusion systems are in the order of Table 40 of the paper: the rows are the groups L = O^{7'}(Aut_F(A)) with the module A, where A is the abelian subgroup of index 7,
  then the columns, which are the groups Out_F(S), then the sets of the essential classes V_i and E_i.  The three realizable ones, on the module W_1/W_5 of Alt(7) with only V_0 and A essential,
  have the numbers 54, 55 and 61.
* The computation: [`computations/order77`](../../computations/order77/README.md).
