<!-- written by results/build/make_readmes.py; do not edit by hand -->

# Groups of order 5^6 = 15625: the fusion systems

One line for each fusion system F: `realizable` (F is the fusion system of a finite group) or `exotic`; `simple` if F is simple; finite groups with this fusion system, or the constituents of F if S is a direct product, as far as they are
listed in the paper (the names are explained in [`../README.md`](../README.md)); the order and structure of Out_F(S); then for each F-class of essential subgroups E the type of E, the number of S-classes in the class,
the index N:E of E in N_S(E), and Out_F(E).  `cl`, `exp`, `rank` and `#` are the class, exponent, rank and number of E in the SmallGroups library.  The numbers are those in the files; `../load.g` constructs the
systems in GAP.

## [SmallGroup(15625,240)](240.g)

```
  1: realizable         L_1 x L_1:  |Out_F(S)| = 256 (C4 x C4 x C4 x C4); essentials: 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [1 S-class(es), N:E=5, Out_F(E) = C4 x C4 x GL(2,5) of order 7680]; 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [1 S-class(es), N:E=5, Out_F(E) = C4 x C4 x GL(2,5) of order 7680]; 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [1 S-class(es), N:E=5, Out_F(E) = C4 x C4 x GL(2,5) of order 7680]; 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [1 S-class(es), N:E=5, Out_F(E) = C4 x C4 x GL(2,5) of order 7680]
  2: realizable         L_1 wr 2:  |Out_F(S)| = 512 ((((C4 : C8) : C2) : C4) : C2); essentials: 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [2 S-class(es), N:E=5, Out_F(E) = C4 x C4 x GL(2,5) of order 7680]; 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [2 S-class(es), N:E=5, Out_F(E) = C4 x C4 x GL(2,5) of order 7680]
  3: realizable         L_1 x L_2:  |Out_F(S)| = 512 (C4 x C4 x ((C4 x C4) : C2)); essentials: 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [2 S-class(es), N:E=5, Out_F(E) = C4 x C4 x GL(2,5) of order 7680]; 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) x ((C4 x C4) : C2) of order 15360]; 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [1 S-class(es), N:E=5, Out_F(E) = ((C4 x C4) : C2) x GL(2,5) of order 15360]
  4: realizable         (L_2 x L_2)_diag:  |Out_F(S)| = 512 ((C4 x C4 x C4 x C4) : C2); essentials: 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [2 S-class(es), N:E=5, Out_F(E) = C4 x C4 x GL(2,5) of order 7680]; 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [2 S-class(es), N:E=5, Out_F(E) = C4 x C4 x GL(2,5) of order 7680]
  5: realizable         (L_2 wr 2)_4:  |Out_F(S)| = 1024 ((C4 x C4 x C4 x C4) : C4); essentials: 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [4 S-class(es), N:E=5, Out_F(E) = C4 x C4 x GL(2,5) of order 7680]
  6: realizable         (L_2 wr 2)_2x2:  |Out_F(S)| = 1024 (((C4 x C4 x C4 x C4) : C2) : C2); essentials: 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [4 S-class(es), N:E=5, Out_F(E) = C4 x C4 x GL(2,5) of order 7680]
  7: realizable         L_2 x L_2:  |Out_F(S)| = 1024 (((C4 x C4) : C2) x ((C4 x C4) : C2)); essentials: 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [2 S-class(es), N:E=5, Out_F(E) = GL(2,5) x ((C4 x C4) : C2) of order 15360]; 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [2 S-class(es), N:E=5, Out_F(E) = GL(2,5) x ((C4 x C4) : C2) of order 15360]
  8: realizable         L_1 x L_3:  |Out_F(S)| = 1536 (C4 x C4 x (SL(2,3) : C4)); essentials: 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [6 S-class(es), N:E=5, Out_F(E) = C4 x C4 x GL(2,5) of order 7680]; 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) x (SL(2,3) : C4) of order 46080]; 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) x (SL(2,3) : C4) of order 46080]
  9: realizable         L_2 wr 2:  |Out_F(S)| = 2048 ((((C4 x C4) : C2) x ((C4 x C4) : C2)) : C2); essentials: 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [4 S-class(es), N:E=5, Out_F(E) = GL(2,5) x ((C4 x C4) : C2) of order 15360]
 10: realizable         L_2 x L_3:  |Out_F(S)| = 3072 ((SL(2,3) : C4) x ((C4 x C4) : C2)); essentials: 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [6 S-class(es), N:E=5, Out_F(E) = GL(2,5) x ((C4 x C4) : C2) of order 15360]; 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [2 S-class(es), N:E=5, Out_F(E) = GL(2,5) x (SL(2,3) : C4) of order 46080]
 11: realizable         L_3 x L_3:  |Out_F(S)| = 9216 ((SL(2,3) : C4) x (SL(2,3) : C4)); essentials: 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [6 S-class(es), N:E=5, Out_F(E) = GL(2,5) x (SL(2,3) : C4) of order 46080]; 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [6 S-class(es), N:E=5, Out_F(E) = (SL(2,3) : C4) x GL(2,5) of order 46080]
 12: realizable         L_3 wr 2:  |Out_F(S)| = 18432 (((SL(2,3) : C4) x (SL(2,3) : C4)) : C2); essentials: 5^5 (|Z|=125, cl 2, exp 5, rank 4, #72) [12 S-class(es), N:E=5, Out_F(E) = GL(2,5) x (SL(2,3) : C4) of order 46080]
```

