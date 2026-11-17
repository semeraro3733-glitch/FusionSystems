# Fusion systems on groups of order 3^9 and p-class 2: working notes

The families of p-class 2 (rank 4 to 8; `Phi(S) <= Z(S)`, `Phi(S)` elementary abelian)
contain about 4.9 * 10^9 of the 5.9 * 10^9 groups of order 3^9 (rank 5: 3 676 421 905,
rank 6: 1 220 110 640, rank 4: 66 667, rank 7: 1 713, rank 8: 12; rank 3: 1).  They cannot
be listed, and only rank 3 and rank 8 were treated by computation (no systems).  These notes
collect an argument which might reduce them to few groups.  Everything here is work in
progress; statements marked "proved" have a proof written below, the rest are plans.

They are not empty: UT_3(27) (Sylow 3-subgroup of PSL_3(27)), 3^{1+2}_+ x 3^{1+2}_+ x 3^{1+2}_+
and 3^{1+2}_+ x UT_3(9) have p-class 2, rank 6 and order 3^9, and carry systems (PSL_3(27);
products of systems on the factors).  At order 3^8 none of the 16 groups with systems has
p-class 2 (`order38`).

## Conjecture (from the data at orders 3^3 to 3^8)

**A 3-group `S` of p-class 2 carries a saturated fusion system `F` with `O_3(F) = 1` and
`O^3(F) = F` only if `S` is a direct product of groups `UT_3(3^k)`** (Sylow 3-subgroups of
`PSL_3(3^k)`; `UT_3(3) = 3^{1+2}_+`).  For order 3^9 this leaves exactly `UT_3(27)`,
`UT_3(3) x UT_3(9)` and `UT_3(3)^3`, all of rank 6; the families of rank 4, 5, 7 and 8 would
carry no systems.

Evidence (`small_orders.g`, `small_order_3_<n>.txt`; all groups of p-class 2):

| order | p-class 2 groups | survive Stage 1a | with systems |
|---|---:|---:|---|
| 3^4 | 7 | 0 | none |
| 3^5 | 24 | 0 | none |
| 3^6 | 103 | 3 | SmallGroup(729,453) = `UT_3(3)^2` (21 systems), SmallGroup(729,469) = `UT_3(9)` (5 systems) |
| 3^7 | 1565 | 7 | none |
| 3^8 | (all groups, `order38`) | | none of the 16 groups with systems has p-class 2 |
| 3^9 | rank 8 (12 groups), rank 3 (1 group): none | | `UT_3(27)`: 2 systems (`known.3`); `UT_3(3) x UT_3(9)`, `UT_3(3)^3`: `known.5`, `known.6` (Stage 2 queued) |

(Orders 3^7 and 3^8 are not multiples of 3, as the conjecture requires, and 3^4, 3^5 neither.)

## Setting and notation

`S` of order 3^9 with `Phi(S) <= Z(S)` and `Phi(S)` elementary abelian; `d` its rank, `V = S/Phi(S)`
(dimension `d`), `W = Phi(S)` (dimension `w = 9 - d`).  The commutator map
`c : V x V -> W` is alternating bilinear and the cube map `q : V -> W` is linear (class 2,
p = 3: `(xy)^3 = x^3 y^3 [y,x]^3` and `[y,x]^3 = [y, x^3] = 1`), and `c(V,V) + q(V) = W`.
`S` is determined up to isomorphism by `(c, q)` up to the action of `GL(V) x GL(W)`.

`F` is a saturated fusion system on `S` with `O_3(F) = 1`; `E` is an `F`-essential subgroup,
`T = Out_S(E)`, `X = Out_F(E)`, `V_E = E/Phi(E)`, `U_E = Phi(S)Phi(E)/Phi(E) <= V_E`.

## Lemma 1 (proved)

`Phi(S) <= Z(S) <= E`, `E` is normal in `S`, and `T = S/E` is elementary abelian of order
`3^a`, `a >= 1`.

*Proof.* `E` is `F`-centric, so `Z(S) <= C_S(E) <= E`, and `Phi(S) <= Z(S)`.  A subgroup
containing `S'` is normal, and `S/E` is a quotient of `S/Phi(S)`.  `E < N_S(E) = S` and
`C_S(E) <= E` give `Out_S(E) = S/E`. []

## Lemma 2 (proved)

`X` acts faithfully on `V_E`.

*Proof.* The kernel `K` of `Aut(E) -> Aut(E/Phi(E))` is a 3-group containing `Inn(E)`.  The
image of `K meet Aut_F(E)` in `X` is a normal 3-subgroup of `X`, hence trivial, as
`O_3(X) = 1` (`E` is `F`-radical). []

## Lemma 3 (proved)

`[V_E, T] <= U_E` and `[U_E, T] = 0`; in particular `T` acts quadratically on `V_E`.  Moreover
`X` does not normalize `U_E`, and `dim V_E = (d - a) + dim U_E` with
`dim U_E = w - dim Phi(E)`, `Phi(E) = c(V_1, V_1) + q(V_1)` (`V_1 = E/Phi(S)`, of dimension
`d - a`).

*Proof.* For `e` in `E` and `s` in `S`, `[e, s]` lies in `S' <= Phi(S)`, which is central;
so `s` acts trivially on `V_E/U_E` and on `U_E`.  If `X` normalized `U_E`, then `T` would lie
in the group of elements of `X` acting trivially on `U_E` and on `V_E/U_E`, a normal
3-subgroup of `X`, against `O_3(X) = 1`.  `Phi(E) = E' E^3 <= Phi(S)`. []

## Consequences to work out

* `X` has a strongly 3-embedded subgroup and `T` is a Sylow 3-subgroup of `X` acting
  quadratically, with `[V_E, T]` of dimension at most `dim U_E <= w`.  For `a >= 2`, `X` is not
  3-soluble, so `O^{3'}(X)` involves `L_2(3^a)` (or, for `a = 2`, `L_3(4)` or `M_11`, which
  should have no quadratic modules over GF(3) of small dimension: to check).  For `SL_2(3^a)`
  on `k` natural modules, `[V, T] = C_V(T)` has dimension `a k`, so `a k <= w`.
* Large rank means small `w`: for rank 7 (`w = 2`) only `a = 1` with one or two Jordan blocks of
  size 2, or `a = 2` with a single natural `SL_2(9)`-module and `Phi(E) = 1` (`E` elementary
  abelian).  For rank 6 (`w = 3`) the known examples are UT_3(27) (`a = 3`, `E` elementary
  abelian of order 3^6, one natural `SL_2(27)`-module) and the products above.
* Test data: `small_order_3_<n>.txt` (`small_orders.g`), the p-class 2 groups of order 3^n,
  n <= 7, with systems.
