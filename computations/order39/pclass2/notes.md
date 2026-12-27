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
| 3^9 | rank 8 (12 groups), rank 3 (1 group): none | | `UT_3(27)`: 2 systems (`known.3`); `UT_3(3) x UT_3(9)`: 32 systems (`known.5`, 18 November 2026); `UT_3(3)^3`: 100 systems (`known.6`, 18 November 2026) |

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

## Lemma 4 (proved, modulo the cited classifications): the index of an essential subgroup

Let `a >= 2`.  Then every non-trivial composition factor of `V_E` for `K = O^{3'}(X)` is a
natural module of `SL_2(3^a)` (of dimension `2a` over GF(3)), and `a <= 3`; more precisely
`2a <= d` and `a <= w - dim Phi(E)`.

*Proof.* `X` has a strongly 3-embedded subgroup and an elementary abelian Sylow 3-subgroup `T`
of order `3^a >= 9`, so `X/O_{3'}(X)` is almost simple with socle `L_2(3^a)`, or (`a = 2`)
`A6`, `L3(4)` or `M11`.  By Lemma 3 every element of `T` acts quadratically on the faithful
module `V_E`, hence on each of its composition factors.  For `a = 2`: on every non-trivial
irreducible GF(3)-module of `A6`, `M11`, `L3(4)` and of the covers of `L3(4)` by 2-groups the
elements of order 3 act with a Jordan block of size 3, and for `SL_2(9)` only the natural
module is quadratic (`quadratic_check.g`, output `quadratic_check.txt`; `M11` has trivial
Schur multiplier, and covers by 3-groups act on irreducible modules in characteristic 3
through the simple quotient).  For `a >= 3` we use that the quadratic modules of
`SL_2(3^a)` are natural modules (and their Galois twists, the same over GF(3)), the standard
fact from the theory of FF-modules.  On a natural module `N`,
`[N, T] = C_N(T)` has dimension `a`.  Now `U_E <= C_{V_E}(T)` and `[V_E, T] <= U_E` (Lemma 3),
so `a <= dim V_E/C_{V_E}(T) <= dim V_E/U_E = d - a` and `a <= dim [V_E, T] <= dim U_E =
w - dim Phi(E)`; with `d + w = 9` this gives `3a <= 9`. []

*Consequences.*  `a = 3` forces `d = 6`, `w = 3`, `E` elementary abelian of order 3^6 and
`V_E = E` a natural `SL_2(27)`-module with `[E, T] = C_E(T) = Phi(S) = Z(S)`, the situation of
`UT_3(27)`.  For rank 7 and rank 4 only `a <= 2` occurs.

## Lemma 5 (proved): rank 7 and `a = 2`

If `d = 7` and `|S : E| = 9`, then `E` is elementary abelian of order 3^7, `E = N + C` with `N`
a natural `SL_2(9)`-module and `C = C_E(K)` of order 27, and `S = C x S_0` with `|S_0| = 3^6`,
`d(S_0) = 4`, `Phi(S_0) = Phi(S)`.

*Proof.* By Lemma 4, `2 <= w - dim Phi(E) = 2 - dim Phi(E)`, so `Phi(E) = 1` and
`[E, T] = U_E = Phi(S)`.  A second natural factor would need dimension 8 > 7.  The central
involution of `SL_2(9)` acts as `-1` on `N` and trivially on the trivial factors, so the module
splits, `E = N + C` with `C` a trivial `K`-module of dimension 3.  `T` centralizes `C` and `E` is
abelian, so `C <= Z(S)`; `Phi(S) = [E, T] = [N, T] <= N` meets `C` trivially.  A central subgroup
meeting `Phi(S)` trivially is a direct factor. []

