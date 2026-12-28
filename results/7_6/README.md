<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 7^6 = 117649

6 of the 860 groups S of this order have saturated fusion systems F with O_7(F) = 1 and O^7(F) = F.  There are **273** such fusion systems up to isomorphism; **124** are fusion systems of finite groups and
**149** are exotic; **51** of the exotic ones are simple.  This is Theorem 2.5 and Proposition 11.20 of the [paper](../../writing/addendum/addendum.pdf); the column `section` gives the section in which the fusion systems on
the group are described.

The number in the file name is the number of the group in the SmallGroups library.

| group | Sylow subgroup of, or name | fusion systems | exotic | simple exotic | section |
|---|---|--:|--:|--:|---|
| [262](262.g) | PSL_3(7)^2 | 142 | 47 | 0 | 8.6 |
| [302](302.g) | PSL_3(49) | 10 | 0 | 0 | 8.1 |
| [773](773.g) | PSL_4(7) | 5 | 0 | 0 | 8.2 |
| [780](780.g) | PSU_4(7) | 8 | 0 | 0 | 8.3 |
| [794](794.g) | PSL_7(8), B(7,6;0,0,0,0) | 79 | 75 | 31 | 8.4 |
| [807](807.g) | G_2(7) | 29 | 27 | 20 | 8.5 |
| **6 groups** | | **273** | **149** | **51** | |

* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).
* [`systems.md`](systems.md): a description of every fusion system in one line.
* If the paper has a table for a group, the number of a fusion system in the file is the number in this table.  On the direct products the fusion systems are described in the paper by their constituents
  (Section 3.2), and the numbers in the files are those of the computation.
* The computation: [`computations/order76`](../../computations/order76/README.md).
