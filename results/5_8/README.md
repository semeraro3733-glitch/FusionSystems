<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 5^8 = 390625

8 groups S of this order have saturated fusion systems F with O_5(F) = 1 and O^5(F) = F.  There are **1030** such fusion systems up to isomorphism; **76** are fusion systems of finite groups and
**954** are exotic; **26** of the exotic ones are simple.  This is Theorem 2.4 and Proposition 11.20 of the [paper](../../writing/addendum/addendum.pdf); the column `section` gives the section in which the fusion systems on
the group are described.

The groups of order 5^8 are not in a library, and their number is not known.  `S_0`, `S_1` and `S_w` are the groups S_b(25) with b = 0, 1 and w, where w generates the multiplicative group
of GF(25).  `7.1287.10020` and `7.1287.10120` are the ids of two descendants of SmallGroup(5^7,1287) in the lists of the computation.

| group | Sylow subgroup of, or name | fusion systems | exotic | simple exotic | section |
|---|---|--:|--:|--:|---|
| [S_0(25)](S_0.g) | PSp_4(25) | 33 | 28 | 2 | 7.1 |
| [S_1(25)](S_1.g) |  | 9 | 9 | 2 | 7.1 |
| [S_w(25)](S_w.g) |  | 4 | 4 | 2 | 7.1 |
| [B(5,8;0,0,0,0)](7.1287.10020.g) | PSU_5(49) | 30 | 27 | 12 | 7.2 |
| [B(5,8;0,1,0,0)](7.1287.10120.g) |  | 7 | 7 | 7 | 7.3 |
| [(5 wr 5) x 5^2](C5wrC5_x_C5_x_C5.g) | Alt(35) | 13 | 1 | 1 | 7.4 |
| [5^{1+2}_+ x SmallGroup(5^5,30)](125_3_x_3125_30.g) | PSL_3(5) x PGL_5(11) | 186 | 175 | 0 | 7.5 |
| [SmallGroup(5^4,7)^2](625_7_x_625_7.g) | PSp_4(5)^2 | 748 | 703 | 0 | 7.5 |
| **8 groups** | | **1030** | **954** | **26** | |

* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).
* [`systems.md`](systems.md): a description of every fusion system in one line.
* If the paper has a table for a group, the number of a fusion system in the file is the number in this table.  On the direct products the fusion systems are described in the paper by their constituents
  (Section 3.2), and the numbers in the files are those of the computation. Their descriptions in `systems.md`
  begin with the name of the fusion system, for example `F_1 x F_2`, `(F_1 x F_2)_diag` or `F_1 wr 2`; these names are explained in [`../README.md`](../README.md).
* The computation: [`computations/order58`](../../computations/order58/README.md).
