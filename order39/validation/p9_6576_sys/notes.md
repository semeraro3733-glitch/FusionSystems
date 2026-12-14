# Helper B's groups with systems in units 141/142 (parent 2187#6576): all 4 systems are exotic (14 December 2026)

Helper B's Stage 2 found systems on three groups of the family p9 (parent 2187#6576, part 6 of
`writeup/r4c3r5c3_facts.md`, so r4c3; d(S) = 4): p9.86064 (2 systems), p9.86076 (1) and p9.86257 (1)
(B's message of 09:21 UTC). Here each group is rebuilt from `validation/c3gen/res9x_2187_6576.txt`
(line = index - 72483, units 141/142 of `units9s_manifest.txt`), and Stage 2 is run with the random
seeds 1 and 2 (`rerun.g`, `rerun.out`, `systems_<index>_seed<s>.g`). Both seeds give B's numbers and
the same descriptions:

| Group | Systems | Out_F(S) | Aut_F(E) | ms (seed 1, seed 2) |
|---|---|---|---|---|
| p9.86064 | 2 | C8 | SL(2,9) | 13987, 7934 |
| | | QD16 | SL(2,9) : C2 | |
| p9.86076 | 1 | C8 | SL(2,9) | 10798, 5697 |
| p9.86257 | 1 | C8 | SL(2,9) | 11783, 6537 |

The results are recorded as `logs/stage2_p9.<index>_result.log` and `data/systems/p9.<index>.g`.

## The groups and the systems (`ident.g`, `ident_<index>.out`)

All three groups have the same invariants: |S| = 3^9, |Z(S)| = 9, |S'| = |Phi(S)| = 3^5, exponent 9,
class 3, d(S) = 4, directly indecomposable (`exotic_<index>.out`). (They are not isomorphic: the
residual lists one group per isomorphism class.)

Each system has one class of essential subgroups, E = 3^5 elementary abelian with |N_S(E)| = 3^7,
and K = O^{3'}(Aut_F(E)) = SL(2,9) acts on E as natural 4 + trivial 1 (E = [E, K] x C_E(K)).

## Strongly closed subgroups (`exotic.g`, `exotic_<index>.out`)

As for p9.89817, with one representative of each F-class of essential subgroups (here one class):
in every system O_3(F) = 1, and the only proper non-trivial strongly closed subgroup is
T2 = N_S(E) = 3 x X with X = SmallGroup(729, 469), the Sylow 3-subgroup of PSL_3(9) and of PSU_3(9)
(order 3^7, |Z| = 27, class 2, exponent 3, abelian invariants 3^5, contains E).

## The argument

Let G realise F with O_{3'}(G) = 1. By Lemma `lem:exoticbasic` of the 3^8 addendum,
F^*(G) = E(G) = L_1 x ... x L_k with simple L_i, C_G(E(G)) = 1, and S meet E(G) is strongly closed
and non-trivial, so it is S or T2.

* S meet E(G) = S: k = 1 (S is indecomposable), and L = L_1 is simple with a Sylow 3-subgroup
  isomorphic to S. The simple groups with |L|_3 = 3^9 and non-abelian Sylow 3-subgroups are listed in
  `validation/p9_89817/notes.md`: each Sylow subgroup is decomposable, or has |Z| = 3 or 27, or has
  exponent 81. S is indecomposable with |Z(S)| = 9 and exponent 9.
* S meet E(G) = T2 = 3 x X: k = 1 is impossible (no simple group with |L|_3 = 3^7 has a non-abelian
  Sylow 3-subgroup of exponent 3; `validation/p9_89817/notes.md`). So k = 2 with |L_1|_3 = 3 and
  L_2 = PSL_3(9) or PSU_3(9). The two components are not isomorphic, so S normalises both, and
  S/T2 (order 9) embeds in Out(L_1) x Out(L_2). This group has order prime to 3 (Out(PSL_3(9)) = 2^2,
  Out(PSU_3(9)) = C_4, and 3 does not divide |Out(L_1)| when |L_1|_3 = 3), a contradiction.

So none of the 4 systems is realisable: all 4 are exotic.
