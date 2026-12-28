<!-- written by results/build/make_readmes.py; do not edit by hand -->

# A family of groups of order 3^10 = 59049

This is not a classification for all groups of this order.  The 54 groups `T(b1,b2,c)`, with b1, b2, c in GF(9), are the groups T(Y;b,e,c) of the first infinite family in Section 10 of the
[paper](../../writing/addendum/addendum.pdf) for q = 9 and Y = GF(9), with b = b1 and e = -b2; w is a generator of the multiplicative group of GF(9) with w^2 = w + 1.  34 of the 54 groups have saturated fusion
systems F with O_3(F) = 1 and O^3(F) = F.  There are **44** of them up to isomorphism, and all are exotic (Theorem D of the paper); **30** are simple.  In each of them the essential subgroups form one class, E is elementary
abelian of order 3^6, and O^{3'}(Aut_F(E)) = SL_2(9) acts on E as on the sum of a natural module and a trivial module.

| group | fusion systems | orders of Out_F(S) |
|---|--:|---|
| [T(0,0,0)](T_0_0_0.g) | 5 | 32, 64, 64, 64, 128 |
| [T(0,w0,0)](T_0_w0_0.g) | 2 | 8, 16 |
| [T(0,w0,w0)](T_0_w0_w0.g) | 2 | 8, 16 |
| [T(0,w0,w1)](T_0_w0_w1.g) | 1 | 8 |
| [T(0,w0,w2)](T_0_w0_w2.g) | 1 | 8 |
| [T(0,w0,w4)](T_0_w0_w4.g) | 2 | 8, 16 |
| [T(0,w0,w5)](T_0_w0_w5.g) | 1 | 8 |
| [T(w0,0,0)](T_w0_0_0.g) | 2 | 8, 16 |
| [T(w0,0,w0)](T_w0_0_w0.g) | 2 | 8, 16 |
| [T(w0,0,w1)](T_w0_0_w1.g) | 1 | 8 |
| [T(w0,0,w2)](T_w0_0_w2.g) | 1 | 8 |
| [T(w0,0,w4)](T_w0_0_w4.g) | 2 | 8, 16 |
| [T(w0,0,w5)](T_w0_0_w5.g) | 1 | 8 |
| [T(w0,w0,0)](T_w0_w0_0.g) | 1 | 16 |
| [T(w0,w0,w0)](T_w0_w0_w0.g) | 1 | 16 |
| [T(w0,w0,w4)](T_w0_w0_w4.g) | 1 | 16 |
| [T(w0,w1,0)](T_w0_w1_0.g) | 1 | 8 |
| [T(w0,w1,w0)](T_w0_w1_w0.g) | 1 | 8 |
| [T(w0,w1,w1)](T_w0_w1_w1.g) | 1 | 8 |
| [T(w0,w1,w2)](T_w0_w1_w2.g) | 1 | 8 |
| [T(w0,w1,w3)](T_w0_w1_w3.g) | 1 | 8 |
| [T(w0,w1,w4)](T_w0_w1_w4.g) | 1 | 8 |
| [T(w0,w1,w5)](T_w0_w1_w5.g) | 1 | 8 |
| [T(w0,w1,w6)](T_w0_w1_w6.g) | 1 | 8 |
| [T(w0,w1,w7)](T_w0_w1_w7.g) | 1 | 8 |
| [T(w0,w5,0)](T_w0_w5_0.g) | 1 | 8 |
| [T(w0,w5,w0)](T_w0_w5_w0.g) | 1 | 8 |
| [T(w0,w5,w1)](T_w0_w5_w1.g) | 1 | 8 |
| [T(w0,w5,w2)](T_w0_w5_w2.g) | 1 | 8 |
| [T(w0,w5,w3)](T_w0_w5_w3.g) | 1 | 8 |
| [T(w0,w5,w4)](T_w0_w5_w4.g) | 1 | 8 |
| [T(w0,w5,w5)](T_w0_w5_w5.g) | 1 | 8 |
| [T(w0,w5,w6)](T_w0_w5_w6.g) | 1 | 8 |
| [T(w0,w5,w7)](T_w0_w5_w7.g) | 1 | 8 |
| **34 groups** | **44** | |

* `<group>.g`: the group and all its fusion systems, with generators (read them with [`../load.g`](../README.md)).
* [`systems.md`](systems.md): a description of every fusion system in one line.
* The computation: `computations/families/order3_10`, described in [`computations/families/README.md`](../../computations/families/README.md).
