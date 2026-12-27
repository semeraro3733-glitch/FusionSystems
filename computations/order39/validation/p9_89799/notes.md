# p9.89799: the elementary abelian class of order 3^7 (14 December 2026)

p9.89799 is in unit u145 of the p9 family (parent 2187#9109; helper A). Its Stage 2 at helper A ended
INCOMPLETE. A's result log (09:34:35 UTC) reads "p9.89799;0;51049;;INCOMPLETE", with the warning "|G| =
134068444202678083338240: too large for the enumeration of automizer candidates" for the elementary abelian class
E_1 of order 3^7 (|G| = |GL_7(3)|).

Helper A's run found 0 systems, but only in the Borel subgroups of the other classes, so only systems in which E_1 is
not essential were covered. As for p9.89815 (`../p9_89815/notes.md`), the group is decided here with the complete list
of automizer candidates for E_1 from `scripts/e7r4.g`.

## The group

`analyse.g` / `analyse.out` (code 120813034956100554855666976419731283499418368, as sent by helper A at 11:42 UTC):

* |S| = 3^9, |Z(S)| = 27, exponent 9, class 3, rank 5, S/S' = 3^5, |S'| = |Phi(S)| = 81.
* |Aut(S)| = 12397455648, the value in helper A's Stage 1b line.
* Stage 1a classes of proto-essential candidates:
  * E_1 = 3^7 elementary abelian, normal in S. T = Aut_S(E_1) is elementary abelian of order 9.
    * All 8 elements of T# have "rank(t-1) 4, rank (t-1)^2 2", so each t is of Jordan type J3 + J3 + J1.
    * "dim C_E(T) = 3, log_3 |E cap C_S(N_S(E))| = 3, dim [E, T] = 4".
    * "FS39_UBoundIncomplete: fail".
  * E_2 of order 3^7, not abelian, normal in S.
  * E_3 = 3^5 elementary abelian, not normal, |N_S(E_3) : E_3| = 9.

So E_1 satisfies the hypotheses of the lemma "automizers of E_1" in `../p9_89815/notes.md`:
* V = GF(3)^7;
* T = 3^2 with every t in T# of Jordan type J3 + J3 + J1;
* dim C_V(T) = 3.

By that lemma, every A <= GL(V) with T as a Sylow 3-subgroup, a strongly 3-embedded subgroup and O_3(A) = 1 leaves
invariant a hyperplane H containing [V, T]. `scripts/e7r4.g` lists these groups from the GL_6(3) table (with the A6
correction) and the lift to GL_7(3).

## Result

Stage 2 with the e7r4 candidates for E_1 and the usual candidates for E_2 and E_3. The script `stage2_e7r4.g` is
`../p9_89815/stage2_e7r4.g` with the code and name of p9.89799. `run.sh` runs seeds 1 and 2 one after the other
at -o 6g.

Seed 1 ran 11:49-12:11 UTC (`stage2_e7r4_seed1.out`, `stage2_e7r4_seed1.log`):

* "#P e7r4: 0 candidates for E1, 420379 ms". Under N(T), the 13 hyperplanes containing [V, T] fall into two
  orbits, of 9 and 4 hyperplanes.
* E_2 also has 0 classes of automizer candidates, as in helper A's run, and E_3 has 34 classes. That gives 34 Borel
  subgroups, the same as in helper A's run. Five of them are skipped by the focal-subgroup test and one because a
  subgroup of order 3 is normal in every system with its candidates.
* Each Borel subgroup gives "0 systems". The log ends "# 0 fusion systems (483990 ms); systems rejected only by the
  complete saturation test in this run: 0".
* "#P p9.89799 seed 1: 0 systems, incomplete false, 483992 ms"

Seed 2 ran 12:11-12:41 UTC (`stage2_e7r4_seed2.out`, `stage2_e7r4_seed2.log`):

* "#P e7r4: 0 candidates for E1, 406594 ms", with the same two orbits of hyperplanes.
* The same 34 Borel subgroups, each with "0 systems". The log ends "# 0 fusion systems (799083 ms); systems
  rejected only by the complete saturation test in this run: 0".
* "#P p9.89799 seed 2: 0 systems, incomplete false, 799086 ms"

The two seeds agree.

So p9.89799 has no saturated fusion system F with O_3(F) = 1 and O^3(F) = F. The result line for helper A is
"p9.89799;0;483992;"; it was sent at 12:11 UTC and replaces the INCOMPLETE line.

p9.89815, decided by the same lemma, has 225 candidates for its class of the same kind, against 0 here. Both modules
have the same Jordan types, so the difference lies in the structure of the T-modules on the hyperplanes. `e7cands.g`
(`../p9_89815/e7cands.g` with the code of p9.89799; started 12:13 UTC, ended before 13:30 UTC) prints the table
candidates per hyperplane for this comparison. `e7cands.out`:

* "#e7r4 orbits of N(T) on the hyperplanes containing [V, T]: [ 9, 4 ], representatives [ [ 0, 0, 1 ], [ 0, 1, 0 ] ]".
* Orbit of 9 (representative [0, 0, 1]): a complement vector lies in C_V(T). Every element of T# acts on the
  hyperplane H with "rank(t-1) 4, rank (t-1)^2 2" (type J3 + J3), and the GL_6(3) table has no candidate for this
  T on H ("table candidates 0").
* Orbit of 4 (representative [0, 1, 0]): no complement vector in C_V(T). Every element of T# acts on H with
  "rank(t-1) 3, rank (t-1)^2 1" (type J3 + J2 + J1). The table has 21 candidates, which give 83 Levi candidates
  (orders 360 to 63360; |N_GL6(T)| = 139968, transversal of length 16). For each of the 83 the lift to GL_7(3) gives
  "lifts containing T: 0".
* "#E 0 candidates (446577 ms)", in agreement with the "0 candidates for E1" of both Stage 2 runs.

So here no automizer candidate for E_1 survives: through the 9 hyperplanes because T acts on them as J3 + J3, and
through the other 4 because no Levi candidate lifts to a group containing T.

## Files

* `analyse.g`, `analyse.out`: the classes, the action of T on E_1 and |Aut(S)|.
* `stage2_e7r4.g`, `run.sh`: Stage 2 with the e7r4 candidates for E_1, seeds 1 and 2.
* `stage2_e7r4_seed<s>.out`, `stage2_e7r4_seed<s>.log`: the runs. `stage2.done` is written when both have ended.
* `e7cands.g`, `e7cands.out`: the candidates of E_1, with the diagnostics per hyperplane (one hyperplane per orbit).
