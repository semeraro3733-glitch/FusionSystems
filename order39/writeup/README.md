# Drafts for the 3^9 part of the addendum

These are working drafts of the text that will go into `order38/addendum_v2/order39.tex` when the campaign ends
(the user asked for the addendum to be amended at the end, with the results of the computation). They are kept
here so that they survive a restart of the session; they are not compiled on their own.

* `results39_draft.tex`: the Results subsection (theorem and table of the groups with systems). Numbers for r3c4
  and r4c4 are provisional while Stage 1a of these families runs.
* `products39_draft.tex`: the direct products among the groups with systems (products and diagonal systems,
  realizability by Proposition p:products of the addendum).
* `flag_draft.tex`: method text for the flag closures (table route for blocks of dimension 5, product route).
* `pc2_known_draft.tex`: the three groups of 3-class 2 with systems (UT_3(27), 3^{1+2}_+ x UT_3(9), (3^{1+2}_+)^3),
  their identification and realizability.

Sources of the numbers: `validation/r4c4_products/results.txt`, `validation/r6c3_52310/results.txt`,
`validation/systems_invariants/invariants.out`, the README progress log.

Open numbers for the final text:

* "Large candidates in Stage 1a" (order39.tex, the paragraph with `\red{??}`): the groups decided in Stage 1a with
  Aut(E) of large candidates not computed (`scripts/cheap_defer.g`; their lines contain "Aut(E) not computed").
  On 30 November: 13 (12 in `data/stage1a/r3c5_reruns.txt`, the descendants of 3^8#239230 and #239231; 1 in
  `data/stage1a/q9302_reruns.txt`, q9302.1073); none in the r3c4/r4c4 units of this session or in the helper data.
  To be counted again at the end (`grep -c "Aut(E) not computed"` over `data/stage1a` and `data/helpers`, `zcat` for
  the unit files).
* r2c8.3: settled (`validation/r2c8_3/README.md`, `strongly_closed.g`/`.out`, 30 November): two of the seven
  systems are realizable, F1 = F(2F4(2^27)) and F7 = F(PGL_3(q):2) with 3^4 || q - 1; F2-F6 are exotic. As in the
  3^8 report for SmallGroup(243,26): only F7 has a proper non-trivial strongly closed subgroup (order 3^8), so a
  group realizing F1-F6 is almost simple with Sylow subgroup S, i.e. G_2(q) or 2F4(2^m). It grants Malle's
  maximal subgroups SU_3(q):2 and (q+1)^2:GL(2,3) of 2F4(q) and the list of simple groups, as the 3^8 report does.
* Section s:3^9pc2 of order39.tex (3-class 2): the paragraph after Theorem t:pc2 still has the figures of 18
  November (2006 groups, 629 survive Stage 1b, "Stage 2 finds \red{??} systems"). Final figures (README line 56):
  2247 groups in `pc2fibre` (86 not needed by Lemma 10, 3 isomorphic to known.5/known.6), 784 survive Stage 1b,
  731 Stage 2 results, none with systems (pc2fibre.75 = UT_3(9) x 3^3 decided by Lemma l:pc2equal). The other
  53 Stage 1b survivors (checked 30 November): 50 are among the 86 not needed by Lemma l:pc2splitting
  (`pclass2/fibre/pc2fibre_excluded.txt`), 3 are isomorphic to known.5 (pc2fibre.32, .1762) and known.6
  (pc2fibre.1757) (`pclass2/fibre/pc2fibre_isomorphic.txt`); 784 - 50 - 3 = 731. The systems of 3-class 2 are
  those of UT_3(27) (2), known.5 (32) and known.6 (100), `validation/pclass2_known/`; draft text in
  `pc2_known_draft.tex`.
* Bibliography entries the 3^9 section needs and `order38/addendum_v2/addendum_v2.bib` lacks (checked 1 December):
  GRPS39, OBrien1990, LandazuriSeitz, CTblLib (the GAP character table library, for the class counts of
  `validation/known_realize/classes*.g`), OliverRuiz, ATLASv3 (the online ATLAS of Group Representations, version 3,
  for the permutation representations of `validation/known_realize/`; the AtlasRep package), vanBeek (Sylow 3-subgroup
  of Co_1), Malle (maximal subgroups of 2F4(q), for r2c8.3). Present: Oliver2014, craven2017reduced,
  DiazRuizViruel2007, ATLAS, PS.
* Realizability, final state (1 December): every group except (3^{1+2}_+)^3 is settled (`writeup/results39_draft.tex`,
  comments); for (3^{1+2}_+)^3 the identification `validation/pclass2_known/run_known6.g` is running, and the 21 systems
  on (3^{1+2}_+)^2 are group fusion systems (`s2_realize.out`), so the 100 are realizable once identified.
