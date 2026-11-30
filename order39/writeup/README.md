# Drafts for the 3^9 part of the addendum

These are working drafts of the text that will go into `order38/addendum_v2/order39.tex` when the campaign ends
(the user asked for the addendum to be amended at the end, with the results of the computation). They are kept
here so that they survive a restart of the session; they are not compiled on their own.

* `results39_draft.tex`: the Results subsection (theorem and table of the groups with systems). Numbers for r3c4
  and r4c4 are provisional while Stage 1a of these families runs.
* `products39_draft.tex`: the direct products among the groups with systems (products and diagonal systems,
  realizability by Proposition p:products of the addendum).
* `flag_draft.tex`: method text for the flag closures (table route for blocks of dimension 5, product route).

Sources of the numbers: `validation/r4c4_products/results.txt`, `validation/r6c3_52310/results.txt`,
`validation/systems_invariants/invariants.out`, the README progress log.

Open numbers for the final text:

* "Large candidates in Stage 1a" (order39.tex, the paragraph with `\red{??}`): the groups decided in Stage 1a with
  Aut(E) of large candidates not computed (`scripts/cheap_defer.g`; their lines contain "Aut(E) not computed").
  On 30 November: 13 (12 in `data/stage1a/r3c5_reruns.txt`, the descendants of 3^8#239230 and #239231; 1 in
  `data/stage1a/q9302_reruns.txt`, q9302.1073); none in the r3c4/r4c4 units of this session or in the helper data.
  To be counted again at the end (`grep -c "Aut(E) not computed"` over `data/stage1a` and `data/helpers`, `zcat` for
  the unit files).
* r2c8.3: the realizable systems among the seven (expected: two, the analogues of F(PGU_3(8):2) and F(2F4(8)) of
  the 3^5 case, i.e. F(PGL_3(q):2) with 3^4 || q-1 and F(2F4(2^27)); the other five exotic as for 243#26). The
  paper of Diaz-Ruiz-Viruel cannot be downloaded here (arxiv.org is outside the network policy); the argument has to
  be written as in the 3^8 report.
