# p9.89816, p9.90082, p9.90184: all 8 systems are exotic (14 December 2026)

## The groups and the systems

The three groups are in helper A's unit 145 (parent 2187#9109), as S_3 = p9.89817 (`../p9_89817/notes.md`). A found 4,
3 and 1 systems on them. Stage 2 here with seeds 1 and 2 gives the same systems with the same descriptions
(`rerun.g`, `rerun.out`, `systems_<index>_seed<s>.g`, `stage2_<index>_seed<s>.log`). The group of line i of
`../c3gen/res9x_2187_9109.txt` is p9.(88572 + i) (`../c3gen/units9s_manifest.txt`); its code is in `rerun.out` and in
the systems files.

| Group | Systems | Out_F(S) | \|Out_F(E)\| |
|---|---|---|---|
| p9.89816 | 4 | QD16, C2 x QD16, C8 x C4, (C2 x QD16):C2 | 1440, 2880, 2880, 5760 |
| p9.90082 | 3 | QD16, QD16, C2 x QD16 | 1440, 1440, 2880 |
| p9.90184 | 1 | C8 : C4 | 2880 |

In each system there is one class of essential subgroups, E = 3^5 with |N_S(E) : E| = 9; Out_F(E) of order 1440 is
SL(2,9):2.

`ident.g` (`ident_<index>.out`, from `../p9_6576_sys/ident.g`) describes the essential automizers. In all 8 systems
"O^{3'}(Aut_F(E)): order 720, SL(2,9)" and "under K: composition factors [ [ 1, true ], [ 4, false ] ], dim C_E(K) = 1"
(K = O^{3'}(Aut_F(E))). So E is 1 + 4 under SL(2,9). The centre of K has order prime to 3, so it acts
non-trivially on the 4. Hence the 4 is faithful, and it is the natural module GF(9)^2 of SL(2,9) seen over GF(3).
|N_S(E)| = 3^7. The hyperfocal and focal subgroups are S in every system. A/K (A = Aut_F(E)) is C2, C2 x C2, C4 or
D8.

`readback.g` (`readback.out`) reads the recorded systems files `data/systems/p9.<index>.g` back and compares them
with `systems_<index>_seed1.g`: "same descriptions true, same data true, code in header true" for all three groups.

Invariants (`exotic_<index>.out`, `invariants_fast.g`, `invariants_fast.out`, by `../systems_invariants/invariants_fast.g`):
all three have |Z(S)| = 9, class 3, exponent 9, |S'| = 81, d(S) = 5, no abelian maximal subgroup, and are directly
indecomposable, like S_3. p9.89816 has 3-rank 6 and sectional rank 6; p9.90082 and p9.90184 have 3-rank 5 and
sectional rank 5. All three have 2695 normal subgroups, as S_3.

## Strongly closed subgroups (`exotic.g`, `exotic_<index>.out`)

`exotic.g` is `../p9_6576_sys/exotic.g` with the systems files of this directory, and with the isomorphism test of
`../p9_89817/exotic.g` for subgroups of order 3^8. A normal subgroup N of S is strongly closed in F if and only if N is
Aut_F(S)-invariant and N meet E is Aut_F(E)-invariant (Alperin; one class of essential subgroups). In all 8 systems:

- O_3(F) = 1;
- there are exactly three proper non-trivial strongly closed subgroups, the same as for S_3:

| Subgroup | Order | Structure | Meets E in |
|---|---|---|---|
| T1 | 3^8 | indecomposable; \|Z\| = 9, class 3, exponent 9, \|T1'\| = 81, 161 classes | 3^4 |
| T2 | 3^7 | 3 x X, X = SmallGroup(729, 469) | E (T2 contains E) |
| T3 = X | 3^6 | SmallGroup(729, 469) | 3^4 |

T1 is isomorphic to SmallGroup(6561, 704128) = Syl_3(PSp_4(9)) for p9.89816, but not for p9.90082 and p9.90184
(IsomorphismGroups returns fail, although the invariants above and the number of classes agree). The argument does not
depend on this.

## The argument

It is the argument of `../p9_89817/notes.md`; it uses only the facts above. Let G realise F with O_{3'}(G) = 1. By
Lemma `lem:exoticbasic` of the 3^8 addendum, F^*(G) = E(G) = L_1 x ... x L_k (as O_3(G) <= O_3(F) = 1), S meet E(G)
is strongly closed and non-trivial, and S/(S meet E(G)) embeds in Out(E(G)). So S meet E(G) is S, T1, T2 or T3; by
Krull-Schmidt, k = 1 unless S meet E(G) = T2, and then k <= 2.

- **S meet E(G) = S.** L = L_1 is simple with Sylow 3-subgroup S. The list of `../p9_89817/notes.md` (all simple groups
  with |L|_3 = 3^9 and non-abelian Sylow 3-subgroups) contains no group whose Sylow 3-subgroup is indecomposable with
  |Z| = 9 and exponent 9.
- **S meet E(G) = T1.** k = 1 and L is simple with Sylow 3-subgroup T1, non-abelian, indecomposable and of class 3. By
  Proposition `prop:simple` of the 3^8 addendum, T1 is isomorphic to Syl_3(PSp_4(9)) and L = PSp_4(9). For p9.90082
  and p9.90184 this is already a contradiction. For p9.89816, Out(L) = 2^2, so S/T1 of order 3 does not embed in
  Out(L).
- **S meet E(G) = T2 = 3 x X.** As for S_3: for k = 1 no simple group with |L|_3 = 3^7 has a non-abelian Sylow
  3-subgroup of exponent 3; for k = 2, |L_1|_3 = 3, L_2 is PSL_3(9) or PSU_3(9), and S/T2 of order 9 does not embed in
  Out(L_1) x Out(L_2), which has order prime to 3.
- **S meet E(G) = T3.** L is PSL_3(9) or PSU_3(9), and |S : T3| = 27 does not divide |Out(L)|.

So none of the 8 systems is the fusion system of a finite group: all 8 are exotic.

## Records

The result logs `logs/stage2_p9.89816_result.log`, `logs/stage2_p9.90082_result.log`,
`logs/stage2_p9.90184_result.log` and the systems files `data/systems/p9.89816.g`, `data/systems/p9.90082.g`,
`data/systems/p9.90184.g` were written here from the seed-1 run, as for the groups of `../p9_6576_sys/`, with helper A
named as the finder. In Theorem Thmp^9 they are S_28 = p9.89816,
S_29 = p9.90082 and S_30 = p9.90184.
