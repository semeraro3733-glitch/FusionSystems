# 3-class 3 with |P_2(S)| = 9: Lemma R3Z and the U-level filter

8 December 2026.  This directory is about the groups S of order 3^9 and 3-class 3 with |P_2(S)| = 9: the descendants
of the 281 parents of order 3^7 in r4c3 (68 652 567 groups) and of the 25 in r5c3 (584 439 916 groups), 306 parents
and 653 092 483 groups (`../c3plan/byorder.out`).  They are far too many for the stages.  The aim is a filter that
works on the allowable subspace U alone (linear algebra over GF(3), microseconds per U), together with an orbit
ladder that runs it on one U per Aut(Q)-orbit (the enumeration ladder, task 126).  What the filter cannot decide goes
to the usual Stage 1a/1b/2.

Files:
* `r3zlib.g`, `r3zfilt.g`: the reference implementation of Lemma R3Z on groups (candidates, necessary conditions,
  certificates).  Used for probes and checks only, not in production.
* `cand9.g`: per parent, the U-independent candidate data (written to `cand9<TAG>_<order>_<id>.dat`), and a GAP
  prototype of the tier-1 tests that is checked on random U against the groups and against `r3zlib.g`.
* `filt9.h`, `filt9.c`: the tier-1 filter in C.  `filt9 -v data samples` replays the samples of `cand9.g` and
  compares verdicts.  `filt9 -R data N seed [aut3 [out k]]` runs N random U and prints the verdict counts and the
  residual candidates.
* `cand9diag*.g`: diagnostics for residual candidates: overgroups between N_S(E) and S (`cand9diag2.g`), line
  invariants for T = 3^2 (`cand9diag3.g`).
* The orbit ladder (one U per Aut(Q)-orbit, i.e. one per isomorphism class of S):
  * `ladder9.g` (read after `cand9.g`): the levels of a G_M-composition series of M/N, with the orbits and
    stabilisers of the truncated points.  It writes, per node, the affine action of the node stabiliser on the top
    coordinates (`nodes9<TAG>_<order>_<id>.txt`).
  * `lev0.c`: level 0 (G_M on the 2-dimensional quotients of N) in C for dim N >= 7.  That is 896 260 points for
    dim N = 8 and 8 069 620 for dim N = 9 (2187#6477), about 45 s.  It writes orbit representatives and stabiliser
    elements; `ladder9.g` closes the stabilisers up to |G_M| / orbit size.  The elements are Schreier generators at
    the first points of the breadth-first order, 40 random walks of length 120 from the representative, and random
    Schreier generators.  (Random Schreier generators alone, 60 of them, generated a subgroup of index 2 of a
    stabiliser on 2187#5878 in a test with level 0 in C at dim N = 6; `ladder9.g` stopped with an error, as it
    should.  With the random walks the test gives COUNT OK and the same 2 379 residual U.)
    `ladder9.g` writes the input of `lev0` to a stream with print formatting off (8 December 2026, 20:06 UTC).
    Before that it used `PrintTo`/`AppendTo` to a file name, and GAP broke the 83-character matrix lines of
    dim N = 9 with a backslash, so `lev0` stopped on 2187#6477.  On the joined input: 106 orbits, 57 s, 75 MB.
  * `enum9.c`: the top level by breadth-first search modulo the translations.  It runs tier 1 on one U per orbit and
    checks the orbit count against GRPS39 ("COUNT OK").
  * `run9.sh PID TAG`: all three steps for one parent; the residual U go to `res9<TAG>_<order>_<id>.txt`.
  * `setup9.g`, `stage9.g`: the residual U as groups, for Stage 1a.

Notation.  Q is the parent (order 3^7, 3-class 2), Q* its 3-covering group, M the multiplicator (elementary abelian,
central in Q*, dimension m) and N <= M the nucleus.  U < M has codimension 2 with U + N = M, and S = Q*/U.  Then
Z := P_2(S) = M/U has order 9 and is central in S.  In `cand9.g` the basis B of M begins with a basis of N, and U is
given by an m x 2 matrix P with U = left kernel of P, so that pi_U(v) = vP identifies M/U with GF(3)^2.  For a
subgroup Eb of Qb = Q*/M = Q, Eh is its preimage in Q* and E = Eh/U; E contains Z.

## 1. Lemma R3Z

**Lemma R3Z.**  Let F be a saturated fusion system on S.  Suppose that every candidate E_0 (section 1.1) either fails
a necessary condition (section 1.2) or has a certificate (section 1.4).  Then Z is normal in F, so O_3(F) <> 1.

So S carries no saturated fusion system with O_3(F) = 1 once all its candidates are dealt with.

### 1.1 Candidates

**Theorem (Gautam, Theorem 3.6 and its proof).**  Let 1 = Z_0 < Z_1 < ... < Z_n = [S, S] be normal subgroups of S
with |Z_{i+1} : Z_i| = 3, and let C(S) be the set of the subgroups {s in S : [s, x] in Z_i}, where 0 <= i < n and
x in S \ Z_i with x^3 in Z_i.  If F is saturated on S and E is F-essential, then for some i the subgroup E is
F-conjugate to a member E_0 = {s : [s, x] in Z_i} of C(S) that is essential in the saturated subsystem SC_F(Z_i) of
F on S.

The series used here runs through D = S' cap Z and the preimages in S' of a fixed chain of Q' (any refinement is
allowed):
* upper candidates (Z_i >= D): the preimages of C_Q(xA/A), for A in the fixed chain of Q' and xA of order 3 in Q/A;
  these do not depend on U;
* lower candidates (Z_i < D): C_S(x) for x of order 3 in S, and {s : [s, x] in A} for A of order 3 in D with
  x^3 in A.  All such A are taken, which gives a superset.

### 1.2 Necessary conditions

