# r6c3: the 49 815 descendants of 2187#9302 (working notes, 19 November 2026)

These are the groups S of order 3^9, rank 6 and p-class 3 with S/P_2(S) = Q = 3^{1+2}_+ x 3^4
(Q = SmallGroup(2187, 9302)) and |P_2(S)| = 9.  anupq dies on them (also with workspace 2*10^8),
and they are among the parents whose descendants GRPS39 does not contain.

## Why anupq fails

`PqPCover(Q)` has order 3^29: multiplicator M of rank 22, nucleus N = P_2(Q*) of rank 2.  The
descendants of step size 2 correspond to the allowable subgroups U of codimension 2 with
U + N = M, i.e. the complements of N in M: an affine space of 3^40 points.  The descendants are
the orbits of Aut(Q) (order about 5.6 * 10^15) on it, 49 815 of them, mostly regular.

## An explicit presentation (`r6c3_9302/sample.g`)

Every such S has generators a, b, x1, .., x4 lifting standard generators of Q, c = [b, a], and
P_2(S) = <p1, p2> central with p1 = [c, a], p2 = [c, b].  Forced: [c, x_i] = 1 (Hall-Witt) and
c^3 = 1 ([a^3, b] = [a, b]^3 in class 3, with a^3 central).  The remaining relations take values
in P_2: a^3, b^3, x_i^3, [x_i, a], [x_i, b] and [x_j, x_i], that is 2 + 4 + 8 + 6 = 20 values in
GF(3)^2, so 40 parameters (the 3^40 complements).  `FS39_9302PcGroup(par)` builds S with a
single collector; every parameter choice is consistent, and gamma (c^3) <> 0 or kappa
([x_i, c]) <> 0 is not.

The subgroup H = <a, b> has order 3^5, class 3 and Z(H) = P_2; X = <x_1, .., x_4> P_2 has
X', X^3 <= P_2, and [H, X] <= P_2.  Z~ = the preimage of Z(Q) = <c> x 3^4 (order 3^7) has class
at most 2: commutator form mu on Z~/P_2 and cube map q : Z~/P_2 -> P_2, and S acts on Z~ by
z -> z Phi(z, s) with Phi : Z~/P_2 x S/Z~ -> P_2 bilinear.

## The analogous family at order 3^8 (`order38` data)

The descendants of step size 2 of 729#498 = 3^{1+2}_+ x 3^3 (6 597 groups, from the library):
54 survive Stage 1a and Stage 1b, and Stage 2 finds 0 systems on all 54.  Their invariants
(scratchpad an54.g): the cube map q vanishes on Z~ for all 54; the commutator form mu on Z~/P_2
is 0 (15 groups, |Z(S)| = 27, 81, 243) or spans a line with radical of dimension 2 (39 groups,
|Z(S)| = 9, 27); rank Phi is 1, 2 or 3.

## Random sample at order 3^9

`r6c3_9302/run_sample.g`, seed 1: Stage 1a on random parameter choices (output `work/r6c3_9302/sample1a_seed1.txt`, copied here when done).  After
117 groups: 86 "no candidate", 31 "characteristic subgroup in all candidates", no survivor.
Random choices have q <> 0 and small automorphism groups, so they say little about the
survivors.  Group 206 of the sample survives Stage 1a.  Its candidates are E of order 3^8
(index 3, rank 6) and an abelian E = 9 x 3^4 with Out_S(E) = 3^2.  It has q <> 0 and
|Aut(S)| = 3^17, and Stage 1b rejects it (characteristic subgroup in all proto-essential
subgroups) (`run_survivor.g`).  The complete sample (600 groups, `sample1a_seed1.txt`): 406 "no candidate", 193 "characteristic subgroup
in all candidates", and this one survivor.

## Possible routes