So an essential subgroup of index 9 in a group of rank 7 only occurs in groups `3^3 x S_0`, with
`S_0` one of the groups of order 3^6, rank 4 and p-class 2 (SmallGroups library): a finite list
which can be treated by the stages directly.  The essential subgroups of index 3 remain (with
`Phi(E)` of order 1 or 3, as `Phi(E) = Phi(S)` would make `T` act trivially on `V_E`); for
`E` elementary abelian the same splitting argument gives `S = 3^k x S_0` with `k >= 4` when
`[E, T]` has order 3 (then `K = SL_2(3)` on a natural module, McLaughlin's classification of
groups generated by transvections); the other cases are open.

## Lemma 6 (proved, with a computation): rank 4 and `a = 2`

If `d = 4` and `|S : E| = 9`, let `f = dim Phi(E)` (`<= 3`).  Then `V_E = N + C` with `N` a natural
`SL_2(9)`-module and `C = C_{V_E}(K)` of dimension `3 - f`, `U_E = C_N(T) + C`, and the
preimage `C~` of `C` in `E` is a central subgroup of `S` of order 27 contained in `Phi(S)`.
`Q = S/C~` has order 3^6, rank 4, `Phi(Q) = Phi(S)/C~` of order 9, and an elementary abelian
normal subgroup `E/C~` of order 3^4 on which `Q` acts as a Sylow 3-subgroup of `SL_2(9)` on
its natural module (as in `UT_3(9)`).

*Proof.* `dim V_E = 7 - f`, and by Lemma 4 the non-trivial factors are natural modules of
dimension 4, so there is exactly one, `N`.  `K/O_{3'}(K) = A6` and `K` maps onto `SL_2(9)` on
`N`, so some `z` in `O_{3'}(K)` acts as `-1` on `N`; the elements of `O_{3'}(K)` act on `N` as
scalars and trivially on the trivial factors, so `V_E = [V_E, z] + C_{V_E}(z) = N + C` with `K`
acting on `C` through the perfect group `A6` by unipotent maps, i.e. trivially.  Then
`C_{V_E}(T) = C_N(T) + C` has dimension `5 - f = dim U_E`, and `U_E <= C_{V_E}(T)`
(Lemma 3), so they are equal.  Hence `C <= U_E = Phi(S)/Phi(E)`, and the rest follows. []

*Sharper (proved).*  In fact `f = 0`: the commutator map `Lambda^2(V_E) -> Phi(E)` and the
cube map `V_E -> Phi(E)` of `E` (class 2, `Phi(E)` central of exponent 3) are equivariant for
`X`.  The cube map vanishes on `N` (a `K`-map from the irreducible 4-dimensional `N` to a
module of dimension `<= 3`); the commutator map restricted to `N` takes values in the image of
the 2-dimensional trivial summand of `Lambda^2(N) = 1^2 + (N (x) N^sigma)`, so its coordinates
are `K`-invariant alternating forms on `N`, which are zero or non-degenerate.  Both maps are
pulled back from `V_1 = E/Phi(S)` along `N -> V_1` (surjective, kernel `C_N(T) != 0`), as
`Phi(S)` is central with trivial cubes; so the forms are degenerate, hence zero, and the cube
map vanishes on `V_1`.  Thus `c(v_1, v_2) = q(v_1) = q(v_2) = 0` for `V_1 = <v_1, v_2>`:
`E = 3^7` is elementary abelian, `C = C~` has order 27 and `Phi(S) = [E, T] + C`.  The
action of `T = <v_3, v_4>` on `E` is given by `c : V_1 x <v_3, v_4> -> [E, T]`, a pencil of
2 x 2 matrices all of whose non-zero members are invertible, i.e. multiplication in GF(9)
(unique up to equivalence); and `c(v_3, v_4), q(v_3), q(v_4)` are a basis of a complement of
`[E, T]` in `Phi(S)`.  So `S` is unique up to isomorphism: `S* = rank4_index9.g`
(`S*/C = UT_3(9)`).

*Computation (done, `rank4_index9.txt`).*  Stage 1a rejects `S*`: its only candidate is `E`,
which is characteristic in `S*` ("characteristic subgroup of order 2187 in all candidates").
**So no group of order 3^9, rank 4 and p-class 2 has a saturated fusion system with
`O_3(F) = 1` and an essential subgroup of index 9; all essential subgroups have index 3.**

