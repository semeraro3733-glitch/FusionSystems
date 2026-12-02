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
