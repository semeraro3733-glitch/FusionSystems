# Planning the families of 3-class 3 and rank 4 or 5 (2 December 2026)

After r3c3 the groups of order 3^9 not yet treated are those of 3-class 3 and rank 4 (r4c3, 248 989 396 groups) or 5
(r5c3, 684 890 930 groups). At the speed of Stage 1a on r4c4 (about 0.25-0.35 s per group) all of them would take about
70 000-90 000 CPU-hours, far more than the four sessions have. This directory has the planning data.

* `byorder.g`, `byorder.out`: the parents (from the GRPS39 metadata, `data/grps39_class_matrix.g`) by their order, that
  is by |P_2(S)| = 3^9 / |S/P_2(S)|. In r4c3, the 17 192 parents of order 3^8 (|P_2(S)| = 3) have 2 007 055 descendants
  (at most 24 708 each); the 281 parents of order 3^7 have 68 652 567 and the 6 of order 3^6 have 178 329 774. In r5c3
  the 4 255 parents of order 3^8 alone have 100 451 014 descendants.
* `sample_parent.g`, `sample_729_425.out`: 40 random descendants of the largest r4c3 parent 3^6#425 (117 484 863
  descendants), taken as Qs/U for random allowable subspaces U of the multiplicator of the 3-covering group Qs (so each
  isomorphism type appears with probability proportional to its Aut(Q)-orbit length). All 40 are rejected by Stage 1a
  (34 with no candidate essential subgroup, 4 by a characteristic subgroup of order 729, 2 by one of order 3), about
  1 s per group on the loaded machine.
* `sample_small.g`, `sample_r4c3_6561.out`: 20 random parents of order 3^8 of r4c3 (uniform over parents), up to 5
  random descendants of each: 48 groups, 2 survive Stage 1a (two descendants of 6561#262632, with a single candidate,
  abelian of order 3^6 and rank 5 with Out_S = 3^2), 0.36 s per group on the loaded machine (niced, with four other
  GAP processes on four cores).

Decision: the next family after r4c4 and r3c3 is r4c3 restricted to the parents of order 3^8, that is the groups of
3-class 3 and rank 4 with |P_2(S)| = 3 (670 units of 3000 groups, `data/stage1a/r4c3_units.txt`; the other 287 parents
are listed in `scripts/excluded_parents.txt`). Its Stage 1a should take about 150-200 CPU-hours. The rest of r4c3 and
all of r5c3 stay outside the computation unless a reduction like the one for 3^6#122 (`r3c3_122/notes.md`) is found.

