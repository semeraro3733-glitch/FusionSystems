# Saturated fusion systems on groups of order 7^7

Started on 27 December 2026, alongside the order 5^8 (`../order58`).  The aim is the classification of the saturated fusion systems F
with O_7(F) = 1 and O^7(F) = F on the 113147 groups of order 7^7 = 823543, by the methods of `../order76` (order 7^6) and
`../order57` (order 5^7).

* Nilpotency class at most 2: there is no such system, because the order of the group would be a power of 7^3 (M. van Beek,
  arXiv:2409.18870, Main Theorem).  These groups are rejected at once.
* Class at least 3: the usual three stages.  Stage 1a is new here (`scripts/tests77.g`): most groups are rejected by the action of
  T = N_S(E)/E on characteristic sections of the candidates E, before any automorphism group is computed.  The lemma behind it, with
  its proof, is in the header of the file.

## Files

| file | content |
|---|---|
| `scripts/common.g` | settings (p = 7, exponent 7); the tables for GL_n(7) are those of `../order76/data` |
| `scripts/tests77.g` | the tests of Stage 1a, with the theory |
| `scripts/h77.g`, `logs/h77.out` | the cohomology groups used in the lemma: H^1(L_2(49), O) = 0 and Ext^1 between the simple modules of SL_2(7) |
| `scripts/stage1a.g`, `scripts/run_stage1a.py` | Stage 1a for a range of groups, on several cores |
| `data/stage1a/<first>_<last>.txt` | one line per group: number; status; pass; reason, or invariants and candidates; time in ms |
| `HELPERS.md` | instructions for the helper sessions |

## Validation of Stage 1a

`tests77.g` is compared with the classification in `../order76` on the groups of order 7^6.  On 27 December, 13:55 UTC, 647 of the 860 groups
were done, and the comparison continues: no group that the old test rejected survives the new test, and the new test rejects six groups that survived
the old one, five of class 2 (see above) and number 335, which has no system.  The groups with systems are 262 and 302, of class 2, and 773, 780,
794 and 807, which were treated first.  These four survive, and all 361 essential subgroups of their 121 systems are among the candidates.

## Log

* 27 December 2026: scripts written; validation on the groups of order 7^6 started.