## [SmallGroup(15625,276)](276.g)

```
  1: realizable simple  PSL_3(25):  |Out_F(S)| = 192 (C24 x C8); essentials: 5^4 [1 S-class(es), N:E=25, Out_F(E) = SL(2,25) : C8 of order 124800]; 5^4 [1 S-class(es), N:E=25, Out_F(E) = SL(2,25) : C8 of order 124800]
  2: realizable         PSL_3(25)<phi>:  |Out_F(S)| = 384 (C3 : ((C8 : C8) : C2)); essentials: 5^4 [1 S-class(es), N:E=25, Out_F(E) = SL(2,25) . C8 : C2 of order 249600]; 5^4 [1 S-class(es), N:E=25, Out_F(E) = SL(2,25) . C8 : C2 of order 249600]
  3: realizable         PSL_3(25)<phi gamma>:  |Out_F(S)| = 384 (C3 : ((C8 . D8 = C4 . (C8 x C2)) : C2)); essentials: 5^4 [2 S-class(es), N:E=25, Out_F(E) = SL(2,25) : C8 of order 124800]
  4: realizable         PSL_3(25)<gamma>:  |Out_F(S)| = 384 (C3 x ((C8 x C8) : C2)); essentials: 5^4 [2 S-class(es), N:E=25, Out_F(E) = SL(2,25) : C8 of order 124800]
  5: realizable         PGL_3(25):  |Out_F(S)| = 576 (C24 x C24); essentials: 5^4 [1 S-class(es), N:E=25, Out_F(E) = SL(2,25) . C24 of order 374400]; 5^4 [1 S-class(es), N:E=25, Out_F(E) = SL(2,25) . C24 of order 374400]
  6: realizable         PSL_3(25)<phi,gamma>:  |Out_F(S)| = 768 (C3 : (((C8 . D8 = C4 . (C8 x C2)) : C2) : C2)); essentials: 5^4 [2 S-class(es), N:E=25, Out_F(E) = SL(2,25) . C8 : C2 of order 249600]
  7: realizable         PGL_3(25)<phi gamma>:  |Out_F(S)| = 1152 (C3 x (C3 : ((C8 x C8) : C2))); essentials: 5^4 [2 S-class(es), N:E=25, Out_F(E) = SL(2,25) . C24 of order 374400]
  8: realizable         PGL_3(25)<gamma>:  |Out_F(S)| = 1152 (C3 x (C3 : ((C8 x C8) : C2))); essentials: 5^4 [2 S-class(es), N:E=25, Out_F(E) = SL(2,25) . C24 of order 374400]
  9: realizable         PGL_3(25)<phi>:  |Out_F(S)| = 1152 ((C3 x C3) : ((C8 : C8) : C2)); essentials: 5^4 [1 S-class(es), N:E=25, Out_F(E) = SL(2,25) . C24 : C2 of order 748800]; 5^4 [1 S-class(es), N:E=25, Out_F(E) = SL(2,25) . C24 : C2 of order 748800]
 10: realizable         Aut(PSL_3(25)):  |Out_F(S)| = 2304 ((C3 x C3) : (((C8 . D8 = C4 . (C8 x C2)) : C2) : C2)); essentials: 5^4 [2 S-class(es), N:E=25, Out_F(E) = SL(2,25) . C24 : C2 of order 748800]
```

