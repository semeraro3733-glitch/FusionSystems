# Helper B's groups p9.119950 and p9.119975 (parent 2187#9107): 8 systems, all exotic (14 December 2026)

Helper B's Stage 2 of unit 184 (parent 2187#9107, part 8 of `writeup/r4c3r5c3_facts.md`, so r5c3; d(S) = 5) found
4 systems on p9.119950 (40914 ms, at 13:07:35 UTC) and 4 on p9.119975 (44678 ms, at 13:09:29 UTC); B's progress
message of 13:35 UTC.  The parent is the parent of S_1 = known.4 = Syl_3(Alt(21)) and of
S_2 = p9.119983 = Syl_3((PSU_3(8) x PSU_3(8))<sigma, t>) (`validation/r5c3_psu8`), and the two groups turn out to be
relatives of S_2 (below).

## Verification (`rerun.g`, `rerun.out`)

Each group is rebuilt from `validation/c3gen/res9x_2187_9107.txt` (line = index - 118473, `units9s_manifest.txt`),
and its code is compared with the line of `data/stage1a/p9/u184_codes.txt`, the file B was given ("#CODE p9.119950
equal to the line of u184_codes.txt: true", the same for p9.119975).  Stage 2 with the random seeds 1 and 2 (systems
in `systems_<index>_seed<s>.g`, Stage 2 logs and checkpoints `stage2_<index>_seed<s>*`):

| Group | Systems | seed 1 | seed 2 | B |
|---|---|---|---|---|
| p9.119950 | 4 | 44638 ms | 31205 ms | 40914 ms |
| p9.119975 | 4 | 41266 ms | 31028 ms | 44678 ms |

Both seeds give B's number and the same four descriptions on both groups ("incomplete false"):

1. |Out_F(S)| = 8 (D8); one Aut_F(S)-class of essential subgroups E of order 3^7 (|Z(E)| = 27, class 3,
   exponent 9; 2 S-classes, |N_S(E) : E| = 3) with Out_F(E) = C2 x SL(2,3) of order 48;
2. |Out_F(S)| = 16 (C2 x D8), Out_F(E) = C2 x GL(2,3) of order 96;
3. |Out_F(S)| = 16 ((C4 x C2) : C2), Out_F(E) = C2 x GL(2,3) of order 96;
4. |Out_F(S)| = 32 ((C2 x C2 x C2 x C2) : C2), Out_F(E) = C2 x C2 x GL(2,3) of order 192.

