<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 3^8 = 6561

16 of the 1 396 077 groups S of this order have saturated fusion systems F with O_3(F) = 1 and O^3(F) = F.  There are **305** such fusion systems up to isomorphism; **101** are fusion systems of finite groups and
**204** are exotic.  This is Theorem 1.1 of the [paper](../../writing/addendum/addendum.pdf); the column `section` gives the section in which the fusion systems on the group are described.

The number in the file name is the number of the group in the SmallGroups library.

| group | Sylow subgroup of, or name | fusion systems | exotic | section |
|---|---|--:|--:|---|
| [2221](2221.g) | PSL^+-(3,q), v_3(q -+ 1)= 4 | 7 | 4 | 3.1 |
| [2223](2223.g) | B(3,8;0,0,1,0) | 2 | 2 | 3.2 |
| [2224](2224.g) | B(3,8;0,0,2,0) | 2 | 2 | 3.3 |
| [2225](2225.g) | B(3,8;0,1,0,0) | 1 | 1 | 3.4 |
| [2226](2226.g) | B(3,8;0,1,1,0) | 3 | 3 | 3.5 |
| [528387](528387.g) | Alt(18), (3 wr 3)^2 | 45 | 18 | 3.6 |
| [528389](528389.g) | PSp_4(3) x B(3,4;0,0,2,0) | 15 | 15 | 3.7 |
| [528391](528391.g) | PSp_4(3) x PSL_3(19) | 51 | 37 | 3.8 |
| [528436](528436.g) | B(3,4;0,0,2,0)^2 | 8 | 8 | 3.9 |
| [528438](528438.g) | B(3,4;0,0,2,0) x PSL_3(19) | 17 | 17 | 3.10 |
| [528472](528472.g) | PSL_3(19)^2 | 47 | 35 | 3.11 |
| [704128](704128.g) | PSp_4(9) | 25 | 20 | 3.12 |
| [704148](704148.g) |  | 5 | 5 | 3.13 |
| [704154](704154.g) |  | 3 | 3 | 3.14 |
| [798624](798624.g) | PSL_3(3) x PGL_3(19) | 30 | 20 | 3.15 |
| [1387745](1387745.g) | PSL_3(3) x Alt(12) | 44 | 14 | 3.16 |
| **16 groups** | | **305** | **204** | |

* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).
* [`systems.md`](systems.md): a description of every fusion system in one line.
* If the paper has a table for a group, the number of a fusion system in the file is the number in this table.  On the direct products the fusion systems are described in the paper by their constituents
  (Section 2.2), and the numbers in the files are those of the computation.
* Six fusion systems on the group `528387` are not built from the two factors.  The rows 1 to 6 of their table in the paper are the systems 12, 39, 38, 27, 41, 42 of the file.
* The computation: [`computations/order38`](../../computations/order38/README.md).
