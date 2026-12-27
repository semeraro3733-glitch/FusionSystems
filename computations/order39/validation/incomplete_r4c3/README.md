# r4c3.246994975 and r4c3.246995025: a class C_9 x 3^5 whose automizer candidates were not enumerated

Helper B reported these two groups of its r4c3 unit u5 as INCOMPLETE (report 1, 8 December 2026).  They are
descendants of 6561#261830 (ages 51 and 101).  The main session recomputed both with the code of that afternoon
and got the same INCOMPLETE result (`logs/superseded/stage2_r4c3.*_result_incomplete.log`).  This directory
decides them.

## The data

Both groups have the same profile (`diag.g`, output in `diag.txt`):

* |Z(S)| = 27.  Stage 1a leaves three candidates, of orders 3^7, 3^8 and 3^7.
* The first (non-abelian, |Z(P)| = 3^5, |Phi(P)| = 3, |N_S(P) : P| = 9) is excluded by `scripts/e34.g`.
* The second (maximal, Out_S(P) = C_3) has a complete enumeration.
* The third, P = C_9 x 3^5, is abelian and normal in S, with Out_S(P) = 3^2.
  * Aut(P) has order 2 |GL_5(3)| 3^11.  Modulo O_3 it is GL_5(3) x GL_1(3), of order 951 132 948 480.
  * This is above the bound 10^11 of the perfect-subgroup method, so the package stopped and marked the result
    INCOMPLETE.
* The setup gave 0 systems from the other classes.  The U-test has no bound for a class that is not elementary
  abelian, so it was not applied.

The action on W = Omega_1(P) = 3^6 (with |P : W| = 3):

* Out_S(P) acts faithfully on W, as an elementary abelian group of order 9.
* Two of its elements, one subgroup of order 3, act on W as transvections; the other six have rank 2.
* (t - 1)^2 = 0 for all t, and dim C_W(T) = 3.

## Lemma

Let P be centric in S, with Out_S(P) = N_S(P)/P elementary abelian of order 9.  Let V be P/Phi(P), or
Omega_1(P) if P is abelian.  If an element of Out_S(P) acts on V as a transvection, then P is not essential in
any saturated fusion system on S.

*Proof.*

1. Suppose P is F-essential.  Then A = Out_F(P) has a strongly 3-embedded subgroup, so O_3(A) = 1.  Out_S(P) is a
   Sylow 3-subgroup of A.  (As for the other rules of Stage 2, P is taken fully normalized.  Here P is normal in
   S.)
2. The kernel of Out(P) -> GL(V) is a 3-group.
   * For V = P/Phi(P) this is Burnside's theorem, together with the fact that Inn(P) acts trivially on P/Phi(P).
   * For V = Omega_1(P), with P abelian (so Inn(P) = 1): let alpha be an automorphism of order prime to 3 that is
     trivial on Omega_1(P).  By coprime action P = C_P(alpha) x [P, alpha], and alpha has no non-trivial fixed
     point on [P, alpha].  But alpha fixes Omega_1([P, alpha]) <= Omega_1(P).  So [P, alpha] = 1, and alpha = 1.
3. So A meets the kernel in a normal 3-subgroup, which is trivial.  Hence A embeds in GL(V), with the image of
   Out_S(P) as an elementary abelian Sylow 3-subgroup of order 9.
4. This image contains a transvection.  Lemma l:transv32 of the addendum excludes this:
   * O^{3'}(A) modulo its largest normal 3'-subgroup is A_6, L_3(4) or M_11.
   * The normal closure J of the transvection maps onto this simple group.
   * But on every composition factor of V, J acts as SL_2(3) or trivially (McLaughlin), and O_3(J) = 1.  So J is
     soluble.  []

This is `FS39_Transvection32SectionExcluded` in `scripts/transvection.g`.  Since 8 December 2026 Stage 2 uses it
in `FS39_Stage2Candidates` (`scripts/tables27.g`), right after the older rule `FS39_Transvection32Excluded`, which
covers only elementary abelian P of rank at least 7.  Both rules come after the look-up tables, so wherever a
table applies nothing changes.  `FS39_USE_TRANSV32S := false` switches the new rule off.

## Checks

`valid.g` (output in `valid.txt`) evaluates the old and the new rule on every Stage 1a candidate:

* The two groups: the new rule excludes P = C_9 x 3^5 (through Omega_1(P)).  It also excludes the first class of
  order 3^7 (through P/Phi(P)), which e34.g excludes anyway.
* The 10 groups of r6c3 where the old rule fired (49865, 50977-50980, 51242-51244, 51476, 51479): the new rule
  fires on exactly the classes where the old one does.  (On r6c3.49865 neither fires now, as the present Stage 1a
  no longer has the class of order 3^7.)
* The 20 groups with systems (`data/systems`):
  * The new rule never fires on a candidate of known.1-.5, r2c8.3, r3c4, r3c5, r4c4 or r4c5.  This includes known.5,
    where 10 classes of order 3^7 with |N_S(P) : P| = 9 are essential.
  * It fires on 64 classes of order 3^7 of known.6 and on 8 of r6c3.52310.  No essential subgroup of their 120
    systems has |N_S(E) : E| = 9.

`cross.g` (output in `cross.txt`): for the classes excluded by the new rule in r6c3.52310 and known.6, the old
enumeration of automizer candidates must give none.  It ran on 8 classes of each group (17:25-17:54 UTC on
8 December, before the installation): the old enumeration gives no automizer candidate on any of the 16, and none
of them is incomplete.

## Result

The rule was installed in Stage 2 at 17:54 UTC on 8 December 2026.  Both groups were then recomputed here
(`scripts/recompute_group.g`, -o 3g, 17:55-17:57 UTC):

| group | result line | time of Stage 2 |
|---|---|---:|
| r4c3.246994975 | `r4c3.246994975;0;24226;` | 24 s |
| r4c3.246995025 | `r4c3.246995025;0;27949;` | 28 s |

Both results are complete (no INCOMPLETE flag): 0 saturated fusion systems with O_3(F) = 1 and O^3(F) = F.  e34.g
excludes the first class of order 3^7 as before, the new rule excludes P = C_9 x 3^5, and the enumeration for the
maximal class is complete.  The INCOMPLETE results are kept in `logs/superseded/` (`*_incomplete.log`).
