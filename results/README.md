# The fusion systems

Every fusion system found by the classifications, one file for each group S, in one format that can be read by GAP.

| folder | groups of order | groups with fusion systems | fusion systems | |
|---|---|--:|--:|---|
| [`3_3`](3_3/README.md) | 3^3 | 1 | 4 | complete |
| [`3_4`](3_4/README.md) | 3^4 | 3 | 15 | complete |
| [`3_5`](3_5/README.md) | 3^5 | 2 | 16 | complete |
| [`3_6`](3_6/README.md) | 3^6 | 11 | 70 | complete |
| [`3_7`](3_7/README.md) | 3^7 | 8 | 88 | complete |
| [`3_8`](3_8/README.md) | 3^8 | 16 | 305 | complete |
| [`3_9`](3_9/README.md) | 3^9 | 52 | 734 | complete |
| [`5_3`](5_3/README.md) | 5^3 | 1 | 3 | complete |
| [`5_4`](5_4/README.md) | 5^4 | 1 | 30 | complete |
| [`5_5`](5_5/README.md) | 5^5 | 1 | 58 | complete |
| [`5_6`](5_6/README.md) | 5^6 | 15 | 102 | complete |
| [`5_7`](5_7/README.md) | 5^7 | 9 | 147 | complete |
| [`5_8`](5_8/README.md) | 5^8 | 8 | 1030 | complete |
| [`7_3`](7_3/README.md) | 7^3 | 1 | 13 | complete |
| [`7_4`](7_4/README.md) | 7^4 | 1 | 8 | complete |
| [`7_5`](7_5/README.md) | 7^5 | 2 | 11 | complete |
| [`7_6`](7_6/README.md) | 7^6 | 6 | 273 | complete |
| [`7_7`](7_7/README.md) | 7^7 | 2 | 219 | complete |
| [`3_10`](3_10/README.md) | 3^10 | 34 | 44 | only the family T(Y;b,e,c) of the paper |

*Fusion system* means here: a saturated fusion system F on S with O_p(F) = 1 and O^p(F) = F, up to isomorphism.  Each folder has a `README.md` with the list of the groups, and a file
`systems.md` with a description of every fusion system in one line.  The proofs, and the finite groups that realize the fusion systems, are in the [paper](../writing/addendum/addendum.pdf).
The orders below 3^8, 5^7 and 7^6 are those of earlier articles (A. Ruiz and A. Viruel for p^3, C. Parker and J. Semeraro for the others); these fusion systems were computed again, see
[`computations/small_orders`](../computations/small_orders/README.md).