## A necessary condition for |P_2(S)| = 3 that turned out not to be selective (2 December 2026, 11:45 UTC)
For every subgroup E of S, P_2(E) <= P_2(S) (the lower exponent-3 central series is monotone). If |P_2(S)| = 3 and F is
saturated with O_3(F) = 1, then Z = P_2(S) (central, characteristic) is not normal in F, so by Alperin's theorem some
fully normalized F-essential E has an F-automorphism moving Z; as P_2(E) is characteristic in E and lies in Z, this
forces P_2(E) = 1, that is, E has 3-class at most 2. With the Frattini bound |E : Phi(E)| >= |N_S(E) : E|^2 this
leaves, among the subgroups containing Phi(S) (which is abelian; Phi(S) itself is never essential here), the maximal
subgroups and the subgroups of index 9 with |E : Phi(E)| >= 81; the elementary abelian subgroups of order 3^6 above
Phi(S) with |S : E| = 27 are excluded (SL_2(27) would need |C_Phi(s)| <= 27, SU_3(3) would need [E, S, S] of order 9).
For E not containing Phi(S), the transvections induced by Phi(S) form an offender on E/Phi(E), and Henke's FF-module
theorem gives |N_S(E) : E| = 3 and O^{3'}(Out_F(E)) = SL_2(3).
`pclass_test.g`, `pclass_test_r5.out`: on 9 descendants of three parents of order 3^8 of r5c3, every group has 4 of
its 121 maximal subgroups and 157 of its 1210 subgroups of index 9 above Phi(S) of 3-class at most 2 (the same counts
for all three parents). So the condition does not reduce the number of groups to be treated, and it was not pursued.

## Stage 1a on the large parents, and four lemmas for 3-class 3 (2 December 2026, 12:31 UTC)
Notation: S of 3-class 3, Phi = Phi(S) (abelian), Z = P_2(S) (central), Q = S/Z the parent, S = Qs/U with
W = U meet N; E an essential subgroup of a saturated fusion system on S (every a in Phi normalizes E, as
[E, a] <= Z <= E).
* `trace_parent.g`, `trace_729_425.out`: on random descendants of 729#425, Stage 1a forms 29-101 candidates per group
  and 18-28 S-classes of them pass the cheap tests (index and type, Frattini index, centric, faithful on E/Phi(E)):
  the maximal subgroups and the subgroups of index 9 containing Phi, and subgroups of order 3^5 and 3^6 with
  |N_S(E):E| = 9 not containing Phi.  All of them are rejected by the tests through characteristic series (order
  of Aut(E) from the factors, stability kernel); none reaches the computation of Aut(E) (the counters FS38_Counts).
* Lemmas (proofs in `c3pre.g`): (B) if Phi is not contained in E, Z is not Aut_F(E)-invariant; (A) if
  Phi <= E, Phi and Z are not both Aut_F(E)-invariant; (D) if Phi is not contained in E and
  |Z : Z meet Phi(E)| = 3, then |N_S(E):E| = 3 (the image of Phi in Out_F(E) is an offender on E/Phi(E); Henke's
  theorem); (C) if Z is Aut_F(E)-invariant, no element of N_S(E) outside E induces on E/Z an automorphism in
  O_3(Aut(E/Z)) (the preimage of O_3(Aut(E/Z)) in C_{Aut_F(E)}(Z) is a normal 3-subgroup).  (C) is a condition on
  the subgroup E/Z of the parent only.
* `lemmaC_parent.g`, `lemmaC_pass.g`: for Q = 729#425, (C) fails for 200 of the 210 subgroups of Q above Phi(Q)
  with N_Q(Ebar) > Ebar; the exceptions are the elementary abelian maximal subgroup and nine elementary abelian
  subgroups of order 81.
* `lemmaAB.g`, `lemmaAB_729_425.out` (12 groups): (B), with a list of visibly characteristic subgroups, rejects 117 of
  the 367 candidates past the cheap tests; the remaining candidates not containing Phi (E/Z elementary abelian of
  order 27, |N_S(E):E| = 9) are rejected by (D).
* `zmover.g`, `zmover_729_425.out`: the condition that some essential subgroup moves Z, tested through P_2 alone
  (P_2(E) < Z, a condition on W only), is not selective: the maximal and index-9 candidates have |P_2(E)| <= 9.
* `c3pre.g`, `c3pre_test.g`, `c3pre_729_425.out`: a pre-test from (A), (B), (D) and (R3) for the
  subgroups Z and Phi rejects about half of the descendants of 729#425, but costs as much time as Stage 1a itself
  (0.6-1.0 s per group against 0.5-1.3 s), so it gains nothing and is not used.  `c3pre_r6c3.out` (finished
  13:26 UTC): on the 2414 Stage 1a survivors of r6c3 it keeps r6c3.52310 (20 systems) and rejects 2 groups, both of
  them already rejected by Stage 1b (1.2 s per group); consistent with the lemmas, and of no use after Stage 1a.
So no reduction of the kind found for 3^6#122 is in sight for the large parents with these tools, and r4c3 with
|P_2(S)| >= 9 and r5c3 stay outside the computation.

## A pre-test for |P_2(S)| = 3 through the subgroup that moves P_2(S) (2 December 2026, 13:44 UTC)
`zpre.g` (lemma and proof in its header): if |P_2(S)| = 3 and F is saturated on S with O_3(F) = 1, some F-essential
subgroup E moves Z = P_2(S), so E has 3-class at most 2 (P_2(E) <= Z is characteristic in E) and Z is not
characteristic in E; both properties are invariant under S-conjugation, so some Stage 1a candidate with them must pass
the tests for candidates.  FS39_ZMoverPre runs Stage 1a with the candidates restricted in this way and rejects only on
"no candidate essential subgroup".
* `zpre_speed.g` MODE "known", `zpre_known.out`: r6c3.52310 (|P_2(S)| = 3, 20 systems) is kept; all 1523 Stage 1b
  survivors of r6c3 have |P_2(S)| = 3, and none is rejected by the pre-test.
* `zpre_sample_r5.txt`: 60 random groups of r5c3 with |P_2(S)| = 3 (12 parents of order 3^8 chosen with probability
  proportional to their number of descendants, all with 78 732 descendants; 5 descendants each, streamed with
  scripts/gen_descendants_stream.g).  `zpre_full_r5.out`, `zpre_pre_r5.out`: Stage 1a rejects all 60 ("no candidate
  essential subgroup"), 0.45 s per group; the pre-test also rejects all 60, in the same time (1611 of the 4061
  candidates have 3-class at most 2).
* `zpre_prof.g`: the Stage 1a timers on these 60 groups: candidates 39%, tests through characteristic series 37% (164
  candidates of order > 3^6, all rejected there), Frattini tests 16%, type 7%.  The candidates that reach the
  expensive tests are those with a large Frattini quotient, which have 3-class at most 2 anyway, so the restriction
  saves nothing.
So r5c3 with |P_2(S)| = 3 (100 451 014 groups) would still need about 13 000 CPU-hours of Stage 1a; it stays outside
the computation.