The essential subgroups of index 3 (with `K` of order divisible by 3 only once, generated by
quadratic elements; by Hall-Higman with p = 3 a Fermat prime the 3-soluble ones are
`[O_{3'}(K), t]`-by-3 with a 2-group, like `SL_2(3)`) remain the open part for rank 4, as for
rank 7.

## Lemma 8 (proved): every essential subgroup splits

Let `E` be an essential subgroup (any index `3^a`), `K = O^{3'}(X)`, `D = O_{3'}(K)`.  Then
`D != 1`, and for a lift `D~` of `D` to `Aut_F(E)`, `N~ = [E, D~]` and `C~ = C_E(D~)` satisfy:
`E = N~ x C~`, `N~` is elementary abelian of order `3^n`, `n = dim [V_E, D] >= 2`, both are
normal in `S`, and `S/E` acts non-trivially on `N~` (faithfully: for `a = 1` trivially, for
`a >= 2` as `T` acts faithfully on a natural module).  Hence `S` is the fibre product of
`P = S/C~` (order `3^(a+n)`, with the elementary abelian normal subgroup `N~` of index `3^a`)
and `R = S/N~` (order `3^(9-n)`) over `S/E = 3^a`.

*Proof.*  (1) `R0 = rad(c_E) meet ker(q_E)` is `X`-invariant and contains `U_E`, hence
`[V_E, T]` (Lemma 3), hence `[V_E, K] = sum over x in X of x[V_E, T]` (`K` is generated by the
conjugates of the elements of `T`).  (2) `D != 1`: for `a >= 2` by Lemma 4 (the central
involution of `SL_2(3^a)`); for `a = 1`, if `D = 1` then `O_3(K) = 1` too, `F*(K)` is a simple
component `L` containing `T` (a Suzuki component would lie in `D`), acting faithfully on a
composition factor of `V_E` on which `T` acts quadratically; by Landazuri-Seitz (`dim <= 8`)
`L = L_2(q)`, `q <= 16`, and `quadratic_check3.txt` shows that none of these has such a module.
(3) Lift `D` to a complement `D~` of `Inn(E)` in its preimage (Schur-Zassenhaus).  By coprime
action `E = N~ C~` and `N~` maps onto `[V_E, D]`, which lies in `[V_E, K] <= R0`; so the
commutators and cubes of elements of `N~` and the commutators between `N~` and `C~` vanish:
`N~` is elementary abelian and centralizes `C~`; `N~ = [N~, D~]` gives `C_{N~}(D~) = 1`, so
`N~ meet C~ = 1`.  (4) By the Frattini argument `Aut_F(E) = Inn(E) N(D~)`, so `Aut_S(E)`
normalizes `N~` and `C~`.  (5) If `S/E` acted trivially on `N~`, so would `K` (generated by
conjugates of `T`, and `[V_E, D]` is `X`-invariant), but `D <= K` acts faithfully on
`[V_E, D]`.  `n >= 2` as `S/E` acts non-trivially on the elementary abelian `N~`. []

*Consequence.*  Every group of order 3^9 and p-class 2 which carries a saturated fusion system
with `O_3(F) = 1` is such a fibre product (take any essential subgroup; there is one, as
`O_3(F) = 1`).  A fibre product of groups of p-class at most 2 has p-class at most 2.  So the
p-class 2 groups to be examined are the fibre products `P x_{S/E} R` with:
* `a = 1`: `P` of order `3^(n+1)` with an elementary abelian maximal subgroup `N~` on which
  `t` acts quadratically (`n = 2`: `P = 3^{1+2}_+`, by Lemma 10), `R` of order `3^(8-n+1)`
  and p-class at most 2 with a maximal subgroup `C~` (SmallGroups library, order `<= 3^7`);
