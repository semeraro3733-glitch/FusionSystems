<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 3^4 = 81: the fusion systems

One line for each fusion system F: `realizable` (F is the fusion system of a finite group) or `exotic`; `simple` if F is simple; finite groups with this fusion system, or the constituents of F if S is a direct product, as far as they are
listed in the paper (the names are explained in [`../README.md`](../README.md)); the order and structure of Out_F(S); then for each F-class of essential subgroups E the type of E, the number of S-classes in the class,
the index N:E of E in N_S(E), and Out_F(E).  `cl`, `exp`, `rank` and `#` are the class, exponent, rank and number of E in the SmallGroups library.  The numbers are those in the files; `../load.g` constructs the
systems in GAP.

## [SmallGroup(81,7)](7.g)

```
  1: realizable simple  Alt(9):  |Out_F(S)| = 2 (C2); essentials: 3^3 [1 S-class(es), N:E=3, Out_F(E) = S4 of order 24]; 3^2 [1 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]
  2: exotic     simple  |Out_F(S)| = 2 (C2); essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]
  3: realizable simple  PSU_4(2):  |Out_F(S)| = 2 (C2); essentials: 3^{1+2}_+ [1 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]; 3^3 [1 S-class(es), N:E=3, Out_F(E) = S4 of order 24]
  4: realizable         PSU_4(2):2, PSL_6(2):  |Out_F(S)| = 4 (C2 x C2); essentials: 3^{1+2}_+ [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]; 3^3 [1 S-class(es), N:E=3, Out_F(E) = C2 x S4 of order 48]
  5: realizable         Sym(9):  |Out_F(S)| = 4 (C2 x C2); essentials: 3^3 [1 S-class(es), N:E=3, Out_F(E) = C2 x S4 of order 48]; 3^2 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]
  6: exotic             |Out_F(S)| = 4 (C2 x C2); essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]
```

## [SmallGroup(81,8)](8.g)

```
  1: exotic     simple  F_DRV(3^4,3):  |Out_F(S)| = 2 (C2); essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]
  2: exotic             F_DRV(3^4,3).2:  |Out_F(S)| = 4 (C2 x C2); essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]
```

## [SmallGroup(81,9)](9.g)

```
  1: realizable simple  PSU_3(8):  |Out_F(S)| = 2 (C2); essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]; 3^2 [1 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]; 3^2 [1 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]
  2: exotic     simple  F_DRV(3^4,2):  |Out_F(S)| = 2 (C2); essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]; 3^2 [1 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]
  3: exotic     simple  F_DRV(3^4,1):  |Out_F(S)| = 2 (C2); essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]
  4: realizable simple  ^3D_4(2):  |Out_F(S)| = 4 (C2 x C2); essentials: 3^{1+2}_+ [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]; 3^2 [2 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]
  5: realizable         PSU_3(8).2:  |Out_F(S)| = 4 (C2 x C2); essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]; 3^2 [2 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]
  6: exotic             F_DRV(3^4,2).2:  |Out_F(S)| = 4 (C2 x C2); essentials: 3^2 [2 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]
  7: exotic             F_DRV(3^4,1).2:  |Out_F(S)| = 4 (C2 x C2); essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]
```