## [SmallGroup(15625,609)](609.g)

```
  1: realizable simple  PSL_4(5):  |Out_F(S)| = 16 (C4 x C4); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]; 5^5 (|Z|=25, cl 2, exp 5, rank 3, #45) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]; 5^5 (|Z|=25, cl 2, exp 5, rank 3, #45) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
  2: realizable         PSL_4(5)<delta^2>:  |Out_F(S)| = 32 (C4 x C4 x C2); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = C2 x GL(2,5) of order 960]; 5^5 (|Z|=25, cl 2, exp 5, rank 3, #45) [1 S-class(es), N:E=5, Out_F(E) = C2 x GL(2,5) of order 960]; 5^5 (|Z|=25, cl 2, exp 5, rank 3, #45) [1 S-class(es), N:E=5, Out_F(E) = C2 x GL(2,5) of order 960]
  3: realizable         PSL_4(5)<gamma delta>:  |Out_F(S)| = 32 (C8 : C4); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = (C2 . S5 = SL(2,5) . C2) : C4 of order 960]; 5^5 (|Z|=25, cl 2, exp 5, rank 3, #45) [2 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
  4: realizable         PSL_4(5)<gamma>:  |Out_F(S)| = 32 ((C4 x C4) : C2); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = (SL(2,5) : C2) : C4 of order 960]; 5^5 (|Z|=25, cl 2, exp 5, rank 3, #45) [2 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
  5: realizable         PGL_4(5):  |Out_F(S)| = 64 (C4 x C4 x C4); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = C4 x GL(2,5) of order 1920]; 5^5 (|Z|=25, cl 2, exp 5, rank 3, #45) [1 S-class(es), N:E=5, Out_F(E) = C4 x GL(2,5) of order 1920]; 5^5 (|Z|=25, cl 2, exp 5, rank 3, #45) [1 S-class(es), N:E=5, Out_F(E) = C4 x GL(2,5) of order 1920]
  6: realizable         PSL_4(5)<delta^2,gamma delta>:  |Out_F(S)| = 64 (C4 x (C8 : C2)); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = (SL(2,5) : C2) : (C4 x C2) of order 1920]; 5^5 (|Z|=25, cl 2, exp 5, rank 3, #45) [2 S-class(es), N:E=5, Out_F(E) = C2 x GL(2,5) of order 960]
  7: realizable         PSL_4(5)<delta^2,gamma>:  |Out_F(S)| = 64 (C4 x ((C4 x C2) : C2)); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = (SL(2,5) : C2) : (C4 x C2) of order 1920]; 5^5 (|Z|=25, cl 2, exp 5, rank 3, #45) [2 S-class(es), N:E=5, Out_F(E) = C2 x GL(2,5) of order 960]
  8: realizable         Aut(PSL_4(5)):  |Out_F(S)| = 128 (C4 x ((C4 x C4) : C2)); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) : D8 of order 3840]; 5^5 (|Z|=25, cl 2, exp 5, rank 3, #45) [2 S-class(es), N:E=5, Out_F(E) = C4 x GL(2,5) of order 1920]
```

## [SmallGroup(15625,616)](616.g)

```
  1: realizable simple  PSU_4(5):  |Out_F(S)| = 48 (C12 x C4); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = C3 x GL(2,5) of order 1440]; 5^4 [1 S-class(es), N:E=25, Out_F(E) = C4 x PSL(2,25) of order 31200]
  2: realizable         PSU_4(5)<phi delta>:  |Out_F(S)| = 96 (C4 x (C3 : C8)); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) : S3 of order 2880]; 5^4 [1 S-class(es), N:E=25, Out_F(E) = PSL(2,25) : C8 of order 62400]
  3: realizable         PSU_4(5)<phi>:  |Out_F(S)| = 96 (C4 x C4 x S3); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) x S3 of order 2880]; 5^4 [1 S-class(es), N:E=25, Out_F(E) = C4 x (PSL(2,25) : C2) of order 62400]
  4: realizable         PGU_4(5):  |Out_F(S)| = 96 (C24 x C4); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = C3 x ((SL(2,5) : C2) : C4) of order 2880]; 5^4 [1 S-class(es), N:E=25, Out_F(E) = PSL(2,25) : C8 of order 62400]
  5: realizable         Aut(PSU_4(5)):  |Out_F(S)| = 192 (C4 x (C24 : C2)); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = (C2 . S5 = SL(2,5) . C2) : (C4 x S3) of order 5760]; 5^4 [1 S-class(es), N:E=25, Out_F(E) = PSL(2,25) : (C8 : C2) of order 124800]
```