1. Restrict the 3^40 parameters by provable necessary conditions, and enumerate orbits on what
   is left.
   * A 3'-automorphism of S maps injectively to Aut(Q).  The kernel of Aut(S) -> Aut(Q) is a
     3-group: it acts trivially on S/P_2, hence on P_2 = <[c,a], [c,b]>.
   * Every 3'-element of Aut(Q) is conjugate into GL_2(3) x GL_4(3).
   * So the groups with Aut(S) not a 3-group are the fixed points of elements g of prime order
     r in {2, 5, 13} of GL_2(3) x GL_4(3).  These fixed points form affine subspaces of the
     parameter space, and are taken up to C(g).
   * This needs a theorem that Aut(S) a 3-group forces F = F_S(S).  The 5^7 part of the
     addendum cites [DGMP, Corollary 6.2] for this (p = 5, with a cross-check).  It is not used
     here: the statement could not be checked, and the obvious argument only shows the
     following.  For a largest essential E, N_{Out_F(E)}(Out_S(E)) consists of restrictions of
     elements of Aut_F(S), so Out_S(E) is self-normalizing in Out_F(E).  That leaves
     Frobenius-type automizers such as 13:3, so it gives no contradiction.
2. Theory: show that every essential subgroup is of a special kind (index 3 containing Z~,
   ...), and use the U-argument of r7c3_notes.md or (R3).
3. Leave the family open in the write-up, with the evidence above.

## Why Stage 2 gives 0 for the analogues of order 3^8

Stage 2 again for 6561#1386062 with detailed output (19 November, 36 s):
* 4 Aut(S)-classes of proto-essential subgroups, of orders 3^7 (one, index 3) and 3^6 (three);
* automizer candidates exist for the class of order 3^7 (one t-closure in Out(P) of order
  544 195 584) and for one class of order 3^6 (two closures from the table for GL_3(3) x GL_2(3));
* of the 30 Borel groups, some are skipped because the focal subgroup cannot be S, and for the
  others no automizer candidate is compatible with the Borel group (N_A(T) = Aut_B(P) fails).

So the obstruction is the interplay of the Borel group with the closures, and no simple
property of S (like the cube map) explains it.  This route was not followed further.

## Generation of all 49 815 groups (19 November 2026): `generate_ladder.g`

anupq has to find the orbits of Aut(Q) on the 3^40 complements of N in M in one go.  Our guess
is that it fails because 3^40 (about 1.2 * 10^19) does not fit its integer labels (2^63 is about
9.2 * 10^18).  The orbits are computed here level by level.

* Q* = PqPCover(Q) (order 3^29), M = the last 22 pc generators (central, elementary abelian),
  N = P_2(Q*) (order 3^2, inside M).  Each generator of Aut(Q) (autpgrp, 22 generators) is
  lifted to Q* through the images of the 6 defining generators.  Its matrix on M is computed in a
  basis with N first.
* As an Aut(Q)-module, M/N has composition factors of dimensions 4, 6, 2, 8.  These are the
  relation slots x_i^3; [x_j, x_i]; a^3, b^3; [x_i, a], [x_i, b].  N is irreducible.  In a basis
  adapted to a composition series 0 < W1 < W2 < W3 < M/N (dimensions 4, 10, 12, 20; MeatAxe), the
  matrices are block lower triangular.
* A complement is U_h = rowspace [h | I] with h in Hom(M/N, N) (a 20 x 2 matrix).  A matrix
  g = [[B, 0], [C, A]] maps h to A^-1 (h B + C).  Restricting h to W_k commutes with this action,
  so the orbits are found level by level: the orbits of the stabilizers of the level-k
  representatives on the fibres.  The fibres have 3^8, 3^12, 3^4 and 3^16 points.
* Levels 1, 2, 3 give 3, 67 and 261 orbits.  On the last fibre, the elements of the stabilizer
  whose linear part (A44, B) is +-(I, I) act by translations.  Their span (dimension 4 to 12) is
  divided out, and the stabilizer acts affinely on the quotient: 8 636 301 points in all, instead
  of 261 * 3^16.