* `a = 2`: `N~` contains a natural `SL_2(9)`-module (rank 4: only `S*`, done; rank 7:
  `3^3 x S_0`, `abelian_factor.g`), `R` of order `<= 3^5`; moreover `P = S/C~ = UT_3(9)`:
  the central involution `z` of `SL_2(9)` extends to an involution of `S` acting as `-1` on
  `N~` and trivially on `S/E` and on `C~`, which forces the `N~`-components of the cubes and
  commutators of lifts of `T` to vanish (as in Lemma 9).  The automizer candidates of such
  an essential subgroup `P = N~ x C~` (needed in Stage 2) are the subdirect products of a
  candidate of the GL_4(3) table on `N~` and a 3'-subgroup of `Out(C~)`, constructed by
  `../scripts/pclass2_a2.g` (one decomposition suffices, by Remak-Krull-Schmidt);
* `a = 3`: only `S = UT_3(27)` (Lemma 9), which carries 2 systems (`known.3`).
The dominant case is `a = 1`, `n = 2`: the 1566 groups `R` of order 3^7 and p-class at most 2
(1523 of them among the library numbers 5892 .. 9310), their maximal subgroups up to `Aut(R)`
(up to 40 classes for a group `R` of rank 6), and by Lemma 10 a single group `P = 3^{1+2}_+`
and a single identification.  (Before Lemma 10 the enumeration also took `3^{1+2}_-` and both
identifications, four products per pair `(R, C~)`: about 45 products per group `R`, of which
a fifth survived Stage 1a.)

*Implementation* (`fibre.g`): `FB_Run( n, ... )` for `a = 1`, `2 <= n <= 6` (`P` and `R` from
the SmallGroups library; `run_fibre.sh` for `n = 2` in chunks, `run_fibre2.sh` for `n = 3..6`),
`FB_RunDirect( n, ... )` for `n = 7, 8` (`P = 3^n <t>` built from `t`: `k` Jordan blocks of
size 2 and `t^3` in one of the three orbits of `C(u)` on `C_N(u)`), `FB_RunA2` for `a = 2`
(`P` among `SmallGroup(729, 469..473)`, `R` of order 3^5, the identifications up to double
cosets in `GL_2(3)`).  Outputs in `fibre/`; the survivors of Stage 1a are collected into the
family `pc2fibre` (`fibre_collect.py`) and run through Stage 1b and Stage 2
(`run_pc2fibre.sh`).  The enumeration is complete (19 November 2026, 04:40 UTC): `a = 2` (995
fibre products, 75 survive Stage 1a; 27 of them with `P = UT_3(9)`, the others not needed by
Lemma 10), `n = 2` (47 360 fibre products in the chunk files `fibre/n2_*.txt`, the early chunks
still with both groups `P` and both identifications; 3239 survive Stage 1a), `n = 3 .. 6` (3480,
780, 192, 96 fibre products; 354, 92, 34, 6 survive), `n = 7, 8` (36 + 11, 6 survive).  The
survivors are collected in `pc2fibre` (2006 groups); Stage 1b and Stage 2 are running.

