<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 5^8 = 390625 (in progress)

The classification of the saturated fusion systems F with O_5(F) = 1 and O^5(F) = F on the groups of this order is finished except for the repetition with the final programs.  The state is in
[`computations/order58`](../../computations/order58/README.md) and in the note [`order_5_8.pdf`](../../writing/in_progress/order_5_8.pdf).

There are 1 030 fusion systems on 8 groups, and 954 of them are exotic.  This folder contains the 53 fusion systems on four of the groups.

| group | | fusion systems | exotic |
|---|---|--:|--:|
| [S_0](S_0.g) | Sylow 5-subgroup of PSp_4(25); all systems were known (Grazian, Parker, Semeraro and van Beek) | 33 | 28 |
| [S_1](S_1.g) | the centralizer of Z_2(P) in a Sylow 5-subgroup P of the Monster; the nine systems of van Beek | 9 | 9 |
| [S_w](S_w.g) | the second twisted group of the family in Section 7 of the paper | 4 | 4 |
| [7.1287.10120](7.1287.10120.g) | the group B(5,8;0,1,0,0) of maximal class; all essential subgroups are pearls | 7 | 7 |

The systems on four more groups are constructed by programs in [`computations/order58/scripts`](../../computations/order58/scripts) and are not stored here:

| group | fusion systems | exotic | program |
|---|--:|--:|---|
| 7.1287.10020 = B(5,8;0,0,0,0), a Sylow 5-subgroup of PSL_5(q), where 25 divides q - 1 exactly | 30 | 27 | `psl5.g` |
| (C_5 wr C_5) x C_5^2, Sylow 5-subgroup of Alt(35) | 13 | 1 | `b4.g` |
| 5^{1+2}_+ x SmallGroup(5^5,30) | 186 | 175 | `products58.g` |
| SmallGroup(5^4,7) x SmallGroup(5^4,7) | 748 | 703 | `products58.g` |

* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).
* [`systems.md`](systems.md): a description of every fusion system in one line.