## [SmallGroup(15625,630)](630.g)

```
  1: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
  2: exotic     simple  |Out_F(S)| = 8 (C4 x C2); essentials: 5x5x5x25 [1 S-class(es), N:E=5, Out_F(E) = A5 : C4 of order 240]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
  3: exotic             |Out_F(S)| = 8 (C4 x C2); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
  4: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5x5x5x25 [1 S-class(es), N:E=5, Out_F(E) = C4 x S5 of order 480]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
  5: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
```

## [SmallGroup(15625,631)](631.g)

```
  1: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = ((C4 x C4 x C4 x C4) : C5) : C4 of order 5120]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
  2: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = ((C2 x C2 x C2 x C2) : C5) : C4 of order 320]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
  3: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
  4: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = S5 of order 120]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
  5: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = ((C4 x C4 x C4 x C4) : C5) : C4 of order 5120]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
  6: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = (C4 x C4 x C4 x C4) : S5 of order 30720]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
  7: realizable simple  POmega_10^-(4):  |Out_F(S)| = 4 (C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = (C2 x C2 x C2 x C2) : S5 of order 1920]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
  8: realizable simple  PSU_6(4):  |Out_F(S)| = 4 (C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = S6 of order 720]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
  9: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = ((C2 x C2 x C2 x C2) : C5) : C4 of order 320]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
 10: exotic     simple  |Out_F(S)| = 8 (C4 x C2); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = A5 : C4 of order 240]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 11: exotic     simple  |Out_F(S)| = 8 (C4 x C2); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = A5 : C4 of order 240]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 12: exotic             |Out_F(S)| = 8 (C4 x C2); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C2 x (((C4 x C4 x C4 x C4) : C5) : C4) of order 10240]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 13: realizable simple  Alt(25):  |Out_F(S)| = 8 (C4 x C2); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = (C4 x C4 x C4 x C4) : (A5 : C4) of order 61440]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 14: exotic     simple  |Out_F(S)| = 8 (C4 x C2); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = (C2 x C2 x C2 x C2) : (A5 : C4) of order 3840]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 15: realizable simple  PSU_6(4).2:  |Out_F(S)| = 8 (C4 x C2); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = A6 : C4 of order 1440]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 16: exotic             |Out_F(S)| = 8 (C4 x C2); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C2 x (((C2 x C2 x C2 x C2) : C5) : C4) of order 640]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 17: exotic             |Out_F(S)| = 8 (C4 x C2); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 18: exotic             |Out_F(S)| = 8 (C4 x C2); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C2 x S5 of order 240]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 19: exotic             |Out_F(S)| = 8 (C4 x C2); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C2 x (((C4 x C4 x C4 x C4) : C5) : C4) of order 10240]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 20: exotic             |Out_F(S)| = 8 (C4 x C2); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C2 x ((C4 x C4 x C4 x C4) : S5) of order 61440]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 21: realizable         PSp_10(4):  |Out_F(S)| = 8 (C4 x C2); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C2 x ((C2 x C2 x C2 x C2) : S5) of order 3840]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 22: exotic             |Out_F(S)| = 8 (C4 x C2); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C2 x S6 of order 1440]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 23: exotic             |Out_F(S)| = 8 (C4 x C2); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C2 x (((C2 x C2 x C2 x C2) : C5) : C4) of order 640]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
 24: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C4 x S5 of order 480]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
 25: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C4 x S5 of order 480]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
 26: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C4 x (((C4 x C4 x C4 x C4) : C5) : C4) of order 20480]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
 27: realizable         Sym(25):  |Out_F(S)| = 16 (C4 x C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C4 x ((C4 x C4 x C4 x C4) : S5) of order 122880]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
 28: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C4 x ((C2 x C2 x C2 x C2) : S5) of order 7680]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
 29: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C4 x S6 of order 2880]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
 30: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C4 x (((C2 x C2 x C2 x C2) : C5) : C4) of order 1280]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
 31: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C4 x S5 of order 480]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
 32: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C4 x (((C4 x C4 x C4 x C4) : C5) : C4) of order 20480]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
 33: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C4 x ((C4 x C4 x C4 x C4) : S5) of order 122880]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
 34: realizable         PSp_10(4).2:  |Out_F(S)| = 16 (C4 x C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C4 x ((C2 x C2 x C2 x C2) : S5) of order 7680]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
 35: realizable         PGammaU_6(4):  |Out_F(S)| = 16 (C4 x C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C4 x S6 of order 2880]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
 36: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^5 [1 S-class(es), N:E=5, Out_F(E) = C4 x (((C2 x C2 x C2 x C2) : C5) : C4) of order 1280]; 5^{1+2}_+ [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
 37: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
```

