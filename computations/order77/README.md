# Saturated fusion systems on groups of order 7^7

Started on 27 December 2026, alongside the order 5^8 (`../order58`).  The aim is the classification of the saturated fusion systems F
with O_7(F) = 1 and O^7(F) = F on the 113147 groups of order 7^7 = 823543, by the methods of `../order76` (order 7^6) and
`../order57` (order 5^7).

* Nilpotency class at most 2: there is no such system, because the order of the group would be a power of 7^3 (M. van Beek,
  arXiv:2409.18870, Main Theorem).  These groups are rejected at once.
* Class at least 3: the usual three stages.  Stage 1a is new here (`scripts/tests77.g`): most groups are rejected by the action of
  T = N_S(E)/E on characteristic sections of the candidates E, before any automorphism group is computed.  The lemma behind it, with
  its proof, is in the header of the file.  Since 27 December 2026, 15:45 UTC, a first test comes before everything else: 3 must divide
  |Aut(S)| (rule (R8), with its proof in the same header).  It takes less than 0.2 seconds and rejects most groups of the numbers
  1-80000, among them the four groups whose computation had failed for lack of memory (56194, 57419, 59820, 62221).

## Files

| file | content |
|---|---|
| `scripts/common.g` | settings (p = 7, exponent 7); the tables for GL_n(7) are those of `../order76/data` |
| `scripts/tests77.g` | the tests of Stage 1a, with the theory |
| `scripts/h77.g`, `logs/h77.out` | the cohomology groups used in the lemma: H^1(L_2(49), O) = 0 and Ext^1 between the simple modules of SL_2(7) |
| `scripts/stage1a.g`, `scripts/run_stage1a.py` | Stage 1a for a range of groups, on several cores |
| `scripts/stage1n.g` | the rules (N1)-(N5) of `../order58/scripts/natural.g` for the survivors of Stage 1a (theory: Section 9 of `../order58/THEORY.md`) |
| `scripts/stage1b.g` | Stage 1b: the tests with Aut(S) |
| `data/stage1a/<first>_<last>.txt` | one line per group: number; status; pass; reason, or invariants and candidates; time in ms |
| `HELPERS.md` | instructions for the helper sessions |

## Validation of Stage 1a

`tests77.g` was compared with the classification in `../order76` on all 860 groups of order 7^6 (finished on 27 December, about 20 minutes).  No group that
the old test rejected survives the new test, and the new test rejects six groups that survived the old one: five of class 2 (see above) and number 335,
which has no system.  122 groups survive both tests.  The groups with systems are 262 and 302, of class 2, and 773, 780, 794 and 807.  These four survive, and
all 361 essential subgroups of their 121 systems are among the candidates.

Rule (R8) was added after this comparison.  It keeps these four groups; of the 666 groups of order 7^6 of class at least 3 and rank at most 3 it keeps 324.
On the numbers 4001-4060 of order 7^7 the versions with and without (R8) leave the same four groups.

## Log

* 27 December 2026: scripts written; validation on the groups of order 7^6 started.
* 27 December 2026, 15:20 UTC: validation finished.  Two helper sessions compute Stage 1a in ranges of 5000 groups: numbers 1-5000: 761 survive;
  55001-60000: none survives, and three groups (56194, 57419, 59820) are open, because the computation of their automorphism groups needs too much memory.
* 27 December 2026, 15:45 UTC: rule (R8) added.  Numbers 60001-65000: 4 survive (64622-64625), 65001-70000: 3 survive (69833, 69838, 69867).  With (R8) applied to the
  old lists, 104 of the 761 survivors among the numbers 1-5000 are left, and no group is open any more.
* 27 December 2026, 17:02 UTC: Stage 1a is finished for the numbers 1-80000: 449 groups survive (104 of 1-5000, 63 of 5001-25000, 14 of 25001-40000, one of 40001-55000, 7 of 55001-70000
  and 260 of 70001-80000), and four are open (44516, 44546, 44755, 44956: memory).  New rules (N1)-(N4) for these survivors: `scripts/stage1n.g`.
* 27 December 2026, 17:29 UTC: Stage 1a: 80001-100000: all groups are rejected (class at most 2); 100001-105000: 18 survive.  With the rules (N1)-(N4) about 25 of the first 350 survivors are left; the rules (N2b) and (N5)
  are new and will reduce this number.