E_0 is essential in some saturated fusion system on S (namely SC_F(Z_i)), so it satisfies:
* E_0 is S-centric, |E_0| > 3, E_0 is not cyclic and N_S(E_0) > E_0;
* T := N_S(E_0)/E_0 = Out_S(E_0) is a Sylow 3-subgroup of a group with a strongly 3-embedded subgroup ("type");
* |E_0/Phi(E_0)| >= |T|^2 ([PS, Proposition 4.8]; drop "rank"/"rk");
* (stability) no element of N_S(E_0) \ E_0 acts trivially on all factors of a chain of characteristic subgroups of
  E_0.  Such an element tau would give c_tau in the stability group of the chain, a normal 3-subgroup of Aut(E_0).
  So c_tau would lie in O_3(Aut_{F'}(E_0)) = Inn(E_0) (F' = SC_F(Z_i); E_0 is radical and centric), and tau would be
  in E_0 C_S(E_0) = E_0.  Special cases:
  * the series 1 < Phi(E_0) < E_0 is "kPhi": by Burnside, no tau in N_S(E_0) \ E_0 centralises E_0/Phi(E_0);
  * the series 1 < Omega_1(Z(E_0)) < E_0 is "kO1": no tau in N_S(E_0) \ E_0 with [E_0, tau] <= Omega_1(Z(E_0)) and
    [Omega_1(Z(E_0)), tau] = 1;
* (safe) if T is not cyclic, some factor of the characteristic chain Ch(E_0) has order > 3^safe(T) (section 1.4,
  (iii'): otherwise O^{3'}(Out(E_0)) would be trivial).  Used only in `r3zlib.g`.

### 1.3 Proof of Lemma R3Z

The proof is a descending induction on n:

> Claim(n): every morphism phi : P -> P' in F with Z <= P and |P| >= n satisfies phi(Z) = Z.

Claim(|S|) holds because Z is characteristic in S.  Assume Claim(n+1) and let phi : P -> P' with |P| = n and Z <= P.
By the Alperin-Goldschmidt theorem, phi is a composite of restrictions of automorphisms phi_j in Aut_F(R_j) along
P = P_0, P_1, ..., P_k = P', where each R_j is S or a fully normalized F-essential subgroup with P_{j-1} <= R_j.
Inductively Z <= P_{j-1} <= R_j.  If |R_j| > n, then phi_j(Z) = Z by Claim(n+1).  Otherwise R_j = P_{j-1} is a fully
normalized essential subgroup of order n.  So Claim(n) follows from

> (*) Aut_F(R) normalizes Z for every fully normalized F-essential R of order n,

which is proved from Claim(n+1) as follows.

**A Z-fixing isomorphism.**  By Gautam, R is F-conjugate to a candidate E_0 that is essential in SC_F(Z_i).  Take an
isomorphism psi : E_0 -> R in F.  Since R is fully normalized, Aut_S(R) is a Sylow 3-subgroup of Aut_F(R).  So for
some chi in Aut_F(R), phi = chi psi maps Aut_S(E_0) into Aut_S(R).  Then N_phi = N_S(E_0), and since R is receptive,
phi extends to phi~ : N_S(E_0) -> S.  As |N_S(E_0)| > n and Z <= N_S(E_0), Claim(n+1) gives phi~(Z) = Z.  So
phi(Z) = Z, and phi~ maps Aut_S(E_0) into Aut_S(R).  In particular Out_S(E_0) embeds in Out_S(R).

**The end of the induction.**  Applied for all n down to |Z|, this shows that every automorphism in the Alperin
decomposition normalizes Z.  Each R_j contains Z (Z <= Z(S) <= C_S(R_j) <= R_j), so every morphism of F extends to
one that maps Z to Z, and Z is normal in F.  If F has no essential subgroups, Z is normal in F directly.

### 1.4 Certificates

Here R and phi are as in 1.3, and E_0 is the candidate.

**(i) Z is characteristic in E_0** (a named characteristic subgroup, or a combination of them).  Then phi(Z) = Z is
characteristic in R, so Aut_F(R) normalizes Z.

**(iii') Small characteristic factors.**  Suppose there is a chain 1 = X_0 < X_1 < ... < X_k = X of characteristic
subgroups of E_0 with Z <= X, whose factors have order at most 3^safe(T).  Here safe = 1 if T is cyclic,
safe(3^2) = 3, safe(3^3) = safe(3^{1+2}_+) = 5, safe(3^4) = 7, and safe = 3 for the other non-cyclic types.

Proof.  phi carries the chain to a characteristic chain of R through Z, with the same factor orders.  Out_S(R)
contains a copy of Out_S(E_0), so T_R := Out_S(R) is non-cyclic if T is.  For |S| = 3^9 we have
|R/Phi(R)| >= |T_R|^2 and |R| |T_R| <= 3^9, so a non-cyclic T_R is one of 3^2, 3^3, 3^{1+2}_+ or 3^{1+2}_- (the
last is the Sylow subgroup of ^2G_2(3) = PGammaL_2(8)).  The values 3, 5, 5, 3 make safe monotone along the possible
embeddings (3^2 into the others, or an isomorphism), so safe(T_R) >= safe(T).

Let H = O^{3'}(Aut_F(R)) and Hbar its image on one factor (of dimension d <= safe(T_R)).
* If T_R is cyclic, d = 1 and GL_1(3) is a 3'-group, so Hbar = 1.
* Otherwise O^{3'}(Out_F(R)/O_{3'}) has a simple normal subgroup K from the list for T_R: L_2(9), L_3(4), M_11
  (3^2); L_2(27) (3^3); U_3(3) (3^{1+2}_+); L_2(8) (3^{1+2}_-).  A 3-soluble group with a strongly 3-embedded
  subgroup has cyclic Sylow 3-subgroups.  Since H is generated by 3-elements, either Hbar = 1 or the kernel is a
  3'-group and Hbar has K as a section.  But |K| has a prime divisor (5, 7 or 11) that does not divide |GL_d(3)| for
  d <= safe(T_R): |GL_3(3)| = 2^5 3^3 13, and |GL_5(3)| has no prime divisor 7.  So Hbar = 1.

Thus H stabilizes the chain on X.  Its image in Aut(X) is a normal 3-subgroup of the image of Aut_F(R), and is
therefore contained in the image of the Sylow subgroup Aut_S(R).  That image centralizes Z (Z <= Z(S)), so H
centralizes Z.  Finally Aut_F(R) = H N_{Aut_F(R)}(Aut_S(R)) (Frattini).  Every element of N_{Aut_F(R)}(Aut_S(R))
extends to N_S(R) by receptivity, so it maps Z to Z by Claim(n+1).

**(ii) Mov chain** (E_0 normal in S, or case (a) of Lemma NN).  Suppose there is a chain 1 = X_0 < ... < X_k of
characteristic subgroups of E_0 with Z <= X_k and [X_j, N_S(E_0)] <= X_{j-1}.

Proof.  If E_0 is normal in S, then N_S(E_0) = S and phi~ is in Aut_F(S), so we may take R = E_0.  H = O^{3'}(Aut_F(R))
is generated by the conjugates of Aut_S(R), which centralize every factor because the X_j are characteristic.  So H
stabilizes the chain, and as in (iii') it centralizes Z.  The rest is the Frattini argument as in (iii').  In case
(a) of Lemma NN, phi~(N_S(E_0)) = N_S(R), so the chain property transfers.

**Lemma X1 (T = 3^2, group form; `r3zlib.g`).**  Let E be essential and fully normalized with Out_S(E) = 3^2.  Then
O^{3'}(Out_F(E)/O_{3'}) is L_2(9) = A_6, L_3(4) or M_11, possibly with automorphisms; a 3-soluble group with a
strongly 3-embedded subgroup has cyclic Sylow 3-subgroups.  N_K(T) contains an element of order 4 acting on T
(3^2:4 in A_6, 3^2:Q_8 in L_3(4), 3^2:SD_16 in M_11).  By the Frattini argument, some 2-element of
N_{Out_F(E)}(Out_S(E)) acts on T with order 4.  Its lift extends by receptivity to a 2-element alpha~ of
Aut_F(N_S(E)) that normalizes E, and also Z by Claim(n+1), and acts with order 4 on N_S(E)/E.  So if
Stab_{Aut(N_S(E))}(E, Z) has no such 2-element, E is not essential ("X1").

**Lemma X2 (T = C_3).**  For a characteristic W with Z <= W <= Omega_1(Z(E)) on which t acts as a transvection; see
section 2.4 (statement, proof and the tier-1 forms X2c, X2d, X2n).  `r3zlib.g` uses the group form with
Stab_{Aut(N_S(E))}(E, Z).

**Lemma NN (E_0 not normal in S).**  In case (a), E_0 is fully normalized in F.  Then E_0 is itself F-essential, and
(ii), X1 and X2 apply to E_0 with N_S(E_0).  In case (b), |N_S(R)| > |N_S(E_0)| and (R, Z) is isomorphic to (E_0, Z).
* For |S : N_S(E_0)| = 3, R is normal in S, and `NNCaseB` checks every normal V with the invariants of (E_0, Z).
* Rank exclusion: |Out_S(R)| >= 3 |T|, so |R/Phi(R)| >= 9 |T|^2, i.e. rank(E_0) >= 2 + 2 log_3 |T|.  For |T| = 9
  this needs |Out_S(R)| >= 27, and then R is elementary abelian of order 3^6 (README, "Out_S(E) of order 27").  So
  case (b) is impossible when rank(E_0) < 2 + 2 log_3 |T|.

(i) and (iii') need no case distinction, since phi transfers them to any fully normalized R.

## 2. Tier 1: the tests on U

`cand9.g` computes, once per parent, the candidates Eb <= Q and their U-independent data.  Upper candidates come from
C_Q(xA/A).  Lower candidates come from the maps c_x : C_Q(x)^ -> M, c -> [c, x^], and depend on U only through
J = U cap I_x or {v in I_x : pi_U(v) in l}, which are listed in advance.  For each candidate and each U, tier 1 is a
handful of ranks of small matrices over GF(3) after applying pi_U.  The formulas below have one-line proofs, using
that M is central and elementary abelian; they are checked against the groups in `cand9.g` on random U (section 3).
* Gamma(c) = ([c^, e_j^])_j in M^r, for c in C_Q(Eb) and generators e_1 .. e_r of Eb modulo Phi(Eb).  Then
  Z(E)/Z = {c in Z(Eb) : pi_U Gamma(c) = 0}, and E is centric iff {c in C_Q(Eb) : pi_U Gamma(c) = 0} <= Eb.
* kappa(w) = (w^)^3 for w in Omega_1(Z(Eb)).  Then Omega_1(Z(E))/Z = W(U) := {w : pi_U Gamma(w) = 0,
  pi_U kappa(w) = 0} (dimension dO, so dim Omega_1(Z(E)) = 2 + dO).
* |E/Phi(E)| = 3^(r + 2 - rkF), where rkF = rank pi_U(Phi(Eh) cap M).
* For a verbal subgroup w: w(E) = w(Eh)U/U.  So w(E) = Z iff w(Eh) <= M and rank pi_U(w(Eh)) = 2, and
  |w(E) cap Omega_1(Z(E))| = |w(Eb) cap W(U)| * 3^(rank pi_U(w(Eh) cap M)).

U-independent verdicts:
* "kst0": some tau centralises E/Phi(E) for every U;
* "V": some verbal subgroup w(Eh) contains N, so w(E) = Z for every U (U + N = M).

The tests, in the order of `tier1()` in `filt9.h` (each verdict is "drop", "cert" or "res"):

| reason | test | justification |
|---|---|---|
| U, V | U-independent drop / certificate | as above |
| rk | r + 2 - rkF < 2 log_3 \|T\| | rank condition (1.2) |
| nc | E not centric | 1.2 |
| kPhi | some tau (one generator per subgroup of order 3 of T with [Eb, tau] <= Phi(Eb)) has pi_U(mu_i) in pi_U(Phi(Eh) cap M) for all i, where [e_i^, tau^] = phi_i mu_i | Burnside (1.2) |
| kO1 | some tau with gam_i in W(U), a TI = 0 and pi_U(a MT) = 0 for all a in W(U) | stability of 1 < Omega_1(Z(E)) < E (1.2) |
| kO1F | some tau with [Eb, tau] <= W(U) Phi(Eb) and [Omega_1(Z(E)), tau] <= Phi(E) | stability of Phi(E) < Omega_1(Z(E)) Phi(E) < E (2.5) |
| kQ, X1F, kQn | Aut(S) a 3-group, and: E normal, T = C_3 and [E, tau, tau] <= Phi(E) (kQ); or E not normal, \|S : N_S(E)\| = 3, T = 3^2 and [N_S(E), t, t] <= Phi(N_S(E)) (X1F); or E not normal, \|S : N_S(E)\| = 3, T = C_3, both conditions, and rank(E) < 4 or Q without a C_9 quotient (kQn) | Lemma QF (2.5) |
| O1Z, Z | dO = 0 (Omega_1(Z(E)) = Z), or Z(E) = Z | (i) |
| (verbal), ^O1Z | w(E) = Z, or w(E) cap Omega_1(Z(E)) = Z | (i) |
| iiiO, iiiZ, iii(verbal) | T non-cyclic and dim Omega_1(Z(E)), or log_3 \|Z(E)\|, or both steps of 1 < w(E) cap Omega_1(Z(E)) < Omega_1(Z(E)), at most safe(T) | (iii') |
| Mov1 | E normal and Omega_1(Z(E)) <= Z(S) | (ii) |
| GCo | E normal, T = 3^2, 3^3 or 3^{1+2}_+, and 4, 13 or 8 does not divide ord3p = \|Aut(S)\|_{3'} (drop) | 2.3 |
| GCnc, GC3, GC3t | E normal, Aut(S) a 3-group, T abelian: see Lemma GC | 2.1 |
| X2c, X2d, X2e, X2n | T = C_3 and tau a transvection on Omega_1(Z(E)), with centre not in Z (X2c); or E normal and Stab_{G_M}(U) of determinant 1 on Z (X2d); or E normal and no element of the image A_Z of Stab_{G_M}(U) on Z is a reflection with (-1)-eigenline <c> (X2e, contains X2d); or E not normal, \|S:N_S(E)\| = 3 and Stab_{G_M}(U) of determinant 1 on Z (X2n) | 2.4 |
| X2m | E normal, tau trivial on Omega_1(Z(E))/Z but not on Omega_1(Z(E)), and for some verbal w: [Omega_1(Z(E)), tau] <= w(E) and [w(E) cap Omega_1(Z(E)), tau] = 1 | (ii), 2.4 |
| X1i, X1ia, X1ib | T = 3^2 and some line invariant takes a value on an odd number of lines; for E not normal also rank(E) < 6 (X1ia), or 13 and 8 do not divide ord3p (X1ib) | 2.2 |
| A5 | T = 3^2, \|E\| = 3^5 and rank(E) = 4 | Aut(E) has no element of order 5 (2.6) |
| GLT | T = 3^2, 4 <= rank(E) <= 6, and the signature of T on E/Phi(E) is not that of an admissible T0 of the GL_n(3) tables | Out_F(E) <= GL(E/Phi(E)) (2.6) |

Everything else is "res" (residual) and goes to the full test.

The tau in kPhi and kO1 are fixed representatives.  The condition of kO1 depends on the representative of tau E,
since [x, tau e] = [x, e][x, tau]^e.  So the test may miss a drop, but every drop it makes is sound.

### 2.1 Lemma GC (E normal in S, Aut(S) a 3-group)

Let E be normal in S and F-essential, with Aut(S) a 3-group.  Then Aut_F(S) = Inn(S), because Inn(S) is a Sylow
3-subgroup of Aut_F(S) (fact (A0) of `../r4c3_big/notes.md`).  Hence N_{Aut_F(E)}(Aut_S(E)) = Aut_S(E): such an
element extends to S by receptivity, since N_phi = S.  Write G = Out_F(E) and T = Out_S(E); then N_G(T) = T.

* **GCnc (T abelian, not cyclic): E is not essential.**  By Burnside's transfer theorem G = K T with K = O_{3'}(G).
  Let H be strongly 3-embedded with T <= H.  For t in T^#, C_K(t) <= N_G(<t>) <= H.  T is non-cyclic abelian, so
  K = <C_K(t) : t in T^#>, which gives K <= H and H = G.  This is a contradiction.
* **GC3, GC3t (T = C_3): Aut_F(E) centralizes Z if dim Omega_1(Z(E)) <= 3 (GC3) or (tau - 1)^2 = 0 on
  Omega_1(Z(E)) (GC3t).**  Let W = Omega_1(Z(E)), on which G acts.  Let Gbar = Kbar Tbar be the image of G = K T in
  GL(W).  By (A1) of `../r4c3_big/notes.md` (Frattini), N_Gbar(Tbar) = Tbar, so C_Kbar(Tbar) = 1.  If Kbar <> 1,
  then Kbar Tbar is a Frobenius group with complement Tbar = C_3.  Then W_1 = [W, Kbar] is a free GF(3)Tbar-module:
  Tbar permutes the homogeneous components of W_1|Kbar freely, because C_{W_1}(Kbar) = 0 and Tbar acts freely on
  the non-trivial irreducible characters of Kbar.  So tau has Jordan blocks of size 3 on W_1 <> 0, which contradicts
  (tau - 1)^2 = 0.  It also gives dim C_W(Tbar) <= dim W - 2, while C_W(Tbar) >= Z has dimension >= 2; this
  contradicts dim W <= 3.  So Kbar = 1, G acts on W as Tbar, and Tbar centralizes Z.
* The same argument works for any cyclic T whenever tau acts on W with order at most 3, i.e. when dim W <= 3 or
  (tau - 1)^2 = 0.  The C code does not use this for |T| >= 9.
* **No certificate for cyclic T of order >= 9 from dim W < |T|.**  An earlier version ("GCc") certified E when
  T = C_{3^k}, k >= 2, and dim Omega_1(Z(E)) < 3^k.  That is not proved.  For example, take Kbar = 2^2 with C_9
  acting through C_3, and W the sum of the 3-dimensional monomial module and a 4-dimensional Jordan block.  Then
  dim W = 7 < 9, N(Tbar) = Tbar, and Z = C_W(Tbar) is moved by Kbar.  Hall-Higman (p = 3 is a Fermat prime) does not
  give |T| either.  GCc never fired on 2187#6577 and #9131, and it was removed on 8 December from both `cand9.g` and
  `filt9.h`.

Aut(S) is a 3-group iff Stab_{Aut(Q)}(U) is, because Aut(S) -> Stab_{Aut(Q)}(U) is onto with a 3-group kernel.
`cand9.g` computes Stab_{G_M}(U), where G_M is the image of Aut(Q) in GL(M).  So "Aut(S) a 3-group" needs two things:
* the kernel of Aut(Q) -> G_M is a 3-group (KER3: the 3'-parts of |Aut(Q)| and |G_M| agree);
* |Stab_{G_M}(U)| is a power of 3.  Odd order is not enough when |G_M| has prime divisors other than 2 and 3.

The prototype used "odd" until 8 December.  For 6577 and 9131 this makes no difference: |G_M| = 2^2 3^5 and
2^5 3^5, and |Aut(Q)| = 2^2 3^13 and 2^5 3^12.  In production, aut3 comes from the stabilizer orders of the orbit
ladder, together with KER3 for the parent.

### 2.2 Lemma X1i (T = 3^2, line invariants)

Let E be essential and fully normalized with T = N_S(E)/E = 3^2.  By Lemma X1 there is a 2-element alpha~ in
Aut(N_S(E)) that normalizes E and Z and acts on T with order 4.  An element of order 4 of GL_2(3) has square -1 and
no eigenvalue in GF(3).  So alpha~ permutes the 4 lines (subgroups of order 3) of T as a fixed-point-free involution.

A line invariant is a number c(l) attached to each line l = <tE> that does not depend on the representative t and
satisfies c(alpha~(l)) = c(l) for every automorphism of N_S(E) normalizing E and Z.  Lines with the same value are
then permuted by alpha~ in pairs.  So if some vector of invariants occurs on an odd number of lines, E is not
essential (in case (a)).

Invariants used (with A a characteristic section of E, or of Eb = E/Z, on which E acts trivially):
* **U-independent (inv0):** dim C_A(t) for A = Eb/Phi(Eb), Omega_1(Z(Eb)), Z(Eb), Eb/Eb', Eb'/[Eb', Eb],
  Z_2(Eb)/Z(Eb).  These are characteristic sections of Eb, and alpha~ induces an automorphism of Eb because it
  normalizes Z.
* **U-dependent:**
  * cF = dim C_{E/Phi(E)}(t) = 2 - rkF + s - rhoF, with rhoF = rank pi_U(F + NF) - rkF;
  * cO = dim C_{Omega_1(Z(E))}(t) = 2 + dim J - rhoO, with J = W(U) cap ker TI and rhoO = rank pi_U(J MT);
  * cZ = log_3 |C_{Z(E)}(t)| = 2 + zd0 + l - rhoZ, with Lambda the left kernel of pi_U(GY), l = dim Lambda and
    rhoZ = rank pi_U(DL + Lambda NY);
  * rhoF, rhoO, rhoZ themselves.  rho is dim([A, t] cap (image of Z)).  [A, t] depends only on the line, because
    t + 1 is invertible on A (t^3 is in E and acts trivially).  alpha~ preserves the image of Z.

C_E(t) and [E, t] are not invariants: they depend on the representative of tE.

X1i (E normal in S): E is fully normalized, so only case (a) arises, and the invariants decide.  X1ia (E not normal):
case (a) by the invariants, case (b) by the rank exclusion of Lemma NN (rank(E) = r + 2 - rkF < 6).  If the
U-independent invariants already have an odd class, the flag x1u is set in the data.

**X1ib** (E not normal, rank(E) >= 6, 8 December): case (a) by the invariants, case (b) by ord3p.
* In case (b), Lemma NN gives |Out_S(R)| >= 3 |T| = 27.  So R is elementary abelian of order 3^6 and normal in S,
  with |Out_S(R)| = 27 and O^{3'}(Out_F(R)) = SL_2(27) (Out_S(R) = 3^3) or SU_3(3) (Out_S(R) = 3^{1+2}_+)
  (README, "Out_S(E) of order 27").  Then E is elementary abelian of order 3^6 with |S : N_S(E)| = 3.
* The Borel subgroups 3^3:26 of SL_2(27) and 3^{1+2}:8 of SU_3(3) contain an element acting on the Sylow 3-subgroup
  with order 13 or 8.  As in GCo (2.3), the Frattini argument and receptivity (N_alpha = S) turn it into an
  automorphism of S acting on S/R with order 13 or 8.
* So 13 or 8 divides ord3p.  If neither does, case (b) is impossible, and E is dropped.

On 2187#5878 X1ib reduced the residual U from 2 778 to 2 379 of 30 927 (831 candidate verdicts).

### 2.3 Lemma GCo (E normal, T = 3^2, 3^3 or 3^{1+2}_+)

Let E be normal in S and F-essential, with T = Out_S(E) of type 3^2, 3^3 or 3^{1+2}_+.  By the classification of the
groups with a strongly 3-embedded subgroup, K := F*(Out_F(E)/O_{3'}(Out_F(E))) is A_6, L_3(4) or M_11 (T = 3^2),
L_2(27) (T = 3^3) or U_3(3) (T = 3^{1+2}_+).  (3^{1+2}_- would need L_2(8), which has no faithful module of dimension
<= 6 over GF(3), see `scripts/gl6_27_tables.g`.)  N_K(T) contains an element acting on T with order 4 (3^2:4,
3^2:Q_8, 3^2:SD_16), 13 (3^3:13) or 8 (3^{1+2}:8).  T is a Sylow 3-subgroup of O_{3'}(Out_F(E)) T, so the Frattini
argument lifts this element to some x in N_{Out_F(E)}(T) with the same action on T.  An automorphism of E in the class
x normalizes Aut_S(E), so it extends to S (receptivity, N_phi = S), and the extension acts on S/E = T with order 4,
13 or 8.  So this number divides |Aut(S)|, and hence ord3p = |Aut(S)|_{3'}.  If it does not, E is not essential
("GCo", a drop).

ord3p comes from the ladder: |Aut(S)|_{3'} = |Stab_{Aut(Q)}(U)|_{3'} = K3P |Stab_{G_M}(U)|_{3'}.  Here K3P is the
3'-part of the kernel of Aut(Q) -> G_M (node file header), and |Stab_{G_M}(U)| = |H| / (orbit size mod T * 3^dim T)
at the top level of the ladder.  K3P = 1 for all 306 parents.  `cand9.g` compares ord3p with |Aut(S)| from autpgrp
whenever GCo fires or Aut(S) is not a 3-group.

On 2187#6577, GCo together with the de-duplication of repeated candidates in `enum9` (the same candidate reached from
several x or lines is tested once per U) reduced the residual U from 4 542 to 3 327, and the time from 58 to 20 us
per U.  The orbit count was unchanged (682 775, COUNT OK).

### 2.4 Lemma X2 (T = C_3, transvections)

**Lemma X2.**  Let E be F-essential and fully normalized, with T = Out_S(E) of order 3, generated by the image of
t in N_S(E).  Let W be a characteristic subgroup of E with Z <= W <= Omega_1(Z(E)) on which t acts as a transvection:
[W, t] = <c> has order 3.  Assume that every element of Aut_F(N_S(E)) normalizing E maps Z to Z (Claim(n+1) in 1.3).
Then O^{3'}(Aut_F(E)) centralizes Z, and so Aut_F(E) normalizes Z, unless the following holds: c is in Z, and some
2-element zeta of Aut_F(N_S(E)) normalizes E (and Z) and acts on W as an involution z with |[W, z]| = 9, z(c) = -c,
z commuting with the image of Aut_S(E), and det(z on Z) = -1.

*Proof.*  Let A = Aut_F(E), P = Aut_S(E), C = C_A(W), and let Abar <= GL(W) be the image of A, with Tbar = <tbar>
the image of P (of order 3, since tbar is a transvection).  P is a Sylow 3-subgroup of PC, so N_A(PC) = PC N_A(P) by
the Frattini argument, and N_Abar(Tbar) is the image of N_A(P).  Every element of N_A(P) extends to N_S(E)
(receptivity), so it normalizes Z by assumption.

Hbar := O^{3'}(Abar) is generated by the 3-elements of Abar.  These are conjugate to tbar^{+-1}, so they are
transvections.  If Hbar is a 3-group, then it is a normal 3-subgroup of Abar, so Hbar <= Tbar, and Tbar centralizes
Z because Z <= Z(S).  Suppose that Hbar is not a 3-group.
* O_3(Hbar) = 1.  A non-trivial normal 3-subgroup would be a whole Sylow subgroup of Hbar, would contain all
  3-elements, and would then equal Hbar.
* The rank of a block triangular matrix is at least the sum of the ranks of its diagonal blocks.  So each conjugate of
  tbar acts non-trivially on at most one Hbar-composition factor of W, and there as a transvection.
* The kernel of Hbar on the sum of the composition factors is a normal 3-subgroup, hence trivial.  So Hbar embeds in
  the product of its images on the factors.
* Two conjugates of tbar acting on different factors would generate 3^2.  So exactly one factor V_1 carries a
  non-trivial action, and Hbar is isomorphic to an irreducible subgroup of GL(V_1) generated by transvections, with
  Sylow 3-subgroups of order 3.
* By McLaughlin's theorem (irreducible groups generated by transvections over a field of odd characteristic are SL
  or Sp over a subfield), Hbar = SL_2(3) and dim V_1 = 2.
* Let z be the central involution of Hbar.  It is the only involution of a normal subgroup, so it is central in
  Abar.  By coprime action W = [W, z] + C_W(z) with [W, z] = V_1.  tbar acts non-trivially on [W, z], so trivially on
  C_W(z), and the same holds for its Abar-conjugates.  Hence Hbar acts trivially on C_W(z), and
  C_W(tbar) = <c> + C_W(Hbar) with c in [W, z].

z lies in N_Abar(Tbar), so it is the image of some zeta in N_A(P).  A power of zeta is a 2-element with the same
image, and it normalizes Z.  So Z = (Z cap [W, z]) + (Z cap C_W(z)), and Z cap [W, z] <= C_{[W,z]}(tbar) = <c>
because Z <= C_W(tbar).  If c is not in Z, then Z <= C_W(Hbar).  If c is in Z, then z acts on Z as diag(-1, 1).  The
extension of zeta to N_S(E) (a suitable power of it is a 2-element restricting to zeta) is then as in the exception.
Outside the exception, H := O^{3'}(A) centralizes Z, and A = H N_A(P) normalizes Z.  []

The conditions of the exception are invariant under conjugation in Stab_{Aut(N_S(E))}(E, Z), which normalizes the
image of Aut_S(E) and hence <c>.  So `r3zlib.g` (X2a) may test the elements of one Sylow 2-subgroup.

**Tier-1 forms** (W = Omega_1(Z(E)); with J = W(U) cap ker(tau - 1) and rO = rank pi_U([J, tau]), as for cO in 2.2,
the rank of tau - 1 on W is dO - dim J + rO, and on W/Z it is dO - dim J):
* **X2c**: rank 1 on W and 1 on W/Z, so c is not in Z.  This needs nothing else.
* **X2d** (E normal, c in Z): zeta lies in Aut_F(S) <= Aut(S) and acts on Z with determinant -1.  Automorphisms of S
  that are trivial on S/Z are trivial on Z <= Phi(S), so zeta acts on Z = M/U as its image in Stab_{G_M}(U) does.
  If every element of Stab_{G_M}(U) has determinant 1 on M/U ("detok"), the exception is impossible.
  * `ladder9.g` writes chi(h) = det(h on N/(N cap U)) for the generators of each node stabiliser H.  This is the same
    for all U of the node, and it is a homomorphism on H.
  * `enum9` follows the parity of chi along its breadth-first search.  A non-tree edge with parity -1 is a Schreier
    generator with chi = -1.  The Schreier generators generate Stab_H(U) T, and translations have chi = 1.
* **X2e** (E normal, c in Z; contains X2d).  As in X2d, zeta acts on Z = M/U as its image in Stab_{G_M}(U) does.
  Let A_Z <= GL_2(3) be the image of Stab_{G_M}(U) on Z, acting on row vectors z = vP by z -> z A_g, where
  g P = P A_g.  The image A of zeta has det A = -1 and c A = -c.  An element of GL_2(3) of determinant -1 has the
  two eigenvalues 1 and -1, so A is diagonalisable with (-1)-eigenline <c>: A is a reflection with (-1)-eigenline
  <c>.  So if A_Z contains no such reflection, the exception is impossible and X2 certifies E.  X2d is the case
  where A_Z has no element of determinant -1.
  * `ladder9.g` writes, for each generator line h of a node, the matrix A_h = ((h^-1 P_nd)_piv)^-1 (token "a",
    4 digits per line), where P_nd is the node's matrix and piv its two pivot rows, both in the nucleus part.
    Since h fixes N and every P_U of the node agrees with P_nd on N, A_h is the same for all U of the node.
    It also writes the mask rH of the lines of Z that are (-1)-eigenlines of reflections in the image of H
    (token "r").  Checks: h -> A_h is a homomorphism (random words), det A_h = chi(h), and the generators of the
    kernel K of the linear action on the top fibre have A_h = +-1.
  * `enum9` follows A along its breadth-first search.  A tree edge x -> y = x h_j gives A_w(y) = A_w(x) A_j.  A
    non-tree edge gives the Schreier generator A_w(x) A_j A_w(y)^-1.  The Schreier generators generate
    Stab_H(U) K.  Let K_0 be the kernel of K on the top fibre.  Then A(K) <= {+-1} and K/K_0 is a 3-group, so
    A(K) = A(K_0).  Since K_0 <= Stab_H(U), A_Z is the group generated by the A of the Schreier generators
    (`enum9` also adds A(K)).  `enum9` closes this subgroup of GL_2(3) and passes the mask of reflection lines
    to tier 1.  Nodes with no top fibre use rH.  `enum9` also checks that "det 1 on A_Z" agrees with the parity
    test of X2d.
  * Tier 1 (`filt9.h`): for E normal with c in Z, c is the non-zero vector among pi_U(J YM).  E is certified if
    the mask has no bit for the line <c>.
* **X2m** (E normal, tau trivial on W/Z but not on W, i.e. dO = dim J and rO > 0).  Then [W, tau] = pi_U(J YM) is a
  non-trivial subgroup of Z.  E centralizes W and S = E<tau>, so [W, S] = [W, tau] and C_W(S) = C_W(tau).  For a
  verbal subgroup w(E) (the words of the "(verbal)" tests) let V = w(E) cap W, a characteristic subgroup of E.  If
  [W, tau] <= V and [V, tau] = 1, then 1 < V < W is a Mov chain: [V, S] = 1, [W, S] <= V and Z <= W.  So
  certificate (ii) applies.  The tier-1 form has two parts:
  * [W, tau] <= V iff [W, tau] <= w(E) cap Z = pi_U(w(Eh) cap M), a rank test on pi_U(J YM) together with
    pi_U(w(Eh) cap M).
  * V maps onto I = w(Eb) cap W(U) in Eb = E/Z, since Z <= W: if x in w(E) has image in W/Z, then x is in W.  The
    map v -> [v, tau] from W to Z is a homomorphism (W is abelian and [W, tau] is central), and it is trivial on Z.
    So [V, tau] is the image of I, which is pi_U(I YM).  Hence [V, tau] = 1 iff pi_U(I YM) = 0.
  * `filt9.h` tries the verbal subgroups in order and certifies at the first that works ("X2m", with the word).
    `cand9.g` checks each such chain in S (V = w(E) cap Omega_1(Z(E)), [W, S] <= V, [V, S] = 1).
* **X2n** (E not normal, |S : N_S(E)| = 3, detok).  N := N_S(E) is normal of index 3 in S.  Every element of
  Aut_F(N) has determinant 1 on Z, so no zeta as in the exception exists:
  * Let alpha be in Aut_F(N).  By the Alperin-Goldschmidt theorem, alpha is a composite of restrictions of
    phi_j in Aut_F(R_j) along N = P_0, P_1, ..., P_k = N.  Here R_j is S or a fully normalized essential subgroup,
    and P_{j-1} <= R_j.  Every P_j has index 3 in S, so R_j <> S forces R_j = P_{j-1}, a maximal subgroup of S.
  * Every P_j has order |N| > |E| and contains Z.  So each phi_j maps Z to Z (Claim(n+1)), and det(alpha on Z) is
    the product of the det(phi_j on Z).
  * phi_j in Aut_F(S) <= Aut(S): determinant 1 by detok.
  * phi_j in Aut_F(P), P maximal and essential: Aut_F(P) = O^{3'}(Aut_F(P)) N_{Aut_F(P)}(Aut_S(P)) (Frattini).
    The determinant on Z is a homomorphism to {+-1}, so it is 1 on O^{3'}(Aut_F(P)).  An element of
    N_{Aut_F(P)}(Aut_S(P)) extends to N_S(P) = S by receptivity, so it has determinant 1 by detok.
  * Until 8 December X2n required Aut(S) to be a 3-group, so that Aut_F(S) = Inn(S).  That implies detok.
* For E not normal, X2c and X2n cover case (a) of Lemma NN.  Case (b) is excluded in two ways:
  * if rank(E) < 4, since |Out_S(R)| >= 9;
  * or, for |S : N_S(E)| = 3, where R is normal with |S/R| = 9.  S/R = 3^2 is excluded by GCo when 4 does not divide
    ord3p; until 8 December this used GCnc and needed Aut(S) to be a 3-group.  S/R = C_9 needs a cyclic quotient of
    order 9 of S/Z = Q.  This is excluded when exp(Q/Q') = 3 (data field E9).

### 2.5 Lemma kO1F (a two-step chain) and the quadratic lemmas kQ, X1F, kQn

**kO1F.**  Let Y = Omega_1(Z(E)) Phi(E).  Suppose some tau in N_S(E) \ E has [E, tau] <= Y and
[Omega_1(Z(E)), tau] <= Phi(E).  Then c_tau acts trivially on E/Y and on Y/Phi(E).  This is the stability condition
of 1.2 for the characteristic chain Phi(E) < Y < E.  (The automorphisms that act trivially on both factors act on
E/Phi(E) as unipotent matrices, so by Burnside they form a 3-group, and this 3-group is normal in Aut(E).)  So E is
dropped.
* Tier-1 form.  Z <= Y, so [E, tau] <= Y iff [Eb, tau] <= W(U) Phi(Eb).  For w in W(U) with lift w^, write
  [w^, tau^] = phi mu with phi in Phi(Eh) and mu in M.  Then [w, tau] lies in Phi(E) iff its image in Eb/Phi(Eb) is 0
  and pi_U(mu) lies in pi_U(Phi(Eh) cap M).  On the w with image 0, the map w -> mu is linear modulo
  Phi(Eh) cap M.
* `cand9.g` writes data for each fixed tau (one per subgroup of order 3 of T) with
  [Eb, tau] <= Omega_1(Z(Eb)) Phi(Eb): the images G_i of the [e_i, tau] and TF of the [w_a, tau] in Eb/Phi(Eb), and
  the M-parts YF on ker TF.
* `filt9.h` drops E if, for one such tau, three things hold: every G_i lies in the span of the image of W(U);
  a TF = 0; and pi_U(a YF) lies in pi_U(Phi(Eh) cap M) for all a in W(U).
* As in kO1, the tau are fixed representatives, so the test can miss a drop; every drop it makes is sound.
* kO1F needs no assumption on Aut(S).  On 2187#6490 it removes all 135 U that X2e and X2m left over (candidate 55,
  section 3).  On 2187#6054 it removes the 216 U whose only candidates are non-normal ones of the same kind, which
  leaves 27.

**The quadratic lemma.**  The tests kQ, X1F and kQn assume that Aut(S) is a 3-group (aut3, ord3p = 1).  Then
Aut_F(S) = Inn(S) for every saturated F on S (fact (A0) of `../r4c3_big/notes.md`).

> **Lemma QF.**  Let Aut(S) be a 3-group, let P be a maximal subgroup of S and let t be in S \ P.  If
> [P, t, t] <= Phi(P), then P is not essential in any saturated fusion system on S.

*Proof.*  Suppose P is F-essential.  P is normal in S, so it is fully normalized.  Let G = Out_F(P) and
T = Out_S(P) = <t>, which has order 3 and is a Sylow 3-subgroup of G.
1. N_G(T) = T.  An element of N_{Aut_F(P)}(Aut_S(P)) extends to N_S(P) = S by receptivity.  So it is the
   restriction of an element of Aut_F(S) = Inn(S), and it lies in Aut_S(P).
2. By Burnside's transfer theorem, G = K T with K = O_{3'}(G), and C_K(T) <= K cap N_G(T) = 1.  Also K <> 1:
   otherwise G = T, and O_3(G) = G <> 1 contradicts that G has a strongly 3-embedded subgroup.
3. Let A = X/Y be a section of P with X and Y characteristic in P, A elementary abelian and [X, P] <= Y.  Then G
   acts on A.  Let Kbar and tbar be the images of K and t in GL(A).  By coprime action, C_Kbar(tbar) is the image of
   C_K(T) = 1.  So if Kbar <> 1, then tbar acts on Kbar without fixed points, and Kbar<tbar> is a Frobenius group
   with complement of order 3.
   * In that case [A, Kbar] is a free GF(3)<tbar>-module.  Over the algebraic closure, [A, Kbar] is the sum of the
     homogeneous components of the non-trivial irreducible characters of Kbar, and tbar permutes these characters
     without fixed points.  (By Brauer's permutation lemma tbar fixes as many characters as classes.  By
     Glauberman's lemma a tbar-invariant class contains a tbar-fixed element, so only the class of 1 is fixed.)
   * So all Jordan blocks of tbar on [A, Kbar] have size 3.  In particular, if (tbar - 1)^2 = 0 on A, then
     [A, Kbar] = 0, so Kbar = 1.
4. Take the lower exponent-3 central series P > Phi(P) > P_2(P) > 1.  It ends there because P_3(P) <= P_3(S) = 1.
   * P_2(P) <= P_2(S) = Z is central, so t acts trivially on it.
   * [Phi(P), t, t] <= [Phi(S), S, S] <= [Z, S] = 1.
   * (t - 1)^2 = 0 on P/Phi(P) by assumption.
   * The preimage of K in Aut_F(P) has a complement Kt to Inn(P) (Schur-Zassenhaus).  Kt induces the same maps as
     K on the factors.  By step 3, Kt acts trivially on every factor, so Kt = 1 by coprime action.  This
     contradicts step 2.  []

So only the factor P/Phi(P) needs a test, because S has 3-class 3.

Tier-1 form.
* Q = S/Z has 3-class 2, so [x, y, w] lies in Z for all x, y, w in S.  Hence x -> [x, t, t] is a homomorphism from P
  to Z, and Phi(P) and Z lie in its kernel.
* So [P, t, t] <= Phi(P) iff [p_i, t, t] lies in Phi(P) cap Z = pi_U(Phi(Ph) cap M) for generators p_i of
  Pb/Phi(Pb).
* The commutators [p_i^, t^, t^] are computed in Q* and lie in M.  They do not depend on U.  Modulo Phi(P), they do
  not depend on the choice of t in tP either: [x, ty, ty] = [x, t, t] mod Phi(P) for x, y in P, because Phi(P) is
  normal in S and [x, t] lies in P.

The tests:
* **kQ** (E normal with T = C_3, so E is maximal in S).  This is Lemma QF with P = E and t = tau.  `cand9.g` writes
  the vectors QM_i = [e_i^, tau^, tau^] in M.  Tier 1 drops E if rank pi_U(Phi(Eh) cap M, QM) = rkF.
* **X1F** (type B: E not normal, |S : N_S(E)| = 3, T = 3^2).  Let N = N_S(E), a maximal subgroup of S, and let t be
  in S \ N.  E is dropped if [N, t, t] <= Phi(N).
  * Case (a) of Lemma NN: E is F-essential and fully normalized.  By Lemma X1, some 2-element alpha~ of Aut_F(N)
    normalizes E and acts on N/E with order 4.
  * If N were not F-essential, then Aut_F(N) = Aut_S(N).  To see this, apply the Alperin-Goldschmidt theorem to
    an element of Aut_F(N).  Every P_j in the decomposition has order |N|, so every R_j is S.  The phi_j then lie
    in Aut_F(S) = Inn(S), which normalizes N.
  * But Aut_S(N) is a 3-group, and alpha~ is not.  So N is F-essential, which contradicts Lemma QF.
  * Case (b) is excluded by X1ib, since ord3p = 1: no automorphism of S has order 13 or 8.
  * Since [N, t, t] <= gamma_3(S) <= Z, the condition holds automatically when Z <= Phi(N).
  * `cand9.g` writes, for E not normal with |S : N_S(E)| = 3, the vectors NQ_i = [n_i^, t^, t^] for generators n_i of
    Nb/Phi(Nb), and a basis NF of Phi(Nh) cap M.  Tier 1 drops E if rank pi_U(NF, NQ) = rank pi_U(NF).
* **kQn** (E not normal, T = C_3, |S : N_S(E)| = 3).  E is dropped if three things hold: [E, tau, tau] <= Phi(E) for
  tau in N \ E (the test of kQ); [N, t, t] <= Phi(N) (the test of X1F); and case (b) is excluded.
  * Case (a).  Let G = Out_F(E) and T = Out_S(E).  If N_G(T) = T, then steps 2 to 4 of the proof of Lemma QF apply
    to E.  (T is Sylow in G; tau is quadratic on E/Phi(E) by the first condition, and on the other factors as
    always.)  So E is not essential.
  * Otherwise N_G(T) = T H with H a non-trivial 3'-group.  Take an element of N_{Aut_F(E)}(Aut_S(E)) of order prime
    to 3 that maps to a non-trivial element of H.  It extends to N by receptivity, so Aut_F(N) is not a 3-group.
    As in X1F, N is then F-essential, which contradicts Lemma QF.
  * Case (b): R is normal in S with |S : R| = 9, and |R/Phi(R)| >= 81.  So case (b) is impossible when
    rank(E) < 4.  Otherwise S/R = 3^2 is excluded by GCo (ord3p = 1).  S/R = C_9 is excluded when Q has no cyclic
    quotient of order 9 (data field E9, as for X2n).
* `cand9.g` checks every kQ, X1F and kQn drop in S.  For E (kQ) or N_S(E) (X1F, kQn) it checks that
  [x, t, t] lies in the Frattini subgroup for all generators x.  For X1F and kQn it also checks that
  |S : N_S(E)| = 3 and that t does not lie in N_S(E).

On the six parents of the trial (one U per orbit), the residual U after X2m, then after kO1F and the quadratic
tests (`qfbuild`, 8 December), were:

| parent | after X2m | after kO1F, kQ, X1F, kQn | what is left |
|---|---:|---:|---|
| 2187#6475 | 464 | 91 | all with ord3p > 1 |
| 2187#6462 | 234 | 87 | all with ord3p > 1 |
| 2187#6490 | 135 | 0 | |
| 2187#6054 | 243 | 27 | NT9a, ord3p = 4, detok |
| 2187#6013 | 84 | 84 | NT3c and NT9a, ord3p > 1 |
| 2187#6014 | 107 | 107 | NT3c and NT9a, ord3p > 1 |

The residual types use the notation N/n (E normal or not), T (order of T), c/a (cyclic or abelian), |E|.  So NT3c is
a normal maximal E with T = C_3, NT9a a normal E of order 3^7 with T = 3^2, and so on.

What is left has ord3p > 1, and Lemma QF needs Aut(S) to be a 3-group.  A weaker hypothesis would be enough: the
stabiliser of P in Aut(S) is a 3-group.  A test of this weaker form (`tier2.g`, computed from the image of
Stab_{Aut(Q)}(U) on Q/Phi(Q)) removed none of the 91 U of 6475: an involution normalizes P in every case.  The
analogous refinement of GCo removed none of the 27 U of 6054.  It asked for an element of the stabiliser of E that
acts on S/E with order 4 or 8, and every one of the 27 U has one.

### 2.6 Lemmas A5 and GLT (T = 3^2)

Let E be essential with T = Out_S(E) elementary abelian of order 9.  Then Out_F(E) has a strongly 3-embedded
subgroup and Sylow 3-subgroup T.  By the classification of such groups (the list behind GCo),
O^{3'}(Out_F(E)/O_{3'}(Out_F(E))) is L_2(9) = A_6, L_3(4) or M_11.  The orders of all three are divisible by 5, so
5 divides |Aut(E)|.

**A5.**  If |E| = 3^5 and rank(E) = 4, then Aut(E) has no element of order 5, so E is not essential.
* Proof.  Phi(E) has order 3.
  * If E is abelian, then E = C_9 x 3^3.  The characteristic series mho_1(E) < Omega_1(E) < E has factors of orders
    3, 27 and 3.
  * If E is not abelian, then E' = Phi(E) has order 3 and is central.  The commutator form on E/Z(E) is
    non-degenerate, so |E : Z(E)| is a square.  Z is central in S and lies in E, so |Z(E)| >= 9.  Hence
    |E : Z(E)| = 9, and the series Z(E) < E has factors of orders 27 and 9.
  * No group of order at most 27 has an automorphism of order 5: |GL_3(3)| = 2^5 3^3 13, |Aut(C_9 x C_3)| = 108,
    |Aut(C_27)| = 18, |GL_2(3)| = 48.  An automorphism of order 5 therefore acts trivially on every factor of the
    series, and a 3'-automorphism that does so is trivial.
* Tier-1 form: |E| = 3^(log_3|Q| - lq + 2) and rank(E) = r + 2 - rkF (section 2).

**GLT.**  Suppose rank(E) = n with 4 <= n <= 6, and let V = E/Phi(E).
* Out_F(E) acts faithfully on V.  The kernel of Aut(E) -> GL(V) is a normal 3-subgroup of Aut(E) (Burnside), so
  its intersection with Out_F(E) lies in O_3(Out_F(E)) = 1, since E is radical.
* So the image of Out_F(E) is a subgroup H of GL_n(3) with |H|_3 = 9, Sylow 3-subgroup the image of T, and a
  strongly 3-embedded subgroup.
* The GL_n(3) look-up tables of the 3^8 project list, for every GL_n(3)-class of subgroups T0 = 3^2 that occur as
  the Sylow 3-subgroup of such an H, a representative T0 with a non-empty list of candidates H.  The tables are
  `order38/data/gl4_table.g`, `gl5_3x3_table.g` and `gl6_3x3_table.g` (FS38_GLTables); Stage 1a uses the same
  tables for elementary abelian E.
  * n = 4: all subgroups of GL_4(3) with 3-part at most 3^4 (`gltables.g`).  The table has 10 classes of T0 = 3^2,
    and 2 of them are admissible.
  * n = 5 and n = 6: direct construction from the perfect residuum of H (`gl5direct.g`, `gl6direct.g`).  The tables
    list only the admissible T0: 6 for n = 5 and 10 for n = 6.
* E is therefore not essential unless T on V is GL_n(3)-conjugate to an admissible T0.

*The signature.*  `glsig9.g` (GLSig) computes an invariant of a subgroup T = <t_1, t_2> = 3^2 of GL_n(3) under
conjugation.  It does not depend on the choice of generators.  With X = t_1 - 1, Y = t_2 - 1 (row convention
v -> vX) and the augmentation ideal I = (X, Y):
* the global part records the dimensions of C = C_V(T) (the left kernel of [X|Y]), C2 = the left kernel of
  [X^2|XY|Y^2] (that is, of I^2), R1 = VI and R2 = VI^2, and of the intersections C cap R1, C cap R2, C2 cap R1
  and C2 cap R2;
* for each of the four subgroups <g> of order 3 (g = t_1, t_2, t_1 t_2, t_1 t_2^2), with G = g - 1, it records the
  dimensions of ker G, ker G^2, ker G cap R1, ker G cap R2, VG cap C, VG cap C2, VG^2 cap C, ker G cap VG,
  ker G^2 cap R1 and ker G cap C2;
* these ten numbers depend only on <g>, because g^2 - 1 = (g - 1)(g + 1) with g + 1 invertible.  The four line
  codes are sorted.
* The admissible signatures are those of the admissible T0 together with their duals (inverse transposes), so the
  row or column convention of the tables does not matter.  This gives 2 signatures for n = 4, 6 for n = 5 and 10
  for n = 6 (`glsig9.h`, generated by GLSigWrite).
* If the signature of T on V is not in the list, then T is not conjugate to an admissible T0, and E is dropped.  If
  T is not faithful on V, then E is not radical (kPhi drops these first), so every drop is sound.

*Tier-1 form.*  `cand9.g` writes, for the generators t_1, t_2 of T (the pcgs of N_Q(Eb)/Eb, lifted to N_Q(Eb)):
* GA, the matrices of t_k on Eb/Phi(Eb);
* GM, the M-parts mu_(k,i) of e_i^(t_k).  These satisfy sig(e_i)^sig(t_k) = prod_j sig(e_j)^(a_ij) mu_(k,i) modulo
  Phi(Eh), and they are unique modulo Phi(Eh) cap M.

For U with rkF = rank pi_U(Phi(Eh) cap M), the basis of V is the images of e_1, ..., e_r, followed by
Z/pi_U(Phi(Eh) cap M).  The coordinates on the second part are z itself (rkF = 0), f_1 z_0 - f_0 z_1 for the first
non-zero f in pi_U(Phi(Eh) cap M) (rkF = 1), or nothing (rkF = 2).  t_k acts on V by the rows
(a_k[i], the coordinates of pi_U(mu_(k,i))), and as the identity on the image of Z, because Z is central in S.
`filt9.h` computes the same signature in C (glsig) and looks it up in `glsig9.h`.

## 3. Validation

* `cand9.g` (prototype) against the groups.  For random U (or a given list, SMPIN) it builds S, computes the
  candidate list from the definition (checked against the list from P), and compares every quantity the tier-1 tests
  use with a computation in S:
  * centric, Z(E), Omega_1(Z(E)), the verbal subgroups, Mov, (tau - 1)^2 for GC3t;
  * the kPhi and kO1 conditions (KPhiGroup, KO1Group);
  * the six U-dependent line invariants (X1Group);
  * consistency of X1i with the group form X1Harmless (`r3zlib.g`).
  It also compares the final verdict with CandCheck of `r3zlib.g` (a tier-1 drop or certificate must not contradict
  an R3Z verdict).
  * Run f: 6 random U of 6577, 0 mismatches.
  * Run i (with kO1): 8 random U each of 6577 and 9131, 0 mismatches.
  * Run k (kO1, on the residual U of earlier runs): 6 U of 6577 and 12 of 9131, 0 mismatches.
  * Run m (X1i, on the U still residual after kO1, `cand9j_*.smp`): 8 U of 6577 (tier 1 complete on 7), 0
    mismatches; 12 U of 9131 (tier 1 complete on 10), 0 mismatches.  In all, 60 samples and 0 mismatches.
* `filt9 -v` replays the samples of `cand9.g` in C and compares every verdict.  On the samples of runs i and k:
  34 samples, 7 862 verdicts, 0 differences; on those of run m: 20 samples, 5 414 verdicts, 0 differences.  (Replayed
  with the current data, the run-k samples show 94 verdicts "drop X1ia" where the run-k prototype, which had no
  X1i yet, said "res"; run m recomputed those U in GAP with X1i and agrees.)
* Run gco (GCo and the de-duplication in `enum9`, 8 December): 40 U of 6577.  24 were drawn from the U left over by
  `enum9` before GCo, three of each residual type; 16 are U that GCo removed.  Results:
  * tier 1 complete on 21, r3zlib certifies 39, 0 mismatches;
  * ord3p (from the stabiliser of U in G_M) agrees with |Aut(S)| from autpgrp on all 40;
  * `filt9 -v`: 8 324 verdicts, 0 differences.
  * The one U that r3zlib does not certify (sample 20) has non-normal candidates of type 3^2 and rank 5.  Tier 1
    drops them by X1ia, which excludes case (b) of Lemma NN by rank (rank 5 < 6).  r3zlib certifies case (a) by
    X1, but its NNCaseB does not use the rank bound.  So this is not a contradiction.
  * What r3zlib uses on the 19 U that tier 1 leaves over:
    * X2a on W = Omega_1(Z(E)) of order 3^4: 8;
    * "kst" (the stability kernel of the best chain in the characteristic lattice): 4;
    * a two-step Mov chain (Mov2.4): 3;
    * X1 (group form, T = 3^2): 4, three of them with Aut(S) a 3-group.
* `enum9` regression after the X2d changes (old data files without the X2 fields, so X2 is off): 682 775 orbits
  (COUNT OK), the same 3 327 residual U.
* Run x2v (Lemma X2, 8 December): 24 U of 6577 from the U left over by `enum9` before X2, 16 that X2d removes and 8
  that stay residual.
  * Tier 1 complete on the 16, r3zlib certifies all 24, 0 mismatches.
  * ord3p and detok (from the stabiliser of U in G_M) agree with Aut(S) from autpgrp on all 24.
  * The ranks of tau - 1 on Omega_1(Z(E)) and on Omega_1(Z(E))/Z agree with the group in all 798 cases where tier 1
    uses them.
  * On the 8 residual U, r3zlib uses kst (5), X2a (1) and Mov2.4 (2).
  * `filt9 -v`: 5 518 verdicts, 0 differences.
* Run x2w (Lemma X2 on 2187#9131, 8 December): 18 U from the 1-in-1000 test (`smp_x2w_9131.txt`).
  * Tier 1 complete on 17, 0 mismatches; ord3p and detok agree with autpgrp on all 18; 432 X2 rank checks agree.
  * Verdicts include X2n 408, GCo 1 380, VD2 492, Mov1 450, kPhi 456.
  * `filt9 -v`: 4 630 verdicts, 0 differences.
* Runs on 2187#6490 for X2e (8 December): `cand9.g.new` with SMPIN on sample lines written by `enum9 -s 1`, which
  carry the reflection mask of A_Z computed by `enum9`.  GAP recomputes A_Z from Stab_{G_M}(U), and compares its
  reflection lines with those of the image of Aut(S) (autpgrp) on Z.  For every certified centre c, it also checks
  that no automorphism of S acts on Z as a reflection with (-1)-eigenline <c>.
  * Run x2w: the 20 U that only X2e certifies (`smp_x2e3_6490.txt`).  Tier 1 complete on 20 and r3zlib certifies
    20, with 0 mismatches.  873 X2e verdicts.  The reflection lines agree with Aut(S) on all 20.
    `filt9 -v`: 2 362 verdicts, 0 differences.
  * Run x2v: 59 U (`smp_x2e2_6490.txt`), every 93rd of the 3 717 orbits and 20 U that stay residual after X2e.
    Tier 1 complete on 56 and r3zlib certifies 59.  ord3p, detok and the reflection lines agree with Aut(S) on all
    59, and there are 1 062 X2e verdicts.  `filt9 -v`: 7 743 verdicts, 0 differences.
  * Run x2v printed 4 mismatches "refl" between the masks of GAP and `enum9`.  They came from the comparison.  GAP
    rebuilds its own basis P of the annihilator of U, and for these U its P is P_enum9 C with C = [[0,2],[1,0]].
    C maps the lines <(1,0)>, <(0,1)>, <(1,1)>, <(1,2)> to <(0,1)>, <(1,0)>, <(1,2)>, <(1,1)>, and the masks
    differed by exactly this permutation (1 against 2, 13 against 14).  Each program uses one basis for both c and
    the mask.  After the change of basis, the masks agree on all 58 of the 59 U whose mask is known (the other
    has mask 15, unknown), and on the 20 of run x2w.  `cand9.g.new` now compares in the basis of the sample line.
* Runs on 2187#6054 for X2e (8 December), as for 6490:
  * Run x2v: 39 U (`smp_x2e_6054.txt`), every 150th of the 3 690 orbits (25 U) and 14 of the 270 U that only X2e
    certifies.  Tier 1 complete on 36 and r3zlib certifies 38.  ord3p, detok and the reflection lines agree with
    Aut(S) on all 39.  Verdicts include X2e 522, GCo 2 680, Mov1 1 442.  `filt9 -v`: 6 165 verdicts, 0
    differences.  The run printed 7 "refl" mismatches (13 against 14), all from the change of basis above.
  * Run x2vb: samples 21-39 again (`smp_x2e4_6054.txt`) with the corrected comparison: 0 mismatches.  Tier 1
    complete on 17, r3zlib certifies 19.  `filt9 -v`: 2 721 verdicts, 0 differences.
  * After the change of basis the masks of `enum9` and GAP agree on all 39 U.
* Run x2m (Lemma X2m on 2187#6490, 8 December): 15 of the 45 U that only X2m certifies (`smp_x2m_6490.txt`).
  * Tier 1 complete on 15 and r3zlib certifies 15, with 0 mismatches.  567 X2m verdicts.  Each of the 567 chains
    was checked in S.
  * `filt9 -v`: 1 677 verdicts, 0 differences.
* Effect of X2e and X2m on the residual U (`enum9`, one U per orbit):

  | parent | before X2e | after X2e | after X2e and X2m |
  |---|---:|---:|---:|
  | 2187#6490 | 531 | 180 | 135 |
  | 2187#6054 | 513 | 243 | 243 |

  * The 135 of 6490 all have only the non-normal candidate 55 (|E| = 3^7, T = C_3).  Its kst chain
    1 < D2 < D < Phi(E) < Z_2(E) < E is too long for tier 1.  But Phi(E) < Z(E)Phi(E) < E works on the 3 U tested
    (Z(E) = Omega_1(Z(E)) of order 81).  This became the test kO1F (section 2.5), which removes all 135.
  * Of the 243 of 6054, 216 (ord3p = 2) have only non-normal candidates of the same kind as candidate 55 of 6490
    (|E| = 3^7, T = C_3).  The other 27 (ord3p = 4, detok) have only the normal candidates 8 and 22 (|E| = 3^7,
    T = 3^2).  GCo does not apply to these since 4 divides ord3p, and r3zlib does not decide them either (sample 20
    of run x2v).
* Runs for kO1F, X1ib and the quadratic tests (8 December), with the C filter replayed (`filt9 -v`) on the same U:
  * Run kfv (kO1F on 2187#6490): 37 U, 28 of them among the 135 left after X2m.  Tier 1 complete on 37 and r3zlib
    certifies 37, with 0 mismatches.  737 kO1F verdicts, each checked in S.  `filt9 -v`: 4 821 verdicts, 0
    differences.
  * Run x1v (X1ib on 2187#5878): 16 U.  Tier 1 complete on 12 and r3zlib certifies 14, with 0 mismatches.
    `filt9 -v`: 12 598 verdicts and 96 differences, all of the form "C certifies by X2m, GAP does not" (samples 13
    and 16, 42 and 54 verdicts).  The GAP run predates X2m.
  * Run qfv (kQ and X1F on 2187#6475): 20 U with Aut(S) a 3-group.  1 388 kQ and 468 X1F verdicts, each checked in
    S, with 0 mismatches.  `filt9 -v` on the same 20 U: 5 294 verdicts, 0 differences, tier 1 complete on all 20.
    kQn gives no verdict on these U.  More U were still in the GAP reference computation when the tests were
    installed (16:57 UTC).  It finished at 17:11 UTC with all 23 U of the sample file (`cand9qfv_2187_6475.smp`,
    `.out`; recorded on 13 December): the three with Aut(S) not a 3-group (samples 21-23, ord3p = 4, 2, 2) have
    T1 = false, and R3Z fails for sample 21 and holds for 22 and 23.  So tier 1 keeps all three, and there is no
    mismatch.
* Effect of kO1F, kQ, X1F and kQn: see the table at the end of section 2.5.
* Run glt (A5 and GLT, section 2.6, on 2187#6010, 8 December): 40 U drawn from the 1 019 255 residual U of 6010
  (`smp_glt_6010.txt`), with `cand9.g.new` (R3RES, SMPIN).
  * Tier 1 complete on 40 and r3zlib certifies 40, with 0 mismatches.  ord3p and detok agree with Aut(S) on all 40.
  * 1 255 GLT verdicts, each checked in S.  The signature from the data GA, GM equals GLSigOfGens of the action of T
    on E/Phi(E) computed in S.  The table test of Stage 1a (FS38_ModuleConjugator against the admissible T0 of
    FS38_GLTables) finds no admissible class for any of them (0 admissible, 1 255 not admissible), and no
    non-admissible T has a listed signature.
  * A5 gives no verdict on these U, and none in all of 6010: no candidate that reaches the test has |E| = 3^5 and
    rank 4.
  * Also checked in S: 555 kO1F verdicts and 7 410 verdicts of the quadratic tests.
  * `filt9 -v`: 31 502 verdicts, 0 differences.
  * Installed at 19:52 UTC (data format: 28 numbers on the C lines, with ngt).
* Effect on 2187#6010 (`enum9` over the 1 950 121 orbits, COUNT OK): 1 019 255 -> 24 780 residual U.  The old run also
  predates kO1F, kQ and X1F; the new run has GLT 9 462 803, kO1F 1 138 259, kQ 652 166 and X1F 79 705 verdicts.  What
  is left:
  * 12 455 U with only the normal candidates of order 3^8 with T = C_3 (r = 5);
  * 11 950 U with only the normal candidates of order 3^7 with T = 3^2 (r = 5).  Here rank(E) = 7 - rkF.  GLT leaves
    those with rkF = 0 (E elementary abelian of rank 7, beyond the GL_n(3) tables) and those whose signature is
    admissible;
  * 375 U with a normal candidate with |T| = 27 (r = 4), and 84 with both of the first two types.

## 4. Rates

### 4.1 Random U (100 000 random U per parent, `filt9 -R`, after X1i)

| parent | m, n | tier 1 complete | residual candidates per U | time per U |
|---|---|---:|---:|---:|
| 2187#6577 | 11, 4 | 99.970% (was 97.37% before kO1, 97.45% before X1i) | 0.022 | 90 us |
| 2187#9131 | 15, 2 | 99.996% (was 99.58% before kO1, 99.93% before X1i) | 0.001 | 128 us |

Residual candidates:
* 6577: lower candidates with |Eb| = 3^4 (so |E| = 3^6), T = 3^2, E not normal, and Eb of rank 4 (195, 197-199,
  201-203).  (An earlier version said |E| = 3^5: the candidate lists give |Eb|.)
* 9131: lower candidates with T = C_3, E not normal and of order 3^7 (160, 164, 170, 173).

### 4.2 One U per isomorphism class (`enum9` over the orbit ladder)

Random U weight each group by the size of its Aut(Q)-orbit.  Groups with a large automorphism group have small
orbits, and they are the ones the tests leave over more often.  So the residual rate per isomorphism class is higher
than per random U.

| parent | groups (COUNT OK) | residual U after X1i | + GCo, de-dup | + X2 | + X1ib | time per U |
|---|---:|---:|---:|---:|---:|---:|
| 2187#6577 | 682 775 | 4 542 | 3 327 | 2 556 | 2 142 (0.31%) | 18.7 us |
| 2187#5878 | 30 927 | | | 2 778 | 2 379 (7.7%) | 249 us |
| 2187#9131 | 328 132 998 | 1 in 1000 tested: 18 of 328 132 (0.0055%) | | | | 609 us (before de-dup) |

The 2 556 residual U of 6577 before X1ib:
* 2 079 have only normal candidates with T = C_3 and rank 4 (candidates 0-2, 22, 24, 25).  For these c is in Z and
  Stab_{G_M}(U) does not have determinant 1 on Z (ord3p = 2 or 4), so X2c and X2d do not apply.  r3zlib decides
  them by the group form of X2a (the involution must also have |[W, z]| = 9, z(c) = -c and commute with tau), by
  kst, or by Mov2.4.
* 414 have only the non-normal candidate 195 (|E| = 3^6, T = 3^2, E elementary abelian of rank 6), 357 of them with
  Aut(S) a 3-group.  Their line invariants exclude case (a), but the rank does not exclude case (b).  r3zlib decides
  these by X1 in group form.  X1ib drops all 414 (ord3p = 1 or 2), which leaves 2 142.
* 36 have both kinds.
* 27 have a normal candidate with T = 3^2 (candidate 26) and ord3p = 4, so GCo does not apply; 9 of them also have
  candidate 195.

## 5. Still to do

Status at 22:25 UTC on 8 December.  The two lane lists hold 303 parents.  248 of them are done: 138 with the
current data format (52 284 residual U), and 110 with the old one (114 036 U, on 19 parents).  The other 55 are not
done yet.  Both lanes are running: the regular lane (`parents9_order.txt`, smallest first) and the big lane
(`parents9_big.txt`, from the big end).

* Parents finished before A5 and GLT were installed (19:52 UTC) and still with residual U: `rerun9g.sh` redoes them.
  * First list: 92 of 96 done, 17 561 -> 13 872 U.
  * Second list: the 10 parents still in the old format (done 23:09 UTC).  2187#6044 was meant to be in it, but its
    line was added after the loop had opened the file, so it is the third list (`rerun9g_list3.txt`, from 23:10 UTC).
  * The 4 parents of `p9` units 1-4 (5867, 5870, 5884, 5885) went through Stage 1a before the new format and are not
    redone.
* The six with dim N = 8 or 9 (24 million groups), through `lev0`:
  * done: 6010 (24 780 U after A5/GLT), 6479, 7128, and 6477 (1 281 U, `p9` unit 61);
  * 6044: COUNT OK, but with the code from before A5/GLT (102 210 U); it is redone as the third `rerun9g` list;
  * 6576: running.
* r3c3 parents of order 3^7 (2187#392-408, |P_2(S)| = 9, rank 3): 2187#398 (322 464 groups) is done.  COUNT OK, 2 510
  U left over (`p9` unit 126), enum9 14.2 s.  The r3c3 Stage 1a units 203-308, which hold only descendants of 398, are
  locked (`work/r3c3/locks/u203` .. `u308`) and are not run.  The other parents of order 3^7 of r3c3 share units with
  other parents (units 202, 309-322) and stay with Stage 1a.
* 2187#9131 (328 132 998 groups, COUNT OK): the full `enum9` run in 8 chunks (`run9131.sh`).  Chunk 8 runs here, and
  helper A runs chunks 1-7 after its r4c3 range.  About 1 000 U are expected.
* 2187#9093 (131 groups): done.  The descendant computation of ANUPQ fails (its subspace table is too large), so it
  went through the ladder with G_M as a permutation group (`ladder9.g`; 86 nodes at level 2, fibre 3^12, mass check
  ok).  `enum9`: COUNT OK, 131 orbits, all complete in tier 1, 0 residual U.
* The residual U to Stage 1a (`setup9.g`, `stage9.g`), shared with the helper sessions.
* If the residual rates need it, tier-1 forms of X2a (needs the Z-components of [W, t] for all U, i.e. M-valued
  tables, or the action of the involution on Q), kst and Mov2.4.  X1ib (Lemma NN case (b) for T = 3^2 and rank 6)
  has been done (2.2).
