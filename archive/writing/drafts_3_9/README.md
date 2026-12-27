# Drafts for the 3^9 part of the addendum

**Form of the amendment (1 December 2026).** Since 23 November `addendum_v2.tex` is a short announcement: the theorems
are in the introduction, the fusion systems are described in words in one section per order, one paragraph describes
the computation, and the method sections are no longer included (`order57.tex` and `order76.tex` are kept but not
input). The long draft `order38/addendum_v2/order39.tex` was written for the earlier form and refers to labels that
no longer exist (s:computation, s:lookup, s:proto, l:reduction, p:three, l:c9). So the 3^9 results go into
`addendum_v2.tex` in the announcement form, and `order39.tex` stays as the long companion with the method, not input:

* `build_addendum.py` (run from `order39/`) writes `addendum_v2_working.tex` and `addendum_v2_working.bib`: the
  introduction gets the 3^9 scope, Theorem Thmp^9 with its table (after Thmp^8) and a paragraph on the 3^9
  computation (`intro39_draft.tex`, rows from `results39_draft.tex`); a new Section s:3^9 (before 5^7) has the scope
  table, the table of parents and invariants (`parents39_draft.tex`) and the subsections from the per-group drafts;
  `bib39_draft.bib` is appended to the bibliography; `\PGU` is defined. Test build (1 December, in the scratchpad):
  24 pages, no errors, no undefined references, no overfull boxes; 13 December: 25 pages (see below).
* `build_working.py` writes `order39_working.tex`, the long draft with the drafts merged (for the companion file).
* **Final form prepared (13 December 2026, 23:20 UTC).** `build_addendum.py --final` builds the version after the
  campaign: r4c3 and r5c3 in bold in the scope table, the section introduction without "discussed at the end",
  Subsection 3^9.r4c3r5c3 from `r4c3r5c3_draft.tex` in place of `scope39_draft.tex`, and the pieces `<name>_final`
  of `intro39_draft.tex` (abstract, scope, group names, Theorem Thmp^9 without the exclusion, the computation
  paragraph with the r4c3/r5c3 reductions) in place of `<name>`.  Test build in the scratchpad: 27 pages, no errors,
  no undefined references, no overfull boxes; the numbers still open are `\red{}` (29 of them).  `pieces()` now drops
  full-line comments, and the "rank" quotes of the section introduction are closed (the published text has
  ``` ``rank of the families ```).  Test build of 14 December, 18:06 UTC (with S_31): 30 pages, no errors, no
  undefined references, no overfull boxes, 23 `\red{}` left; the table of Theorem Thmp^9 in the final form has
  `\tabcolsep` 2.5pt (with 3pt it was 5pt too wide since the rows of S_1 and S_2).  Still to do at the end: the rows of S_1 and S_2 (and any other group) in
  `results39_draft.tex` and `parents39_draft.tex`, every `\red{}`, and `totals39.py` for the r4c3/r5c3 families.
  Test build of 25 December, 11:45 UTC (pdflatex, three passes, bibtex, in a scratch copy of `order38/addendum_v2`;
  rows S_1..S_34, 52 groups): 31 pages, no errors, no undefined references or citations, no overfull boxes; 17
  `\red{}` left, in the abstract count, Theorem Thmp^9 ("$\red{??}$" systems on "\red{twenty}" groups), the
  computation paragraph and Subsection 3^9.r4c3r5c3 (parts 6/8, the number of groups with systems, the second-seed
  check of S_34).
* **Interim amendment published (13 December 2026).** The working files were copied over `addendum_v2.tex` and
  `addendum_v2.bib` and the PDF was compiled there (25 pages, no errors, no undefined references, no overfull
  boxes). Changes made for it: the abstract names the 3^9 scope and counts (`intro39_draft.tex`, pieces
  `abstractscope` and `abstractcount`); Theorem Thmp^9 is final for its scope (18 groups, 360 systems, 204
  realizable, 156 exotic); the families r4c3 and r5c3 (933 880 326 groups) are excluded in the theorem and discussed
  in Subsection "What is not covered" (`scope39_draft.tex`, with Syl_3(Alt(21)) as an example: 72 systems); r3c3 is
  in bold in the scope table; the caption of the products table no longer says "so far"; a `\clearpage` before
  Section s:7^6 (otherwise the [H] table of Section 6.2 ran over the bottom of its page). Since the replacement
  `build_addendum.py` starts from `addendum_v2_base.tex` and `addendum_v2_base.bib` (the files of commit 275f3dec,
  before the amendment), so it can be run again. At the end of the campaign (about 17 December): rebuild with the
  final state of r4c3/r5c3, copy, compile, publish again.
* Open choices for the authors: the title and running head still name 3^8, 5^7 and 7^6 only; the column "rank" of
  the 3^8 table is the sectional rank, so the 3^9 table uses sectional ranks too (all computed:
  `validation/systems_invariants/sectional39_summary.txt`; only r3c5.39817 differs from its 3-rank, 6 against 5);
  the citation for UT_3(27) is left empty.

