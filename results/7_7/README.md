<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 7^7 = 823543 (preliminary)

The classification of the saturated fusion systems F with O_7(F) = 1 and O^7(F) = F on the 113 147 groups of this order is finished except for the repetition with the final programs.  2 of the groups have such
fusion systems.

| file | group S | fusion systems | exotic |
|---|---|--:|--:|
| [2393](2393.g) | SmallGroup(7^7,2393), of maximal class, a Sylow 7-subgroup of PGL_7(q) where 7 divides q - 1 exactly | 89 | 86 |
| [111015](111015.g) | SmallGroup(7^7,111015) = 7^{1+2}_+ x SmallGroup(7^4,7) | 130 | 105 |
| **2 groups** | | **219** | **191** |

* `<file>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).
* [`systems.md`](systems.md): a description of every fusion system in one line.
* In the file `2393` the fusion systems are in the order of the table in the note: the rows are the groups L = O^{7'}(Aut_F(A)) with the module A, where A is the abelian subgroup of index 7, then the columns, which are the groups
  Out_F(S), then the sets of the essential classes V_i and E_i.  The three realizable ones, on the module W_1/W_5 of Alt(7) with only V_0 and A essential, have the numbers 54, 55 and 61.
* On the direct products every description begins with the name of the fusion system: the constituents `L_i`, `E_i` and `F(p^n,k,j)`, and `F_1 x F_2`, `(F_1 x F_2)_diag`, `(F_1 x F_2)_diag3`, `F_1 wr 2`, ...  These names are
  explained in [`../README.md`](../README.md).
* The computation: [`computations/order77`](../../computations/order77/README.md); the theorems, tables and proofs are in the note [`order_7_7.pdf`](../../writing/in_progress/order_7_7.pdf).
