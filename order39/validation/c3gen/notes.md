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

**Lemma X2 (T = C_3; `r3zlib.g` only).**  This uses a characteristic W with Z <= W <= Omega_1(Z(E)) on which t acts
as a transvection; see the comment in `r3zlib.g`.  The production filter does not use X2, and its proof is still to
be written up here.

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
| O1Z, Z | dO = 0 (Omega_1(Z(E)) = Z), or Z(E) = Z | (i) |
| (verbal), ^O1Z | w(E) = Z, or w(E) cap Omega_1(Z(E)) = Z | (i) |
| iiiO, iiiZ, iii(verbal) | T non-cyclic and dim Omega_1(Z(E)), or log_3 \|Z(E)\|, or both steps of 1 < w(E) cap Omega_1(Z(E)) < Omega_1(Z(E)), at most safe(T) | (iii') |
| Mov1 | E normal and Omega_1(Z(E)) <= Z(S) | (ii) |
| GCnc, GC3, GC3t | E normal, Aut(S) a 3-group, T abelian: see Lemma GC | 2.1 |
| X1i, X1ia | T = 3^2 and some line invariant takes a value on an odd number of lines | 2.2 |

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

## 4. Rates (100 000 random U per parent, `filt9 -R`, after X1i)

| parent | m, n | tier 1 complete | residual candidates per U | time per U |
|---|---|---:|---:|---:|
| 2187#6577 | 11, 4 | 99.970% (was 97.37% before kO1, 97.45% before X1i) | 0.022 | 90 us |
| 2187#9131 | 15, 2 | 99.996% (was 99.58% before kO1, 99.93% before X1i) | 0.001 | 128 us |

Residual candidates:
* 6577: lower candidates with |E| = 3^5, T = 3^2, E not normal and of rank 4 (195, 197-199, 201-203).  Their line
  invariants pair up, so X1i does not apply.
* 9131: lower candidates with T = C_3, E not normal and of order 3^7 (160, 164, 170, 173).

These are about 3 in 10^4 U for 6577 and 4 in 10^5 for 9131.  The residual groups go to the stages.

## 5. Still to do

* Lemma NN case (b) in tier 1 ("X1ib"), for E elementary abelian of order 3^6 and rank 6: a U-independent list of the
  possible V normal in S (V/U elementary abelian with non-abelian quotient), and the aut3 argument for S/V.
* T = C_3, E not normal (the 9131 residuals): the X2-type invariants, or GC3 for E not normal.
* The orbit ladder (task 126), with aut3 from the stabilizers and KER3 per parent; then the production run over the
  306 parents, with the residual groups sent to Stage 1a/1b/2.
* The proof of Lemma X2 in this file.