These are working drafts of the text that will go into `order38/addendum_v2/order39.tex` when the campaign ends
(the user asked for the addendum to be amended at the end, with the results of the computation). They are kept
here so that they survive a restart of the session; they are not compiled on their own.

* `results39_draft.tex`: the Results subsection (theorem and table of the groups with systems). Numbers for r3c4
  and r4c4 are provisional while Stage 1a of these families runs.
* `products39_draft.tex`: the direct products among the groups with systems (products and diagonal systems,
  realizability by Proposition p:products of the addendum).
* `flag_draft.tex`: method text for the flag closures (table route for blocks of dimension 5, product route).
* `r2c8_draft.tex`, `r3c5_draft.tex`, `r3c4_draft.tex`: the groups of r2c8, r3c5 and r3c4 with systems.
* `bib39_draft.bib`: the bibliography entries still missing from `addendum_v2.bib`.
* `pc2_known_draft.tex`: the three groups of 3-class 2 with systems (UT_3(27), 3^{1+2}_+ x UT_3(9), (3^{1+2}_+)^3),
  their identification and realizability.
* `filters39_draft.tex` (7 December, 18:25 UTC): method text for the three tests of `scripts/e34.g` that remove
  candidates before the Stage 2 setup, and for their use before Stage 1b (`FS39_PreFilter1b`). Lemma l:e34: (a) P of
  order 3^7 with |Z(P)| = 3^5, |Phi(P)| = 3 and |N_S(P):P| = 9; (b) P = C9 x 3^4. Then the test for elementary abelian
  P without table candidates. `build_working.py` puts it at the end of Section s:3^9method, before the 3-class 2
  subsection. Test build of `order39_working.tex` in a wrapper with the preamble of `addendum_v2.tex` (7 December):
  no errors; the undefined references are the labels of the old long form listed above.
* `r3c3_draft.tex` (1 December, 19:00 UTC): the descendants of 3^6#122 (99% of r3c3): the lemmas of
  `../r3c3_122/notes.md` and the reduction to 724 379 groups; the result is filled in when `../r3c3_122/run122.sh` ends.
  Included in `order39_working.tex` by `build_working.py` (before the scope subsection).

Sources of the numbers: `validation/r4c4_products/results.txt`, `validation/r6c3_52310/results.txt`,
`validation/systems_invariants/invariants.out`, the README progress log.

Open numbers for the final text:

* "Large candidates in Stage 1a" (order39.tex, the paragraph with `\red{??}`): the groups decided in Stage 1a with
  Aut(E) of large candidates not computed (`scripts/cheap_defer.g`; their lines contain "Aut(E) not computed").
  On 30 November: 13 (12 in `data/stage1a/r3c5_reruns.txt`, the descendants of 3^8#239230 and #239231; 1 in
  `data/stage1a/q9302_reruns.txt`, q9302.1073); none in the r3c4/r4c4 units of this session or in the helper data.
  To be counted again at the end (`grep -c "Aut(E) not computed"` over `data/stage1a` and `data/helpers`, `zcat` for
  the unit files).  Counted again on 15 December, 00:05 UTC, over all 5232 files of `data/stage1a` and
  `data/helpers` (all Stage 1a units are done): 14 lines, which are the same 13 groups (q9302.1073 is in both
  `q9302.txt` and `q9302_reruns.txt`).  So the final number is 13: the 12 descendants of 3^8#239230 and #239231
  (rank 3, 3-class 5) and q9302.1073 (rank 6, 3-class 3).  Counted again on 26 December, 03:59 UTC, over all 5310
  files of `data/stage1a` and `data/helpers` (the p3 and p9 units included): the same 14 lines and 13 groups.  The
  number 13 is now in order38/addendum_v2/order39.tex (no `\red` left in that paragraph).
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
  DiazRuizViruel2007, ATLAS, PS. Drafted in `bib39_draft.bib` (1 December; the pages of vanBeek, Math. Proc.
  Cambridge Philos. Soc. 178 (2025), are from a web search and should be checked). van Beek's theorem: a saturated
  fusion system on a Sylow 3-subgroup of Co_1 with O_3(F) = 1 is that of Co_1, PSp_6(3) or Aut(PSp_6(3)), which agrees
  with the three systems on r3c5.61011. Gautam's part I (arXiv:2604.24676, entry GautamI in the draft) treats the
  Sylow 3-subgroup of Fi_22, which is r3c5.39817: its theorem should be compared with the six systems found here
  (O_7(3), O_7(3):2, Fi_22, Fi_22:2, 2E_6(2), 2E_6(2):2); the paper could not be fetched from the session.
* Realizability, final state (1 December): every group except (3^{1+2}_+)^3 is settled (`writeup/results39_draft.tex`,
  comments); for (3^{1+2}_+)^3 the identification `validation/pclass2_known/run_known6.g` is running, and the 21 systems
  on (3^{1+2}_+)^2 are group fusion systems (`s2_realize.out`), so the 100 are realizable once identified.