* Result: **49 815 orbits, the number of these descendants in the metadata of GRPS39.**  The
  groups S = Q*/U_h all have order 3^9, rank 6, p-class 3 and |P_2(S)| = 9 (checked for each).
  S/P_2(S) = Q*/M = Q by construction.  Run time about 10 minutes (levels 1-3: 5 minutes,
  level 4: 3 minutes, the pc codes: 6 minutes).
* Files: `../data/groups/q9302.txt` (the family `q9302`, the same format as the other group
  files: index;2187;9302;0;PcGroupCode); `q9302_params.txt` (the parameters h, in the adapted
  basis `q9302_basis.g`); `generate_ladder_out.txt` (the output of the run).

Stage 1a on `q9302` (`scripts/run_stage1a_named.sh q9302 2`, at nice 10 next to the pc2fibre
Stage 2 workers) started at 17:10 UTC.  About 5 s per group.  The first groups, which come from
the most symmetric parameters, often survive Stage 1a.

## Aut(S) for Stage 1b and Stage 2 (29 November 2026)

autpgrp (`AutomorphismGroupPGroup( S, "Over" )`) is very slow on some of these groups: 1010 s of
the 1024 s of Stage 1b for q9302.142, 1188 s for q9302.145, and more than 2.6 hours for q9302.148
and q9302.155. Its orbit computations are on the allowable subgroups under Aut(Q), and when Aut(S)
is small these orbits are huge (about 10^9 for 142). The ladder avoids them.

* For S = Q*/U the kernel of Aut(S) -> Aut(S/P_2(S)) = Aut(Q) is Hom(S/Phi(S), P_2(S)) = 3^12
  (x -> x f(x); P_2(S) is central and lies in Phi(S)). The image is the stabiliser of U in
  Aut(Q), where an automorphism of Q acts on Q* through a lift. This is the description of the
  automorphism group of a descendant in the p-group generation algorithm.
* `aut_ladder.g` computes Stab_{Aut(Q)}(U) level by level on the prefixes of h, in the stored
  adapted basis `q9302_basis.g`. On the top fibre it goes through the quotient by the
  translations of Kp, with an orbit of the stored length checked. The stabiliser of the point
  itself is then obtained by correcting each generator with an element of Kp, and adding the
  kernel K0 of Kp -> translations. The order is checked against |Stab(q)| / 3^rank. No orbit is
  larger than a fibre.
* Each generator of the stabiliser is lifted to Q*. It is checked that the lift fixes U, and
  that the induced map on G = PcGroupCode( code ) is an automorphism; G is the group of
  `../data/groups/q9302.txt`, whose code is checked. The 12 central automorphisms are added.
  The record of AutomorphismGroupPGroup format is then built:
  * Aut(S) soluble: glAutos is empty and agAutos is a layered pcgs along S/Phi(S), C2/C3 and C3.
    C2 is the kernel of the action on S/Phi(S), and C3 consists of the central automorphisms.
  * otherwise: glAutos are the lifts, glOrder is the order of the image in GL(6,3), and agAutos
    is the layered pcgs of the 3-group C2.
  The record is checked through FS_AutHandle on a fresh copy of G: the model has the expected
  order, and every generator is recognised. It is stored in `../data/aut/q9302.txt`.
* `../scripts/common.g` (FS39_PresetAut, called by FS39_Group and by the Stage 1b runner) sets
  the record as the attribute FSAutRec of S. FS_AutHandle and FS_FrattiniActionData then use it
  instead of autpgrp.
* Check: |Aut(S)| agrees with autpgrp for q9302.1, 9, 142 and 145. Group 1 has an insoluble
  Aut(S), with glOrder 1273417666560. The builder takes 1.6-9 s per group. Stage 1b with the
  stored records gives the same lines as with autpgrp (|Aut(S)|, |Aut:O^3| and the proto-essential
  classes), in 14-21 s instead of 15-1188 s.