*Filters* (from 18 November 2026).  Stage 1a of the fibre products (`FB_Cheap`), Stage 1b and
Stage 2 drop the candidates which cannot be essential by Lemmas 1, 4 and 9 (not normal in `S`,
not containing `Phi(S)`, index above 27, index 27 unless `S = UT_3(27)`), apply the fusion-pattern
test of `../scripts/pattern32.g`, and then the rules (R3a), (R3), (R3') of Stage 1a to the
remaining candidates (`../scripts/pclass2_filter.g`).  Most fibre products had candidates of
index 27 (elementary abelian of order 3^6), and are now rejected in Stage 1a.  Survivors
isomorphic to `known.5` or `known.6` are recognised by their direct factors
(`iso_known.g`), and their Stage 2 is the one of the known group.  `pc2fibre.32` is `known.5`.

*Closures for candidates of index 3* (from 19 November 2026, `../scripts/pclass2_a1.g`).  For an
essential `P` of index 3 which is not elementary abelian, Lemma 7 gives that `K = O^{3'}(Out_F(P))`
acts trivially on `P/Omega` and on `Phi(P)`, where `Omega = Omega_1(Z(P)) Phi(P)` (an elementary
abelian characteristic subgroup in `Z(P)`, whose image in `V_P` is `R`).  The automorphisms trivial
on `Omega` and `P/Omega` form an elementary abelian 3-group `U = Hom(P/Omega, Omega)`, so `K` acts
faithfully on `Omega`, and `K_Omega` is a `t`-closure in `GL(Omega)` fixing `Phi(P)` pointwise.
Every such element of `GL(Omega)` lifts to automorphisms trivial on `P/Omega` (the relations of
`P` only involve `Phi(P)`), the lifts fixing chosen representatives of `P/Omega` form a complement
`K~` to `U`, and `K` is a complement to `U` in `U K~` containing `t` up to `U`-conjugacy: the
classes come from `H^1(K_Omega, Omega)^r`, `r = dim P/Omega`.  The closures in `GL(Omega)` are read
from the tables of `../order38` (`dim Omega <= 6`); the method is checked on `UT_3(3)^2` (21
systems, as without it) and on `known.6` (the same closure as the package's search).

*Incomplete automizer enumerations* (from 19 November 2026).  An elementary abelian candidate of
order 3^8 has its automizer candidates in GL_8(3), whose enumeration is out of reach (`pc2fibre.151`:
`|N~| = 3^7`, two Jordan blocks, `R = C3 x C3`; also `pc2fibre.170`, `.171`, `n = 3`, with a
candidate of order 3^8).  This does not matter when (R3) holds for the candidates which can still
be essential, i.e. those whose automizer enumeration is incomplete or non-empty: there the only
such candidate is a normal subgroup of index 3, the only proto-essential subgroup of its order
(so characteristic in `S`), and it is normal in every saturated `F` (Alperin-Goldschmidt).  The
check is now part of Stage 2 (`../scripts/stage2.g`, after the run).  A direct argument for
`pc2fibre.151` (via the decomposition of Lemma 8 and the quadratic action: the homogeneous
components of `D` on `N~` are `K`-invariant, `t` acts non-trivially on each, ...) is not needed.

## Lemma 9 (proved): index 27 gives only `UT_3(27)`

If `|S : E| = 27`, then `S = UT_3(27)`.

*Proof.*  By Lemma 4, `E = 3^6` is a natural `SL_2(27)`-module, `T = S/E` acts as a Sylow
3-subgroup of `SL_2(27)`, `d = 6` and `Phi(S) = [E, T] = C_E(T) =: W`.  Identify `E = GF(27)^2`
with `T = GF(27)` acting by `(a, b) -> (a + t b, b)`; for lifts `x_t` of `t` the commutators
`c(s, t) = [x_s, x_t]` and cubes `q(t) = x_t^3` lie in `W`, `q` does not depend on the lifts,
and `c` changes by coboundaries.  The central involution `z = diag(-1, -1)` of `SL_2(27)` lies
in `K <= Aut_F(E)` and normalizes `Aut_S(E)`, so it extends to an automorphism `phi` of `S`
(extension axiom; `E` is normal).  `phi` induces the identity on `S/E` and `-1` on `W`; so
`x_t^3 = phi(x_t^3) = -x_t^3` for every `t` (as `phi(x_t) = x_t e_t` with `e_t` in `E`, and
`(x_t e_t)^3 = x_t^3`), i.e. `q = 0`, and `2c` is a coboundary, so `c` is one.  Hence `S` splits
over `E` with `[x_s, x_t] = 1` for suitable lifts: `S = E : T = UT_3(27)`. []

## Lemma 10 (proved): the fibre products split; for `n = 2` only `P = 3^{1+2}_+`

Let `E`, `K`, `D~`, `N~`, `C~` be as in Lemma 8, and suppose that `K` has a central involution
`z` acting as `-1` on `[V_E, D]`.  This holds for `a = 1, n = 2` and for `a = 2`; see below.
Then `S = N~ : R_0` splits over `N~`, with a complement `R_0` isomorphic to `R = S/N~` and
containing `C~`.  So `S` is the semidirect product of `N~` and `R`, where `R` acts on `N~`
through `R/C~ = S/E = T`.  In particular `P = S/C~ = N~ : T` splits:
* for `a = 1, n = 2`, `P = 3^{1+2}_+` (never `3^{1+2}_-`), and the two identifications of
  `P/N~` with `R/C~` give isomorphic groups (an automorphism of `3^{1+2}_+` normalizes `N~`
  and inverts `P/N~`): one group per pair `(R, C~)`;
* for `a = 2`, `P = UT_3(9) = SmallGroup(729, 469)`.

*Proof.*  (1) `z` exists.  For `a = 1, n = 2`, `C_K(N~)` is a normal subgroup of `K` not
containing `t`, which acts non-trivially on `N~` (Lemma 8).  So `C_K(N~)` is a 3'-group, it lies
in `D`, and it is trivial, as `D` acts faithfully on `[V_E, D]`, the image of `N~`.  So `K` embeds
into `GL_2(3)`, generated by transvections, and `K = SL_2(3)` (not `C3`, as `O_3(K) = 1`) with
`z = -1`.  For `a = 2` take the central involution of `SL_2(9)` (Lemma 4).
(2) `z` extends.  Lift `z` to an involution `z~` of `D~ <= Aut_F(E)`: it is `-1` on `N~` and
the identity on `C~`.  Its image `z` is central in `K` and commutes with `T`, so `z~`
normalizes `Aut_S(E)`.  `E` is normal in `S`, hence fully normalized and receptive, so `z~`
extends to `z^` in `Aut_F(S)`.  `z^` acts trivially on `S/E`, as `z` centralizes `T` in
`Out(E)`.  Replace `z^` by a power of odd order 2: it still extends `z~`.  It acts trivially on
`S/E` and on `E/N~`, hence (a 2-element in the stability group of a series of `S/N~`) trivially
on `S/N~`.
(3) Splitting.  `z^` acts on the extension `1 -> N~ -> S -> R -> 1` as `-1` on `N~` and as the
identity on `R`.  So it maps the class of the extension in `H^2(R, N~)` (`R` acting on `N~`
through `R/C~`) to its negative.  The class is therefore 0, as 2 is invertible on a 3-group:
`S` splits over `N~`.  Concretely `R_0 = C_S(z^)`: by coprime action `S = [S, z^] C_S(z^)`,
`[S, z^] = N~` and `C_S(z^) meet N~ = 1`, and `C~ <= C_S(z^)`.  The same holds for `P = S/C~`,
which splits over `N~` with complement `T`.  For `a = 1` that is `N~ : C3` with `C3` acting as
a transvection, i.e. `3^{1+2}_+`.  For `a = 2` it is `N~ : T`, the natural `SL_2(9)`-module
with a Sylow 3-subgroup, i.e. `UT_3(9)`.  For the identifications with `a = 1`, `diag(1, -1)`
(on `P/Z(P)`, in the stabilizer of the line `N~/Z(P)`) lifts to an automorphism of
`3^{1+2}_+` which normalizes `N~` and inverts `P/N~`. []

*Consequence for the enumeration* (`fibre.g`).  For `n = 2` only `P = SmallGroup(27, 3)` with
the first identification (`eps = 1`) is needed.  For `a = 2` only `P = SmallGroup(729, 469)` is
needed.  The fibre products with `P = SmallGroup(27, 4)`, `eps = 2`, or `P` in
`SmallGroup(729, 470 .. 473)` computed before this lemma are not needed; their survivors are
listed in `fibre/pc2fibre_excluded.txt` and skipped by `run_pc2fibre.sh`.  (The case
`n >= 3` is still enumerated in full: the existence of `z` is not shown there.)

## Lemma 11 (proved, 24 November 2026): equal centralizers; `UT_3(9) x 3^3` carries no system

Let `F` be saturated on `S` (any 3-group), `W = [S, S] <= Z(S)`, and suppose that every
essential subgroup `E` of `F` is abelian and satisfies, with `K_E = O^{3'}(Aut_F(E))` and
`T_E = Aut_S(E)`:
* (i) `Z(S) = W + C_E(K_E)` (direct), and
* (ii) `N_{K_E}(T_E)` contains an element `h_E` of order prime to 3 acting on `W` without
  non-zero fixed points.
Then `C_E(K_E)` is the same subgroup `C` for all essential `E`, and `C` is normal in `F`.  So if
`F` has an essential subgroup and `C <> 1`, then `O_3(F) <> 1`.

*Proof.*  `E` is normal in `S` (it contains `Z(S) >= W = [S, S]`), so it is fully normalized
and receptive, and `h_E`, which normalizes `T_E`, extends to some `tau_E` in `Aut_F(S)`; a
suitable power (by a power of 3) has order prime to 3 and still restricts to a power of `h_E`
with the properties of (ii).  `tau_E` fixes `C_E(K_E)` pointwise (`h_E` lies in `K_E`) and
preserves the characteristic subgroup `W`, on which it has no fixed points; by (i) its fixed
points on `Z(S)` are exactly `C_E(K_E)`, and it acts trivially on `Z(S)/W`.  Now `Inn(S)` is a
normal Sylow 3-subgroup of `Aut_F(S)` (`S` is fully normalized) and acts trivially on `Z(S)`, so
the image of `Aut_F(S)` in `GL(Z(S))` is a 3'-group.  For two essential `E`, `E'` the group `H`
generated by the images of `tau_E` and `tau_E'` is a 3'-group which preserves `W` and acts
trivially on `Z(S)/W`; by Maschke, `Z(S) = W + X` with `X` an `H`-invariant complement, and `H`
acts trivially on `X ~ Z(S)/W`.  So `X` lies in the fixed points of `tau_E`, i.e. in
`C_E(K_E)`, and as `|X| = |Z(S) : W| = |C_E(K_E)|`, `X = C_E(K_E)`; in the same way
`X = C_E'(K_E')`.  Finally `C = Z(S) meet (meet over the essential E of C_E(K_E))` is normal in
`F` by the lemma of `../scripts/utest.g` (the central subgroup `U`). []

*Application: `pc2fibre.75 = UT_3(9) x 3^3`* (rank 7, the last group of the fibre products
without a Stage 2 result; its only proto-essential subgroups are the ten subgroups
`E_l = Q_l x 3^3` of index 9, `Q_l/Z(UT_3(9))` running through the GF(9)-lines; the Stage 2
runs did not finish the classes of 3'-subgroups of `Aut(S)/O_3(Aut(S))` =
`PSL(3,3) x 2 x (SL(2,9):QD16)` in 17 hours).  By Lemma 5 every essential `E` is elementary
abelian, `E = N + C` with `N` a natural `SL_2(9)`-module for `K_E = SL_2(9)` and `C = C_E(K_E)` of
order 27 (`K_E` is perfect and acts unipotently, hence trivially, on `C`).  `T_E` acts trivially
on `C`, so `Z(S) = C_E(T_E) = C_N(T_E) + C`, and `C_N(T_E) = [N, T_E] = [E, S] <= W`, of order 9 =
`|W|`; so (i) holds with `W = Z(UT_3(9))`.  For (ii) take `h_E` in the torus of the Borel subgroup
`N_{K_E}(T_E) = T_E : C_8` of `SL_2(9)`: it acts on the root line `C_N(T_E) = W` as
multiplication by an element of order 8 of GF(9).  So `C_E(K_E)` is the same subgroup of order
27 for all essential `E`, and no saturated fusion system on `UT_3(9) x 3^3` has `O_3(F) = 1`.
(Consistently, the p-class 2 groups `UT_3(9) x 3` and `UT_3(9) x 3^2` of orders 3^7 and 3^8
carry none, and for `UT_3(9)` itself `C_E(K_E) = 1` and the lemma says nothing.)  This
completes the fibre products: every group of order 3^9 and p-class 2 other than `UT_3(27)`,
`UT_3(3) x UT_3(9)` and `UT_3(3)^3` carries no saturated fusion system with `O_3(F) = 1`.

## Essential subgroups of index 3 (partial results and plan)

Let `|S : E| = 3`, `T = <t>`, `K = O^{3'}(X) = <t^X>`, `|K|_3 = 3`.

*Lemma 7 (proved).*  Let `R = rad(c_E) meet ker(q_E)` (an `X`-invariant subspace of `V_E`
containing `U_E`).  Then `R` is strictly larger than `U_E`, i.e. `Omega_1(Z(E))` is strictly
larger than `Phi(S)`; `K` acts trivially on `V_E/R` and on `Phi(E)`.

*Proof.*  `c_E`, `q_E` are `X`-equivariant and pulled back from `V_1` (Lemma 6), so `R` is
`X`-invariant and contains `U_E`, which is not `X`-invariant (Lemma 3).  `t` acts trivially on
`V_E/U_E`, hence every conjugate of `t`, hence `K`, acts trivially on the `X`-module `V_E/R`;
`Phi(E) = c_E(Lambda^2(V_E/R)) + q_E(V_E/R)`, so `K` acts trivially on `Phi(E)`. []

*Splitting (proved for the cases below).*  Suppose `K` has a normal 2-subgroup `Q` with
`[V_E, Q] = [V_E, K]` (for instance `K = SL_2(3)`, or `Q_8^k <t>` with `t` diagonal), or a
central involution `z` acting as `-1` on `[V_E, K]` (for instance `K = SL_2(5)` on natural
modules `GF(9)^2`).  Lift `Q` (resp. `z`) to `Aut_F(E)` (Schur-Zassenhaus over `Inn(E)`), and
let `N~ = [E, Q~]`, `C~ = C_E(Q~)`.  The `K`-invariant forms on the non-trivial part are
non-degenerate or zero, and the pull-back from `V_1` has the radical `[V_E, t] != 0`; so `c_E`
vanishes on `N~`, as does `q_E`, and `c_E(N~, C~) = 0`.  Hence `E = N~ x C~` with `N~`
elementary abelian (of order `3^(2m)` for `m` natural `SL_2(3)`-modules), and by the Frattini
argument `t` may be lifted to normalize `Q~`, so `N~` and `C~` are normal in `S`.  Then `S` is
the fibre product of `S/C~` (order `3 |N~|`) and `S/N~` over `S/E = C3`.

*Plan.*  (1) Classify the possible `K` (Sylow 3-subgroup of order 3, generated by quadratic
elements of order 3, `O_3(K) = 1`): the 3-soluble ones are `[O_{3'}(K), t] <t>` with
`[O_{3'}(K), t]` a 2-group (Hall-Higman, `p = 3` a Fermat prime); the others have
`K/O_{3'}(K)` almost simple with Sylow 3-subgroup of order 3 (e.g. `SL_2(5)` on `GF(9)^2`,
`2^{1+4}.A5`).  Done for the quasisimple ones (`quadratic_check3.g`, `.txt`): as
`dim V_E <= 8`, Landazuri-Seitz leaves `L_2(q)`, `q <= 16`, and their covers; among all their
irreducible GF(3)-modules only the natural module `GF(9)^2` of `SL_2(5)` is quadratic.  Still
to do: `O_{3'}(K)` not central (like `2^{1+4}.A5`), by Clifford theory.  (2) In each case the splitting gives `S` as a fibre product of smaller groups,
which can be enumerated from the groups of order at most 3^7 (SmallGroups library).
(3) Run the stages on the resulting groups.  With Lemmas 4-6 this would cover all p-class 2
groups of order 3^9, including the families of rank 5 and 6 which cannot be listed.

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
