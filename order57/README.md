# Saturated fusion systems on groups of order 5^7

The saturated fusion systems F with O_5(F) = 1 and O^5(F) = F on the 34 297
groups of order 5^7 = 78125 (SmallGroups library), computed with the GAP
package FusionSystems (`../gap/pkg/FusionSystems`, version 1.2.1) and the
pipeline of the classification for the order 7^6 (`../order76`, whose
scripts do not depend on the prime): a cheap reduction over all groups
(Stage 1a), tests with the automorphism groups (Stage 1b) and the
enumeration of Parker and Semeraro (Stage 2), with look-up tables for the
automizers of the essential subgroups.

**The computation is running.**  The state is in the next section; the
working notes are in `NOTES.md`.

## State

<!-- progress:begin -->
(not yet written)
<!-- progress:end -->

## Method

Notation: S a group of order 5^7, F a saturated fusion system on S with
O_5(F) = 1 and O^5(F) = F; for an essential subgroup E, T = Out_S(E) =
N_S(E)/E and V = E/Phi(E), on which Out_F(E) acts faithfully.

**Possible essential subgroups.**  T is a Sylow 5-subgroup of a group with a
strongly 5-embedded subgroup, and |V| >= |T|^2.  For |S| = 5^7 this leaves

* T cyclic of order 5.  Then K = O^{5'}(Out_F(E)) = <T^K> is a "t-closure"
  of GL(V) (t a generator of T: t in K = <t^K>, |K|_5 = 5), dim V <= 6.
* T elementary abelian of order 25 (a cyclic group of order 25 would need
  dim V >= 6 and |E| <= 5^5), and then either E is elementary abelian of
  order 5^4 or 5^5, or E is extraspecial of order 5^5 and exponent 5 (see
  (N1) below).

Unlike 7, the prime 5 is a Fermat prime, so Theorem B of Hall and Higman
allows 5-soluble closures in which t acts non-trivially on a normal
2-subgroup (minimal polynomial (X-1)^4), and there are many more closures
than for p = 7: the closures K <> T of GL_n(5) are

| n | Jordan type of t | closures K <> <t> |
|---|------------------|-------------------|
| 2 | (2) | SL_2(5) |
| 3 | (2,1) | SL_2(5) |
| 3 | (3) | A_5 |
| 4 | (2,1,1), (2,2) | SL_2(5) |
| 4 | (3,1) | A_5 |
| 4 | (4) | A_5 (non-split 1/3 and 3/1), SL_2(5) (non-split 2/2), SL_2(5) on L(3), 2^{1+4}_- : 5, 2.A_6, 2^{1+4}_- . A_5, (4 o 2^{1+4}) . A_5, (4 o 2^{1+4}) . A_6 |
| 5 | (2,1,1,1), (2,2,1), (3,2) | SL_2(5) |
| 5 | (3,1,1) | A_5 |
| 5 | (4,1) | the nine closures of the type (4), acting as 4 + 1 |
| 5 | (5) | 11 : 5, 71 : 5, 781 : 5 (four classes under C(t) each), 2^4 : 5, 4^4 : 5, A_5 (on L(4), and 1/3/1), A_6, L_2(11) (two classes), 2^4 : A_5, 4^4 : A_5 |

(`data/gl<n>_c5_table.g`, with generators; `logs/check_tables.txt`).  In
particular N_K(T) = T occurs (the Frobenius groups for the type (5)), but
|N_K(T)| is even for every closure of a type with n <= 4, which is used in
(N3).

**The tables.**

* *t-closures of GL_n(5), n = 2, 3, 4*: `scripts/run_closure_tables.sh`, the
  recursive Aschbacher analysis of `../order38/scripts/cyclic_closures.g` in
  the permutation representation on the non-zero vectors.
* *n = 5*: `scripts/closures5.g`: the matrix method of
  `../order76/scripts/closure_tables_matrix.g` (reducible closures by linear
  algebra), and for the closures inside a subgroup X of moderate order,
  where the scripts of the other orders use the lattice of all subgroups of
  X, a direct enumeration: a closure is a subgroup with 5-part 5 generated
  by conjugates of T, so all closures of X containing T are obtained from T
  by adjoining conjugates of T one at a time (the lemma in the header of
  the script; `FS57_ClosuresContaining`).  The lattice method is not
  practical for p = 5 (the monomial group 4 wr S_5 of GL_5(5) has order
  122880 and a Sylow 2-subgroup of order 2^13; the lattice of GammaL_2(25)
  was not finished after 20 minutes).  The new method reproduces the tables
  for n = 2, 3, 4 computed with the lattice method
  (`logs/gl<n>_c5_matrix_check.log`).
* *T = 5^2 in GL_4(5) and GL_5(5)* (`data/gl<n>_5x5_table.g`,
  `scripts/noncyclic_tables.g`).  The argument of `../order76` for GL_4(7)
  uses that 7 is not a Fermat prime.  For p = 5 the header of the script
  proves: if H <= GL_n(5), n = 4 or 5, has a Sylow 5-subgroup of order 25
  and a strongly 5-embedded subgroup, then its perfect residuum Y is
  SL_2(25) or L_2(25) = Omega_4^-(5), acting as the natural or the
  orthogonal module plus a trivial summand, and Y <= H <= N(Y).  (Hall and
  Higman still give that an element of T which acts non-trivially on
  O_{5'}(Y) has a single Jordan block of size 4, and a group of order 25
  cannot consist of such elements.)  The tables list the 20 + 10 (n = 4)
  and 142 + 71 (n = 5) groups H up to conjugacy under N(T).

**Stage 1a** (`scripts/stage1a.g`: `FS76_Cheap` of `../order76/scripts/reduce.g`
with the additions of `scripts/tests5.g`).  S is rejected if (R1)
|S : Z(S)| <= 25, (R2) no subgroup passes the tests for an essential
subgroup (the candidates are the centralizers C_S(xA/A) of Gautam's
theorem), (R3) a non-trivial characteristic subgroup of S lies in all
candidates.  The additions for the order 5^7, with their proofs in the
header of `tests5.g`:

* (N1) a candidate E which is not elementary abelian with |T| = 25 must be
  extraspecial of order 5^5 and exponent 5, with the image of T in GL(V)
  conjugate to the T of the table of GL_4(5) and Aut(E) irreducible on V of
  order divisible by 7800;
* (N2) the chain test of `reduce.g` (no element of N_S(E) - E centralises
  all factors of a chain of characteristic subgroups of E) with a larger
  family of characteristic subgroups, before Aut(E) is computed.  This does
  not change the result, but four of five subgroups which reached the
  computation of Aut(E) are now rejected before it, and Stage 1a takes 0.8
  seconds per group instead of 1.5;
* (N3) a 5'-element x of N_{Out_F(E)}(T) extends to an automorphism of
  N_S(E), so |Aut(N_S(E))| is divisible by 12 if |T| = 25, and is even if
  |T| = 5 and |N_K(T)| is even for all closures K of the Jordan type of t.

**Stage 1b** (`scripts/stage1b_batch.g`, `FS76_Stage1b` of `../order76`):
Aut(S) is not a 5-group (R0), the proto-essential subgroups (the closure of
the candidates under Aut(S) and the automorphism groups of proto-essential
overgroups, Gautam's Algorithm 3.9), a characteristic subgroup in all of
them (R5), a single class which is normal in S (R3a), and generation by the
proto-essential subgroups and [S, O^5(Aut(S))] (R6).  Stage 1a was run in
two passes: the first pass over all groups started before the tables and
(N1) - (N3) were ready (all versions of the tests are necessary conditions,
so its rejections stand), and `FS76_Stage1b` repeats Stage 1a with the
final tests for the survivors of the first pass.

**Stage 2** (`scripts/stage2.g`, `FS76_Stage2` of `../order76`): the Borel
subgroups (classes of 5'-subgroups of Aut(S)) one at a time, with the
automizer candidates from the tables for elementary abelian P, and from
the closures of Out(P) for the other P with |Out_S(P)| = 5.  These closures
are now always enumerated directly (`scripts/closures_generic.g`: the
closures of Out(P)/O_5(Out(P)) by adjoining conjugates, lifted through
O_5(Out(P)) by the package); the subgroup lattice of Out(P), which the
package used for small Out(P), took 36 seconds for a group of order 240000
which occurs for hundreds of the groups, the closures take one second.
The method of `../order76` (closures generated by t and one conjugate)
assumed a property of the closures which was checked there for GL_n(7);
it is not needed any more (it does hold for all closures of GL_n(5),
n <= 5).

## Verification

* **Smaller orders against the lists of Parker and Semeraro.**  The same
  scripts (`N=<n> sh scripts/run_pipeline.sh`, results in
  `validation/5_<n>`) on the groups of order 5^3, 5^4, 5^5 and 5^6, compared
  by signatures [ |Out_F(S)|, [ |E|, |Out_F(E)| ] ] with the systems stored
  in the repository of Parker (`../order76/validation/ps/All5to{3,4,5}.g`
  and, converted here, `validation/ps/All5to6.g`; `scripts/compare_ps.g`):

  | order | groups with systems | systems | reference | signatures |
  |-------|---------------------|---------|-----------|------------|
  | 5^3 | 3 (5^{1+2}_+) | 3 | 3 | equal |
  | 5^4 | 7 | 30 | 30 | equal |
  | 5^5 | 30 | 58 | 58 | equal |
  | 5^6 | (running) | | 102 on 15 groups | |

* **The tables**: `scripts/check_tables.g` (`logs/check_tables.txt`): every
  closure has 5-part 5, contains t, is generated by the conjugates of t
  and has the stored order and normalizer order; every candidate for
  T = 5^2 has T as Sylow 5-subgroup and a strongly 5-embedded subgroup.
  The two methods for the closures agree for n <= 4 (see above).

## Files

* `data/gl<n>_c5_table.g`, `data/gl<n>_5x5_table.g`  the look-up tables.
* `data/stage1a_pass1/`  the first pass of Stage 1a (`id;reject;reason;ms`
  or `id;survive;invariants;candidates;ms`).
* `data/stage1b/part_*.txt`  the second pass and Stage 1b for the survivors
  of the first pass.
* `logs/stage2_<id>.log`, `logs/stage2_<id>_result.log`,
  `data/systems/<id>.g`  Stage 2 (formats of `../order76`).
* `validation/`  the runs on the orders 5^3, ..., 5^6 and the reference data.
* `scripts/`:

| script | purpose |
|--------|---------|
| `common.g` | settings (prime 5, exponent 7, directories), then `../order76/scripts/common.g` |
| `tests5.g` | the tests (N1), (N2), (N3) |
| `stage1a.g`, `run_stage1a.sh` | Stage 1a (resumable) |
| `stage1b.g`, `stage1b_batch.g`, `run_stage1b_batch.sh`, `run_stage1b.sh` | Stage 1b |
| `stage2.g`, `closures_generic.g`, `run_stage2.sh`, `run_stage2_sweep.sh`, `run_stage2_all.sh` | Stage 2 |
| `campaign.sh`, `resume.sh`, `progress.py` | the order of the runs, restart, state |
| `run_closure_tables.sh`, `closures5.g`, `noncyclic_tables.g`, `check_tables.g` | the look-up tables |
| `run_pipeline.sh`, `compare_ps.g` | validation on smaller orders |

## Reproducing

GAP 4.13 or later with the packages autpgrp, forms, recog and
ClassicalMaximals (see "Setting up a fresh container" in
`../order38/README.md`).  In this directory:

    sh scripts/run_closure_tables.sh 2; sh scripts/run_closure_tables.sh 3; sh scripts/run_closure_tables.sh 4
    gap -q -b -l ";../gap" scripts/closures5.g -c 'FS76_MakeClosureRows( 5 ); QUIT;'
    gap -q -b -l ";../gap" scripts/common.g scripts/noncyclic_tables.g -c 'FS57_CheckNoncyclicProof(); FS57_MakeNoncyclicTable( 4 ); FS57_MakeNoncyclicTable( 5 ); QUIT;'
    gap -q -b -l ";../gap" scripts/check_tables.g -c 'FS57_CheckTables(); QUIT;'
    sh scripts/campaign.sh            # Stage 1a, Stage 1b, Stage 2; resumable
    python3 -I scripts/progress.py -v
