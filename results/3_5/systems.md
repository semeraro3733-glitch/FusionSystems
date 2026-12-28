<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 3^5 = 243: the fusion systems

One line for each fusion system F: `realizable` (F is the fusion system of a finite group) or `exotic`; `simple` if F is simple; finite groups with this fusion system, or the constituents of F if S is a direct product, as far as they are
listed in the paper (the names are explained in [`../README.md`](../README.md)); the order and structure of Out_F(S); then for each F-class of essential subgroups E the type of E, the number of S-classes in the class,
the index N:E of E in N_S(E), and Out_F(E).  `cl`, `exp`, `rank` and `#` are the class, exponent, rank and number of E in the SmallGroups library.  The numbers are those in the files; `../load.g` constructs the
systems in GAP.

## [SmallGroup(243,26)](26.g)

```
  1: realizable simple  ^2F_4(8):  |Out_F(S)| = 4 (C2 x C2); essentials: 9x9 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]; 3^{1+2}_+ [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]; 3^{1+2}_+ [2 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]
  2: exotic     simple  F_DRV(3^5,4):  |Out_F(S)| = 4 (C2 x C2); essentials: 9x9 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]; 3^{1+2}_+ [2 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]; 3^2 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]
  3: exotic     simple  |Out_F(S)| = 4 (C2 x C2); essentials: 3^{1+2}_+ [2 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]; 3^2 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]
  4: exotic     simple  F_DRV(3^5,2):  |Out_F(S)| = 4 (C2 x C2); essentials: 9x9 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]; 3^{1+2}_+ [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]
  5: exotic     simple  F_DRV(3^5,1):  |Out_F(S)| = 4 (C2 x C2); essentials: 9x9 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]; 3^{1+2}_+ [2 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]
  6: exotic     simple  F_DRV(3^5,3):  |Out_F(S)| = 4 (C2 x C2); essentials: 9x9 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]; 3^2 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]
  7: realizable         PGL_3(19).2:  |Out_F(S)| = 4 (C2 x C2); essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]
```

## [SmallGroup(243,51)](51.g)

```
  1: realizable simple  Omega_8^+(2):  |Out_F(S)| = 4 (C2 x C2); essentials: 3^4 (|Z|=9, cl 2, exp 3) #12 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]; 3^4 [1 S-class(es), N:E=3, Out_F(E) = (((C2 x C2 x C2) : (C2 x C2)) : C3) : C2 of order 192]
  2: realizable simple  PSU_5(2):  |Out_F(S)| = 4 (C2 x C2); essentials: 3^4 (|Z|=9, cl 2, exp 3) #12 [1 S-class(es), N:E=3, Out_F(E) = C2 x SL(2,3) of order 48]; 3^4 [1 S-class(es), N:E=3, Out_F(E) = S5 of order 120]
  3: exotic     simple  |Out_F(S)| = 4 (C2 x C2); essentials: 3^4 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]; 3^3 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]
  4: exotic     simple  |Out_F(S)| = 4 (C2 x C2); essentials: 3^4 [1 S-class(es), N:E=3, Out_F(E) = C2 x A5 of order 120]; 3^3 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]
  5: realizable simple  Alt(12):  |Out_F(S)| = 4 (C2 x C2); essentials: 3^4 [1 S-class(es), N:E=3, Out_F(E) = (((C2 x C2 x C2) : (C2 x C2)) : C3) : C2 of order 192]; 3^3 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]
  6: realizable         O_8^+(2):  |Out_F(S)| = 8 (C2 x C2 x C2); essentials: 3^4 (|Z|=9, cl 2, exp 3) #12 [1 S-class(es), N:E=3, Out_F(E) = C2 x GL(2,3) of order 96]; 3^4 [1 S-class(es), N:E=3, Out_F(E) = ((((C2 x C2 x C2 x C2) : C2) : C2) : C3) : C2 of order 384]
  7: realizable         PSU_5(2).2:  |Out_F(S)| = 8 (C2 x C2 x C2); essentials: 3^4 (|Z|=9, cl 2, exp 3) #12 [1 S-class(es), N:E=3, Out_F(E) = C2 x GL(2,3) of order 96]; 3^4 [1 S-class(es), N:E=3, Out_F(E) = C2 x S5 of order 240]
  8: realizable         Sym(12):  |Out_F(S)| = 8 (C2 x C2 x C2); essentials: 3^4 [1 S-class(es), N:E=3, Out_F(E) = ((((C2 x C2 x C2 x C2) : C2) : C2) : C3) : C2 of order 384]; 3^3 [1 S-class(es), N:E=3, Out_F(E) = C2 x GL(2,3) of order 96]
  9: exotic             |Out_F(S)| = 8 (C2 x C2 x C2); essentials: 3^4 [1 S-class(es), N:E=3, Out_F(E) = C2 x S5 of order 240]; 3^3 [1 S-class(es), N:E=3, Out_F(E) = C2 x GL(2,3) of order 96]
```
