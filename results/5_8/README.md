<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 5^8 = 390625

The classification of the saturated fusion systems F with O_5(F) = 1 and O^5(F) = F on the groups of this order is complete.  8 of the groups have such fusion systems.

| file | group S | fusion systems | exotic |
|---|---|--:|--:|
| [S_0](S_0.g) | Sylow 5-subgroup of PSp_4(25); all systems were known (Grazian, Parker, Semeraro and van Beek) | 33 | 28 |
| [S_1](S_1.g) | the centralizer of Z_2(P) in a Sylow 5-subgroup P of the Monster; the nine systems of van Beek | 9 | 9 |
| [S_w](S_w.g) | the second twisted group of the family S_b(q) of the paper | 4 | 4 |
| [7.1287.10020](7.1287.10020.g) | the group B(5,8;0,0,0,0) of maximal class, a Sylow 5-subgroup of PSL_5(q) where 25 divides q - 1 exactly | 30 | 27 |
| [7.1287.10120](7.1287.10120.g) | the group B(5,8;0,1,0,0) of maximal class; all essential subgroups are pearls | 7 | 7 |
| [C5wrC5_x_C5_x_C5](C5wrC5_x_C5_x_C5.g) | (C_5 wr C_5) x C_5 x C_5, a Sylow 5-subgroup of Alt(35) | 13 | 1 |
| [125_3_x_3125_30](125_3_x_3125_30.g) | 5^{1+2}_+ x SmallGroup(5^5,30) | 186 | 175 |
| [625_7_x_625_7](625_7_x_625_7.g) | SmallGroup(5^4,7) x SmallGroup(5^4,7) | 748 | 703 |
| **8 groups** | | **1030** | **954** |

* `<file>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).
* [`systems.md`](systems.md): a description of every fusion system in one line.
* In the files `7.1287.10020`, `7.1287.10120` and `C5wrC5_x_C5_x_C5` the numbers of the fusion systems are those of the tables in the note.  `V_i` and `E_i` are the subgroups of the note, and A is the abelian subgroup
  of index 5.
* On the direct products every description begins with the name of the fusion system: the constituents `L_i`, `E_i` and `F(p^n,k,j)`, and `F_1 x F_2`, `(F_1 x F_2)_diag`, `(F_1 x F_2)_diag3`, `F_1 wr 2`, ...  These names are
  explained in [`../README.md`](../README.md).
* The computation: [`computations/order58`](../../computations/order58/README.md); the theorems, tables and proofs are in the note [`order_5_8.pdf`](../../writing/in_progress/order_5_8.pdf).