Recorded at 13:50 UTC by `record_b6.py` (scratch directory) as `logs/stage2_p9.<index>_result.log` and
`data/systems/p9.<index>.g` (seed 1; seed 1 and seed 2 descriptions equal, k equal to B's).  Both data files were
read back in GAP (14:01 UTC, `readback6.g` in the scratch directory: 4 systems each, "same data as
systems_<index>_seed1.g (the input of nfy_w.g): true").

## The groups (`invariants_fast.g`, `invariants_fast.out`; `explore.g`, `explore.out`)

| Group | Z(S) | class | exponent | d(S) | S' | abelian maximal subgroups | 3-rank | sectional rank |
|---|---|---|---|---|---|---|---|---|
| p9.119950 | [3, 3] | 3 | 9 | 5 | SmallGroup(81,15) = 3^4 | 0 | 6 | 6 |
| p9.119975 | [3, 3] | 3 | 9 | 5 | SmallGroup(81,15) = 3^4 | 0 | 5 | 5 |
| p9.119983 = S_2 | [3, 3] | 3 | 9 | 5 | SmallGroup(81,15) = 3^4 | 0 | 5 | 5 |

All three have S/S' = 3^5, 3103 normal subgroups, are directly indecomposable ("direct factors [ 19683 ]"), and have
the same numbers of normal subgroups of order 3^8 by (abelian invariants, |Z|): ([3,3,3,3], 9) 113,
([3,3,3,3,3], 9) 6, ([3,3,3,3,3], 27) 2.  The normal subgroups of order 81 differ:

* p9.119950: SmallGroup(81,7) = C3 wr C3 (18), (81,12) (18), (81,13) (36), (81,15) (31); none is SmallGroup(81,9);
* p9.119975: SmallGroup(81,8) (18), (81,11) (18), (81,12) (18), (81,13) (36), (81,15) (13); none is (81,9);
* S_2: SmallGroup(81,9) (18), (81,11) (18), (81,12) (54), (81,15) (13).

In the notation of the 3^8 addendum (section "Direct products"), SmallGroup(81,7) = W = C3 wr C3 is a Sylow
3-subgroup of PSp_4(3) and Alt(9), SmallGroup(81,8) = X = B(3,4;0,0,2,0) is a Sylow 3-subgroup of no finite group,
and SmallGroup(81,9) = Y = B(3,4;0,0,0,0) is a Sylow 3-subgroup of PSL_3(19) and of PSU_3(8). As in S_2, where Q =
Y_1 x Y_2, the normal subgroup Q of order 3^8 with abelian invariants [3,3,3,3] and |Z(Q)| = 9 invariant under
Aut_F(S) is a direct product of two normal subgroups of S isomorphic to W (p9.119950) or X (p9.119975)
(`nfy_w_<index>.out`: "18 normal subgroups SmallGroup(81,7) of S in Q; 81 pairs with trivial intersection", "Q = W1
x W2: true", and the same with SmallGroup(81,8)).

Neither group is a Sylow 3-subgroup of an extension of L x L, L = PSU_3(8): a 3-subgroup of
Out(L x L) = Out(L) wr C2 lies in Out(L) x Out(L), so a Sylow 3-subgroup S of such an extension normalizes L x 1,
and S meet (L x 1), a Sylow 3-subgroup of L, would be a normal subgroup of S isomorphic to SmallGroup(81,9).
(`lines.g`, which compared S with the Sylow 3-subgroups of (L x L)Y for the 12 lines Y of `overgroups_s2.g`, was
stopped at 14:01 UTC inside the ANUPQ standard presentation of p9.119950; it is not needed.)

## Strongly closed subgroups (`sc_nfy.g`, `sc_nfy_<index>.out`)

In each of the 4 systems on each group there is one Aut_F(S)-class of essential subgroups (orders [ 2187 ], 3
S-conjugates of the representative), and the proper non-trivial strongly closed subgroups are, as in systems 3, 5,
8 and 12 of S_2 ("[ 6561, 2187, 729 ]"):

* Q of order 3^8, abelian invariants [3,3,3,3], |Z(Q)| = 9 (|E meet Q| = 3^6);
* a subgroup of order 3^7 with abelian invariants [3,3,3,3,3] and centre of order 27 (|E meet X| = 3^6);
* a subgroup of order 3^6 with abelian invariants [3,3,3,3] and centre of order 9 (|E meet X| = 3^5).

All three contain Z(S).  sc_nfy.g then stops: lines 51 and 56 have `QUIT;` inside an if-statement, which GAP
rejects as a syntax error, so the rest of the file (the constituent analysis for Y = SmallGroup(81,9), which does not
apply to these groups) was not run; the strongly closed part of the output is complete.  The constituents are
computed by `nfy_w.g` and `nfy_w2.g`.

## The constituents (`nfy_w.g`, `nfy_w2.g`; `nfy_w_<index>.out`, `nfy_w2_<index>.out`)

The argument of `validation/r5c3_psu8/nfy1.g` for S_2 (facts file, section 4): W_i is normal in S, so fully
normalized, and N_F(W_i) is saturated.  If F = F_S(G) for a finite group G, then N_F(W_i) = F_S(N_G(W_i)),
N_F(W_i)/W_i = F_{S/W_i}(N_G(W_i)/W_i), and N' = O^3(N_F(W_i)/W_i) is the fusion system of O^3(N_G(W_i)/W_i) on
T = hyp(N_F(W_i)/W_i).  So N' is realizable, saturated, and O^3(N') = N'.

`nfy_w.g` (first run, finished at 13:59 and 14:00 UTC) found the setting below but required LB(P) = UB(P) for every
P, which fails at T, so it printed no constituents; `nfy_w2.g` (run 14:06-14:14 UTC) handles the bound at T as
follows. For each of the 4 systems and both W = W_1 and W = W_2:

* T = hyp(N_F(W)/W) has order 81 and is isomorphic to W ("|S/W| = 243, 74 subgroup classes; hyp(N_F(W)/W) of order
  81 = SmallGroup(81,7)"; 68 subgroup classes and SmallGroup(81,8) for p9.119975).
* Bounds: with N = N_F(W)/W, LB(P) = O^3(Aut_N(P)) Aut_T(P) <= Aut_{N'}(P) <= UB(P) = Aut_N(P) for P <= T
  (hyperfocal subsystem theorem).  Of the T-classes of non-trivial subgroups of T (19 for C3 wr C3, 13 for
  SmallGroup(81,8)), exactly one has UB not 3-closed: a class of subgroups V of order 9 with |N_T(V)| = 27 and
  C_T(V) = V, where |LB| = |UB| = 24 (system 1) or 48 (systems 2-4).  The bounds differ at T (|UB| = 162, |LB| = 54
  for system 1; 324 and 108 for systems 2-4) and at 2 classes of proper subgroups with UB 3-closed ("the bounds
  differ at 2 T-classes of proper subgroups with UB 3-closed (not needed), at 0 with UB not 3-closed, and at T:
  true", in all 16 cases).
* By Alperin's theorem N' is generated by Aut_{N'}(T) and the automizers of the N'-essential subgroups, and an
  N'-essential P has Aut_{N'}(P) <= UB(P) not 3-closed, so P is T-conjugate to V and Aut_{N'}(P) is conjugate to
  Aut_N(V).  As |UB(T) : LB(T)| = 3 is prime, Aut_{N'}(T) is LB(T) or UB(T), and both are tried.  With UB(T) the
  generated fusion system is not saturated (the 3-part of |UB(T)| is 81, but Inn(T) has order |T/Z(T)| = 27 and is a
  Sylow 3-subgroup of Aut_{N'}(T)).  With LB(T) it is saturated, with O_3 = 1 and O^3 = itself, and
  IsIsomorphicFusionSystems identifies it with one of the reference systems below.

| System | Out_F(S) | Out_F(E) | p9.119950: N' for W_1, W_2 | p9.119975: N' for W_1, W_2 |
|---|---|---|---|---|
| 1 | D8 | C2 x SL(2,3) | M2, M2 | M1, M1 |
| 2 | C2 x D8 | C2 x GL(2,3) | M6, M6 | M2, M2 |
| 3 | (C4 x C2) : C2 | C2 x GL(2,3) | M6, M6 | M2, M2 |
| 4 | (C2^4) : C2 | C2 x C2 x GL(2,3) | M6, M6 | M2, M2 |

(summary lines: "[ [ 1, [ 2 ], [ 2 ] ], [ 2, [ 6 ], [ 6 ] ], [ 3, [ 6 ], [ 6 ] ], [ 4, [ 6 ], [ 6 ] ] ]" for
p9.119950 and "[ [ 1, [ 1 ], [ 1 ] ], [ 2, [ 2 ], [ 2 ] ], [ 3, [ 2 ], [ 2 ] ], [ 4, [ 2 ], [ 2 ] ] ]" for p9.119975.)

The reference systems are the saturated fusion systems F with O_3(F) = 1 and O^3(F) = F, computed at the start of
each run:

* On SmallGroup(81,7) = C3 wr C3 there are 6:
  * M1: |Out_F(S)| = 2; essential 3^3 with S4 and 3^2 with SL(2,3).
  * M2: |Out_F(S)| = 2; essential 3^2 with SL(2,3).
  * M3: |Out_F(S)| = 2; essential 3^{1+2}_+ with SL(2,3) and 3^3 with S4.
  * M4: |Out_F(S)| = 4; essential 3^{1+2}_+ with GL(2,3) and 3^3 with C2 x S4.
  * M5: |Out_F(S)| = 4; essential 3^3 with C2 x S4 and 3^2 with GL(2,3).
  * M6: |Out_F(S)| = 4; essential 3^2 with GL(2,3).

  The fusion systems of Alt(9), Sym(9), PSp_4(3) and PSp_4(3).2 are M1, M5, M3 and M4 ("realized reference
  systems: [ true, false, true, true, true, false ]").  By [PS] there are exactly four realizable ones, W_1, W_3, W_4
  and W_5 in the notation of the 3^8 addendum (section "Direct products").  So M2 and M6, with W_2 < W_6, are the
  exotic W_2 and W_6.
* On SmallGroup(81,8) = X = B(3,4;0,0,2,0), a Sylow 3-subgroup of no finite group, there are 2:
  * M1: |Out_F(S)| = 2; essential 3^2 with SL(2,3).
  * M2: |Out_F(S)| = 4; essential 3^2 with GL(2,3).

  They are X_1 < X_2, and both are exotic.

So in every case N' is exotic.  It would be realizable if F were the fusion system of a finite group, so all 8 systems
on S_25 = p9.119950 and S_26 = p9.119975 are exotic.  The proof of Prop. p:3^9S25 in
`writeup/r4c3r5c3_draft.tex` uses only the bounds and does not need the identification: the realizable systems on
C3 wr C3 have an essential subgroup of order 27, while every N'-essential subgroup is T-conjugate to V.