## [SmallGroup(15625,632)](632.g)

```
  1: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
  2: exotic     simple  |Out_F(S)| = 8 (C4 x C2); essentials: 5x5x5x25 [1 S-class(es), N:E=5, Out_F(E) = A5 : C4 of order 240]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
  3: exotic             |Out_F(S)| = 8 (C4 x C2); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
  4: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5x5x5x25 [1 S-class(es), N:E=5, Out_F(E) = C4 x S5 of order 480]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
  5: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
```

## [SmallGroup(15625,633)](633.g)

```
  1: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
  2: exotic     simple  |Out_F(S)| = 8 (C4 x C2); essentials: 5x5x5x25 [1 S-class(es), N:E=5, Out_F(E) = A5 : C4 of order 240]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
  3: exotic             |Out_F(S)| = 8 (C4 x C2); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
  4: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5x5x5x25 [1 S-class(es), N:E=5, Out_F(E) = C4 x S5 of order 480]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
  5: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
```

## [SmallGroup(15625,634)](634.g)

```
  1: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
  2: exotic     simple  |Out_F(S)| = 8 (C4 x C2); essentials: 5x5x5x25 [1 S-class(es), N:E=5, Out_F(E) = A5 : C4 of order 240]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
  3: exotic             |Out_F(S)| = 8 (C4 x C2); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
  4: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5x5x5x25 [1 S-class(es), N:E=5, Out_F(E) = C4 x S5 of order 480]; 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
  5: exotic             |Out_F(S)| = 16 (C4 x C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
```

## [SmallGroup(15625,636)](636.g)

```
  1: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
```

## [SmallGroup(15625,639)](639.g)

```
  1: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
```

## [SmallGroup(15625,640)](640.g)

```
  1: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
```

## [SmallGroup(15625,641)](641.g)

```
  1: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
```

## [SmallGroup(15625,642)](642.g)

```
  1: exotic     simple  |Out_F(S)| = 4 (C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]
```

## [SmallGroup(15625,643)](643.g)

```
  1: realizable simple  HN:  |Out_F(S)| = 8 (C4 x C2); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = (((C2 x Q8) : C2) : C5) : C4 of order 640]; 5^5 (|Z|=25, cl 3, exp 5, rank 2, #3) [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) : C2 of order 240]
  2: realizable simple  G_2(5):  |Out_F(S)| = 16 (C4 x C4); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]; 5^5 (|Z|=25, cl 3, exp 5, rank 2, #3) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
  3: realizable simple  B:  |Out_F(S)| = 16 (C4 x C4); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = (C2 . ((C2 x C2 x C2 x C2) : A5)) : C4 of order 7680]; 5^5 (|Z|=25, cl 3, exp 5, rank 2, #3) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
  4: realizable         Aut(HN):  |Out_F(S)| = 16 (C4 x C4); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = ((((C2 x Q8) : C2) : C5) : C4) : C2 of order 1280]; 5^5 (|Z|=25, cl 3, exp 5, rank 2, #3) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
  5: realizable simple  Ly:  |Out_F(S)| = 16 (C4 x C4); essentials: 5^{1+4}_+ (extraspecial, #75) [1 S-class(es), N:E=5, Out_F(E) = SL(2,9) : C4 of order 2880]; 5^5 (|Z|=25, cl 3, exp 5, rank 2, #3) [1 S-class(es), N:E=5, Out_F(E) = GL(2,5) of order 480]
```
