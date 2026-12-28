<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 5^3 = 125: the fusion systems

One line for each fusion system F: `realizable` (F is the fusion system of a finite group) or `exotic`; `simple` if F is simple; finite groups with this fusion system, or the constituents of F if S is a direct product, as far as they are
listed in the paper (the names are explained in [`../README.md`](../README.md)); the order and structure of Out_F(S); then for each F-class of essential subgroups E the type of E, the number of S-classes in the class,
the index N:E of E in N_S(E), and Out_F(E).  `cl`, `exp`, `rank` and `#` are the class, exponent, rank and number of E in the SmallGroups library.  The numbers are those in the files; `../load.g` constructs the
systems in GAP.

## [SmallGroup(125,3)](3.g)

```
  1: realizable simple  PSL_3(5):  |Out_F(S)| = 16 (C4 x C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
  2: realizable         PSL_3(5).2:  |Out_F(S)| = 32 ((C4 x C4) : C2); essentials: 5^2 [2 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
  3: realizable simple  Th:  |Out_F(S)| = 96 (SL(2,3) : C4); essentials: 5^2 [6 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
```