The table [`index.tsv`](index.tsv) has one line for each of the 3 170 fusion systems, with the mark `realizable` (it is the fusion system of a finite group; 969 fusion systems) or `exotic` (2 201).  The column `name`
contains the constituents if S is a direct product (see below), the column `finite groups` the groups in the last column of the tables of the paper or, for the smaller orders, of the earlier articles.  The column `simple` has the entry `simple` if F is a simple fusion
system; this holds for 333 of the exotic and 84 of the realizable fusion systems.  The next column describes O^{p'}(F), the smallest normal subsystem of F of index prime to p: `=` means that O^{p'}(F) = F, a number is
the number of O^{p'}(F) in the same file, and `-` means that O^{p'}(F) is not in the lists, because O^p(O^{p'}(F)) is smaller.  `index.tsv` can be searched on the web page of the repository,
opened in a spreadsheet program, or used in GAP with `FusionResultsList()`.

## Loading the fusion systems into GAP

Start GAP in the main directory of the repository, so that it finds the package [`FusionSystems`](../gap/pkg/FusionSystems/README.md):

```bash
gap -l ";$PWD/gap"
```

```gap
Read( "results/load.g" );
FusionResultsGroups( "7_6" );            # the groups in the folder 7_6, with the numbers of fusion systems
r := FusionResults( "7_6", "807" );;     # everything on SmallGroup( 7^6, 807 )
r.group;                                 # the group S, a pc group
r.number;                                # 29
r.descriptions[25];                      # one line on the fusion system number 25
r.exotic[25];  r.finiteGroups[25];       # false, "G_2(7)": it is the fusion system of this finite group
r.simple[25];                            # true: it is a simple fusion system
F := FusionResult( "7_6", "807", 25 );;  # this fusion system (of the group G_2(7)), an object of the package FusionSystems
OutFSOrder( F );                         # 36
EssentialSubgroups( F );                 # representatives of the classes of essential subgroups
IsIsomorphicFusionSystems( F, GroupFusionSystem( G, 7 ) );    # comparison with a finite group G
# the exotic fusion systems of order 7^6 for which Out_F(S) has order 6:
Filtered( FusionResultsList(), x -> x.folder = "7_6" and x.exotic and x.outS = 6 );
# all simple exotic fusion systems:
Filtered( FusionResultsList(), x -> x.simple and x.exotic );
```

The [README of the package](../gap/pkg/FusionSystems/README.md) lists the functions for fusion systems: conjugacy, automizers, focal subgroup, saturation, isomorphism.

## Format of the files

A file `<folder>/<group>.g` returns a record with the components

* `order`, `name`: the order and the name of S;
* `code`: S is `PcGroupCode( code, order )`; in the following, elements of S are lists of exponents with respect to the generators `Pcgs( S )`;
* `systems`: a list of records, one for each fusion system F, with the components
  * `number` and `desc` (the description in words),
  * `autS`: automorphisms of S which generate Aut_F(S) together with Inn(S); every automorphism is given by the images of the generators of S,
  * `ess`: representatives E of the F-classes of essential subgroups; each is a record with `gens`, generators of E, and `auts`, automorphisms of E which generate Aut_F(E)
    together with Inn(E), given by the images of `gens`.

F is the fusion system on S generated by Aut_F(S) and the groups Aut_F(E).

## Names of the fusion systems

`F_DRV(3^n,i)` is an exotic fusion system found by Diaz, Ruiz and Viruel, as in Section 3.1 of the paper.  The other names are for direct products.

On a direct product S = S_1 x S_2 of two non-abelian groups the fusion systems are built from a fusion system F_1 on S_1 and a fusion system F_2 on S_2 (Section 3.2 of the paper).  There are twelve exceptions, all realizable:
six on the group `3_8/528387` and six on the group `3_9/4034084638`; they have no name in the lists and are described in tables of the paper.  F is realizable if and only if F_1 and F_2 are.  The constituents are

| fusion systems | on the group | the realizable ones, with a finite group |
|---|---|---|
| `E_1`, ..., `E_4` | 3^{1+2}_+ | all: PSL_3(3), ^2F_4(2)', PSL_3(3).2, ^2F_4(2) |
| `W_1`, ..., `W_6` | SmallGroup(3^4,7) | `W_1`, `W_3`, `W_4`, `W_5`: Alt(9), PSp_4(3), PSp_4(3).2, Sym(9) |
| `X_1`, `X_2` | SmallGroup(3^4,8) | none |
| `Y_1`, ..., `Y_7` | SmallGroup(3^4,9) | `Y_1`, `Y_4`, `Y_5`: PSU_3(8), ^3D_4(2), PSU_3(8).2 |
| `B_1`, ..., `B_7` | SmallGroup(3^5,26) | `B_1`, `B_7`: ^2F_4(8), PGL_3(19).2 |
| `C_1`, ..., `C_9` | SmallGroup(3^5,51) | `C_1`, `C_2`, `C_5`, ..., `C_8`: Omega_8^+(2), PSU_5(2), Alt(12), O_8^+(2), PSU_5(2).2, Sym(12) |
| `F(3^6,i,j)`, i = 95, 97, 98, 99, 100, 149, 479 | SmallGroup(3^6,i) | for i = 95 those with j = 1, 4, 5; for i = 97, 98, 99, 100 none; for i = 149, 479 all |
| `L_1`, `L_2`, `L_3` | 5^{1+2}_+ | all: PSL_3(5), PSL_3(5).2, Th |
| `F(5^4,7,j)`, j = 1, ..., 30 | SmallGroup(5^4,7) | j = 1, 11, 21, 22, 23, 26 |
| `F(5^5,30,j)`, j = 1, ..., 58 | SmallGroup(5^5,30) | j = 12, 20, 53 |
| `E_1`, ..., `E_13` (p = 7) | 7^{1+2}_+ | all except `E_8`, `E_10`, `E_13`, the exotic fusion systems of Ruiz and Viruel; see Section 8.6 of the paper |
| `F(7^4,7,j)`, j = 1, ..., 8 | SmallGroup(7^4,7) | j = 3, 6: PSp_4(7), PSp_4(7).2 |

For the factors of order at least p^4, j is the number in the tables of C. Parker and J. Semeraro, *Algorithms for fusion systems with applications to p-groups of small order* (Math. Comp. 90, 2021); the groups which are not
given here can be found there.  `F(3^6,100,2)` and `F(3^6,100,3)` are the fusion systems on B(3,6;0,1,1,0) with V_0 or V_2, respectively, as the only essential subgroup up to conjugation.

The names of the fusion systems F on S are

* `F_1 x F_2`: the direct product;
* `(F_1 x F_2)_diag` and `(F_1 x F_2)_diagk`: the diagonal subsystem of index 2, or of index k = 3, 4 or 6, of F_1 x F_2.  It contains F_1' x F_2', where F_i' is a normal subsystem of index k of F_i, and it is not itself a
  direct product;
* `(F_1 x F_2)_diag4` and `(F_1 x F_2)_diag4'`: the index k = 4 occurs only for S_1 = S_2 = SmallGroup(5^4,7).  Then there are two such subsystems.  For an automorphism g of S_i let e(g) be the product of its eigenvalues
  on S_i/A and on Z(S_i), where A is the abelian subgroup of index 5.  The elements (g_1,g_2) of Aut_F(S) satisfy e(g_1) = e(g_2) in the first case, and e(g_1) e(g_2) = 1 in the second;
* `F_1 wr 2`: the extension of F_1 x F_1 by the interchange of the two factors;
* `(F_1 wr 2)_X`: a subsystem of F_1 wr 2 of index k that contains the interchange and a diagonal subsystem of F_1 x F_1 of index k; X is the quotient of Out_F(S) by the part that comes from F_1' x F_1'.

The names are missing for four groups of order 3^9, on which all fusion systems are realizable: `4716031896`, `4716032182`, `UT3_3_x_UT3_9` and `UT3_3_x_UT3_3_x_UT3_3` (Section 5.12 of the
paper).  There one of the factors has fusion systems with several normal subsystems of index 2.

## Checks

```bash
cd results && gap -q -b -l ";../gap" -c 'WHICH := [ "5_7" ]; SAT := 20;' check.g < /dev/null
```

constructs every fusion system in a folder, compares the orders of Out_F(S), E and Out_F(E) with the description, and tests every twentieth one for saturation, O_p(F) = 1 and O^p(F) = F.  With `SAT := 1;` every
fusion system is tested; this was done for all 1 249 systems of the orders 5^8 and 7^7 (8.4 hours of CPU time) and for the 418 systems of the smaller orders, and all of them pass.  The orders of the automizers
are computed from matrices; with `FAST := false;` they are computed from the automorphism groups instead, which takes hours.  The files are
written by the programs in [`build/`](build) from the results of the [computations](../computations/README.md).

```bash
python3 results/build/pairwise/pairwise.py -j 4
```

shows that the fusion systems in a file are pairwise not isomorphic.  It compares invariants, and it uses an isomorphism test for the two pairs with the same invariants.  This was done for the folders `5_8` and `7_7`, where the
lists were not made by one program (1 249 fusion systems and 309 988 pairs); see [`pairwise.txt`](build/pairwise/pairwise.txt) and the explanations in [`invariants.g`](build/pairwise/invariants.g).

```bash
python3 results/build/index.py test
```

writes `index.tsv` again.  It compares the stored fusion systems with the tables of the paper (for the smaller orders the finite groups are in [`build/small.tsv`](build/small.tsv)), and those on direct products with the list of all fusion systems that can be built from the factors, and stops if they do
not agree.  The columns `simple` and O^{p'}(F) come from [`build/normal.txt`](build/normal.txt), which was computed with [`build/normal.g`](build/normal.g); the method is explained at the beginning of this program and in
Section 11.10 of the paper.  For a fusion system F that is built from F_1 and F_2 on a direct product, O^{p'}(F) = O^{p'}(F_1) x O^{p'}(F_2).  This is used for the entries `?` of `normal.txt`, and it is checked for all other
entries; the O^{p'}(F_i) are in [`build/factors.txt`](build/factors.txt), which was computed with [`build/factors.g`](build/factors.g).
