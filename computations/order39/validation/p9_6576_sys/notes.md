# Helper B's groups with systems in unit 142 (parent 2187#6576): all 27 systems are exotic (14 December 2026)

Helper B's Stage 2 found systems on 13 groups of the family p9 in unit 142 (parent 2187#6576, part 6 of
`writeup/r4c3r5c3_facts.md`, so r4c3; d(S) = 4). B's first message (09:21 UTC) named three of them,
p9.86064 (2 systems), p9.86076 (1) and p9.86257 (1); the messages of 09:41 and 09:45 UTC give all 13, with
17 systems. Here each group is rebuilt from `validation/c3gen/res9x_2187_6576.txt` (line = index - 72483,
unit 142 of `units9s_manifest.txt`), and Stage 2 is run with the random seeds 1 and 2: `rerun.g`
(`rerun.out`) for the first three, `rerun2.g` (`rerun2.out`) for the next ten, with the systems in
`systems_<index>_seed<s>.g`. For every group both seeds give B's number and the same descriptions:

| Group | Systems | Out_F(S) | Aut_F(E) | ms (seed 1, seed 2) |
|---|---|---|---|---|
| p9.86064 | 2 | C8; QD16 | SL(2,9); SL(2,9) : C2 | 13987, 7934 |
| p9.86070 | 1 | C8 | SL(2,9) | 13227, 6928 |
| p9.86074 | 2 | C8; QD16 | SL(2,9); SL(2,9) : C2 | 11445, 7950 |
| p9.86076 | 1 | C8 | SL(2,9) | 10798, 5697 |
| p9.86078 | 2 | C8; QD16 | SL(2,9); SL(2,9) : C2 | 13055, 7109 |
| p9.86250 | 1 | C8 | SL(2,9) | 11606, 6394 |
| p9.86252 | 1 | C8 | SL(2,9) | 10507, 5874 |
| p9.86254 | 1 | C8 | SL(2,9) | 9967, 5907 |
| p9.86256 | 1 | C8 | SL(2,9) | 10596, 5915 |
| p9.86257 | 1 | C8 | SL(2,9) | 11783, 6537 |
| p9.86258 | 1 | C8 | SL(2,9) | 10549, 6613 |
| p9.86654 | 1 | C8 | SL(2,9) | 10039, 5386 |
| p9.86658 | 2 | C8; QD16 | SL(2,9); SL(2,9) : C2 | 10147, 6699 |
| p9.86657 | 1 | C8 | SL(2,9) | 7910, 4939 |
| p9.86661 | 2 | C8; QD16 | SL(2,9); SL(2,9) : C2 | 9421, 6407 |
| p9.86079 | 1 | C8 | SL(2,9) | 9665, 4852 |
| p9.86235 | 1 | C8 | SL(2,9) | 10136, 4909 |
| p9.86247 | 1 | C8 | SL(2,9) | 8631, 5326 |
| p9.86259 | 1 | C8 | SL(2,9) | 9656, 4743 |
| p9.86644 | 2 | C8; QD16 | SL(2,9); SL(2,9) : C2 | 11303, 6865 |
| p9.86660 | 1 | C8 | SL(2,9) | 7856, 4720 |

The results are recorded as `logs/stage2_p9.<index>_result.log` and `data/systems/p9.<index>.g` (the first three at
10:05 UTC, the other ten at 10:26 UTC by `record_b2.py` in the scratch directory: seed 1 and seed 2 descriptions
equal, k equal to B's; each data file read back in GAP). The two groups p9.86657 (1 system) and p9.86661 (2) of B's messages of 10:17 and 10:30 UTC were rerun
in the same way by `chain3.sh` (`rerun3.g`, `rerun3.out`; seeds 1 and 2 agree with B) and recorded at 11:05 UTC
by `record_b3.py`. The four groups p9.86079, 86235, 86247 and 86259 (1 system each) of B's message of 11:02 UTC
were rerun by `chain4.sh` (`rerun4.g`, `rerun4.out`; seeds 1 and 2 agree with B) and recorded at 11:15 UTC by
`record_b4.py`. With them unit 142 has 19 groups with systems and 24 systems.  The groups p9.86644 (2 systems) and
p9.86660 (1) of B's p9 report of 12:00 UTC (not ingested: B found miscopied base64 lines in it; the groups again in
B's message of 12:16 UTC) were rerun by `chain5.sh` (`rerun5.g`, `rerun5.out`: the codes computed here from the
residual equal the P CODE lines of B's report, and seeds 1 and 2 agree with B) and recorded at 12:22 UTC by
`record_b5.py`.  With them unit 142 has 21 groups with systems and 27 systems.

## The groups and the systems (`ident.g`, `ident_<index>.out`)

All 21 groups have the same invariants: |S| = 3^9, |Z(S)| = 9, |S'| = |Phi(S)| = 3^5, exponent 9,
class 3, d(S) = 4, 328 normal subgroups, directly indecomposable (`exotic_<index>.out`). (They are not
isomorphic: the residual lists one group per isomorphism class.)

Each system has one class of essential subgroups, E = 3^5 elementary abelian with |N_S(E)| = 3^7,
and K = O^{3'}(Aut_F(E)) = SL(2,9) acts on E as natural 4 + trivial 1 (E = [E, K] x C_E(K); checked by
`ident.g` for all 21 groups and all 27 systems, `ident_<index>.out`: K has composition factors of dimensions 4
(non-trivial) and 1 (trivial) on E, and dim C_E(K) = 1).

## Strongly closed subgroups (`exotic.g`, `exotic_<index>.out`)

As for p9.89817, with one representative of each F-class of essential subgroups (here one class):
in every one of the 27 systems O_3(F) = 1, and the only proper non-trivial strongly closed subgroup is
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

So none of the 27 systems is realisable: all 27 are exotic.

## Invariants for the table (`invariants_fast.g`, `invariants_fast.out`)

`invariants.g`, `invariants3.g` and `invariants4.g` (depth-first search through the classes of maximal subgroups, as for
p9.89817, with IdGroup deduplication only up to 3^6) had not finished the first group after 85 minutes (no output) and
were stopped at about 12:02 UTC.  They are replaced by `invariants_fast.g`, which uses
`../systems_invariants/invariants_fast.g`: the 3-rank by a depth-first search over the elementary abelian subgroups
containing Omega_1(Z(S)) (exact deduplication, bound rank(E) + log_3 |C_S(E) : E|), and the sectional rank as the largest
d(H), where only the subgroups of order 3^k with k >= r + 2 need to be scanned (r the current maximum, at least
max(d(S), 3-rank)).  The same code gives the reference values of the eight groups in
`../systems_invariants/invariants_fast_check.out` (p9.89817: 3-rank 6, sectional rank 6; r2c8.3: 2, 2; r3c5.39817: 5, 6;
r3c5.61011: 6, 6; r3c5.115488: 4, 4; r4c5.23618: 4, 4; r4c4.6980491: 5, 5; r4c4.6984357: 4, 4).

All 19 groups (`invariants_fast.out`, 1 to 3 s each), and p9.86644 and p9.86660 (`invariants_fast5.g`,
`invariants_fast5.out`, 3.1 and 1.5 s), have the same values: "|Z(S)| = 9, class 3, exponent 9, d(S) = 4,
|S'| = 243, abelian maximal subgroups: 0, 3-rank 5, sectional rank 5".  So they are groups of rank 4 (family r4c3), and
in the table of Theorem Thmp^9 each has rank 5 and no abelian subgroup of index 3.
