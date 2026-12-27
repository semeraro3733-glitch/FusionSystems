# Rule (R3a) for the order 3^9: is the single candidate characteristic?

Started 23 November 2026, 09:45 UTC.  Scripts: `scripts/r3a_check.g` (the check),
`scripts/r3a_rule.g` (the rule as applied from 23 November 2026, about 10:00 UTC on),
`scripts/r3a_scan.py` and `scripts/r3a_units.sh` (the check for the units of a family).

## The question

Stage 1a (`FS38_Cheap`, `../order38/scripts/reduce.g`) rejects a group S whose only candidate
essential subgroup E is normal in S (rule (R3a), "a single candidate essential subgroup, normal
in S"); the filters of `scripts/pattern32.g` and `scripts/pclass2_filter.g` (fibre enumeration of
`pclass2/fibre.g`, Stage 1b of `pc2fibre`, start of Stage 2) do the same when one candidate is
left.  The argument needs every essential subgroup to be equal to E.  Gautam's theorem gives, for
each essential subgroup, an F-conjugate candidate, not an S-conjugate one; for the order 3^8 the
closure computation (`../order38/scripts/closure_check.g`) showed that the closure of {E} under
Aut(S) is {E} for all 1747 groups concerned, but for the order 3^9 this had not been checked.

If E is characteristic in S, the rejection is rule (R3) with W = E (a characteristic subgroup of S
contained in every remaining candidate and characteristic in each), which needs no closure.  So
for every group rejected by (R3a) the outcome is recomputed (`FS39_R3aFinal`: Stage 1a and the
filters, without the check) and E is tested against generators of Aut(S) (autpgrp).  A group with
E not characteristic has to go to Stage 1b and Stage 2 after all.

Stage 1b and Stage 2 themselves are not affected: there the package closes the candidates under
Aut(S) and the automorphism groups of the proto-essential overgroups (`FS_GautamClosure`).

## Files

One line per group: `label;R3a;characteristic|NOT characteristic;|E|;|S:E|;rule;ms` (rule: `1a`,
`pattern32` or `pclass2`; the lines written by the first version, before 09:50 UTC, have no rule
field and are all of rule `1a`), or `label;not R3a now;<status>;<reason>;ms` when the outcome
recomputed now is different (for old lines of the fibre enumeration, from before the candidate
restriction of 18 November, the group is now rejected earlier by (R3)).

* `test.txt`, `fibre_test.txt`: first tests (q9302, r6c3, r3c4; fibre products n = 2 .. 5).
* `q9302.txt`: the groups of q9302 rejected by (R3a) in Stage 1a (the parts done so far).
* `r3c4_1a.txt`, `r3c4_2.txt`, `r4c5_2.txt`: groups of r3c4 rejected by (R3a) in Stage 1a (the 38
  units held here) and at the start of Stage 2, and the one group of r4c5 (start of Stage 2), in
  the naming of `scripts/r3a_units.sh` (`<family>_1a.txt`, `<family>_2.txt`).
* `stage2_pc2fibre.txt`: groups of pc2fibre rejected by (R3a) at the start of Stage 2
  (`logs/stage2_*.log`).
* `stage1b_pc2fibre.txt`: groups of `pc2fibre` rejected by (R3a) in the filters of Stage 1b
  (`pclass2/fibre/pc2fibre_stage1b.txt`).
* `fibre.txt`: the fibre products rejected by (R3a) in `pclass2/fibre/n*.txt` (labels
  `n:P:R:M:eps:m`, `fibre_specs.py`, `fibre_specs.g`, `run_fibre.g`).
* `helper_<family>_<date>.txt`: the results the helper sessions sent (they run
  `scripts/r3a_units.sh` on their units).
* `unique_check.g`, `unique_check.log`: a check of the cheap test of `scripts/r3a_rule.g`
  (`FS39_UniqueByInvariants`) against the automorphism group, on groups of order 3^6 and 3^7.

The summary is in `results.txt` when the checks are finished.
