# p9.89817: the three systems are exotic (14 December 2026)

## The group and the systems

p9.89817 is in unit 145 (parent 2187#9109). Helper A found 3 systems. Stage 2
here with seeds 1 and 2 gives the same 3 systems (`rerun.g`, `rerun.out`,
`systems_seed1.g`, `systems_seed2.g`).

S (`ident.out`):
- order 3^9, |Z(S)| = 9, exponent 9, class 3, |S'| = |Phi(S)| = 81;
- directly indecomposable;
- the only abelian normal subgroup of order 3^6 is elementary abelian.

Each system has one class of essential subgroups, E = 3^5 with
|N_S(E)| = 3^7. K = O^{3'}(Aut_F(E)) = SL_2(9) acts on E as natural 4 +
trivial 1. The three systems:

| System | Out_F(S) | Aut_F(E) |
|---|---|---|
| 1 | C8 x C4 | order 2880 |
| 2 | C8 : C4 | order 2880 |
| 3 | C8 : Q8 | order 5760 |

The hyperfocal subgroup is S in all three systems.

## Strongly closed subgroups (`exotic.g`, `exotic.out`)

A normal subgroup N of S is strongly closed in F if and only if N is
Aut_F(S)-invariant and N meet E is Aut_F(E)-invariant (Alperin; one class of
essential subgroups). Testing the 2695 normal subgroups of S gives the same
three proper non-trivial strongly closed subgroups in each system:

| Subgroup | Order | Structure | Meets E in |
|---|---|---|---|
| T1 | 3^8 | indecomposable; \|Z\| = 9, class 3, exponent 9, \|T1'\| = 81 | [E, K] = 3^4 |
| T2 = N_S(E) | 3^7 | 3 x X, X = SmallGroup(729, 469) (class 2, exponent 3) | E |
| T3 | 3^6 | SmallGroup(729, 469); \|Z\| = 9, class 2, exponent 3, \|T3'\| = 9 | [E, K] |

SmallGroup(729, 469) is the Sylow 3-subgroup of PSL_3(9) and of PSU_3(9) (IdGroup of the Sylow
3-subgroups of SL(3,9) and SU(3,9), 14 December). T1 is isomorphic to SmallGroup(6561, 704128) = Syl_3(PSp_4(9))
(IsomorphismGroups in `exotic.out`: "N isomorphic to SmallGroup(6561,704128): true"; 161 classes). The argument below
does not need this, since Proposition `prop:simple` already forces L = PSp_4(9). In all three systems
O_3(F) = 1.

Invariants of S (`invariants.g`, `invariants.out`): |Z(S)| = 9, class 3, exponent 9, d(S) = 5, |S'| = 81, no abelian
maximal subgroup, 3-rank 6, sectional rank 6.

## The argument

Let G realise F with O_{3'}(G) = 1. Lemma `lem:exoticbasic` of the 3^8
addendum says the following:
- F^*(G) = E(G) = L_1 x ... x L_k, since O_3(G) <= O_3(F) = 1;
- S meet E(G) = prod_i (S meet L_i) is strongly closed and non-trivial;
- C_G(E(G)) = 1, so S/(S meet E(G)) embeds in Out(E(G)).

So S meet E(G) is one of S, T1, T2, T3. By Krull-Schmidt, k = 1 unless
S meet E(G) = T2, and then k <= 2.

**S meet E(G) = S.** Then L = L_1 is simple with a Sylow 3-subgroup
isomorphic to S. The simple groups with |L|_3 = 3^9 and non-abelian Sylow
3-subgroups are as follows:
- Alt(21), Alt(22), Alt(23): (C3 wr C3)^2 x C3, decomposable.
- Co1 and Fi22. In Fi22, Syl_3 = Syl_3(O_7(3)) and |Z| = 3. In Co1, |Z| = 3:
  S lies in 3^{1+4}.Sp_4(3).2, and Sp_4(3) is faithful on 3^{1+4}/Z.
- L_3(27), U_3(27), ^2G_2(27): |Z| = 27.
- PSp_6(3), Omega_7(3): |Z| = 3 (`data/groups/known_names.txt`).
- Lie type in characteristic prime to 3, by the order formulas with
  e = v_3(q^2 - 1):
  - E_6(q) with e = 1 and 3 | q - 1, and ^2E_6(q) with e = 1 and 3 | q + 1:
    Sylow isomorphic to Syl_3(^2E_6(2)) = Syl_3(Fi22), by [BMO12]. Here
    ^2E_6(2) > Fi22 > O_7(3), each of 3'-index.
  - G_2(q), ^2F_4(q) with e = 4: C_81^2 : 3, exponent 81.
  - Classical groups: by Weir, (C3 wr C3)^2 x C3 (e = 1) or
    (C9 wr C3) x C9 (e = 2), both decomposable.

  None of these is isomorphic to S: S is indecomposable with |Z(S)| = 9 and
  exponent 9.

**S meet E(G) = T1.** k = 1, and L has a non-abelian, indecomposable Sylow
3-subgroup of order 3^8 and class 3. By Proposition `prop:simple` of the 3^8
addendum, L = PSp_4(9). Out(L) = 2^2, so S <= L, a contradiction.

**S meet E(G) = T2 = 3 x X.**
- k = 1: no simple group with |L|_3 = 3^7 has a non-abelian Sylow 3-subgroup
  of exponent 3. These groups are Suz, Co3, Ly, L_2(3^7), and groups of Lie
  type in cross characteristic whose Sylow 3-subgroups contain C_9^3 or
  C_27^2.
- k = 2: |L_1|_3 = 3, and L_2 has Sylow 3-subgroup X, non-abelian of order
  3^6 and exponent 3, so L_2 is PSL_3(9) or PSU_3(9) (3^8 addendum, section
  on Syl_3(PSp_4(9))). Out(L_2) is a 2-group. Out(L_1) has order prime to 3:
  a field automorphism of order 3 forces |L_1|_3 >= 9. The two components are
  not isomorphic, so S normalises both, and S/T2 of order 9 embeds in
  Out(L_1) x Out(L_2), a contradiction.

**S meet E(G) = T3.** L is PSL_3(9) or PSU_3(9), and |S : T3| = 27 does not
divide |Out(L)|.

So none of the three systems is realisable: all three are exotic.

## Related groups (helper B, u142, parent 2187#6576)

Helper B found 13 groups with systems in unit 142 (17 systems; B's messages of 09:41 and 09:45 UTC). All have one
class of essentials 3^5 with O^{3'}(Aut_F(E)) = SL(2,9). The first three (86064, 86076, 86257) are verified and
shown exotic in `../p9_6576_sys/notes.md`; the other ten are being rerun there (`rerun2.g`).
