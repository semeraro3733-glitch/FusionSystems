# The groups of order 3^9: a self-contained paper

`addendum_39.tex` (`addendum_39.pdf`, 23 pages) describes all saturated fusion systems F
with O_3(F) = 1 and O^3(F) = F on the groups of order 3^9.  It is a separate paper, in the
format of the addendum for the orders 3^8, 5^7 and 7^6 (`../../order38/addendum_v3`): one
file, with all tables and the bibliography inline, to be compiled by
`pdflatex addendum_39.tex` (three times).  It is not combined with that addendum.

| order | groups | groups with fusion systems | fusion systems | realizable | exotic |
|-------|--------|----------------------------|----------------|------------|--------|
| 3^9 | 5 937 876 645 | 52 | 734 | 412 | 322 |

The 52 groups:

| kind | groups | fusion systems | exotic | where |
|------|--------|----------------|--------|-------|
| maximal class, SmallGroup(3^9,17595) | 1 | 7 | 5 | 3.1 |
| direct products of two non-abelian groups | 17 | 649 | 263 | 3.7-3.15, 3.19-3.21, 3.23, 3.24 |
| Sylow 3-subgroups of Omega_7(3), PSp_6(3), PSL_5(19), PSL_3(27) | 4 | 15 | 0 | 3.4-3.6, 3.22 |
| fibre products of a group of order 3^5 with itself | 5 | 25 | 16 | 3.2, 3.3, 3.16, 3.17 |
| the family S(a,b,c) | 25 | 38 | 38 | 3.18 |

## Correction (27 December 2026)

The group S(w^2,1,-1) of the family S(a,b,c) (file `p9.86644`) is not new: it is isomorphic to
C_T(Z_2(T)), T a Sylow 3-subgroup of the Thompson group Th, and its two fusion systems are those of
M. van Beek, Exotic fusion systems related to sporadic simple groups, Theorem D (arXiv:2201.01790).
The text of 26 December did not say this.  The introduction with its table of the groups, Section 3.18
and the list of checks in Section 4 do now; the computation is in `../validation/paper39/thompson`.  The numbers 52, 734 and 322 do not change.
The family S(a,b,c) itself is part of a family for all q = p^a > p, p odd: see `../../families`.

## State of the text (27 December 2026)

The file is a first complete draft for the authors to edit, with the same marks as in
`../../order38/addendum_v3`:

* text in blue and bold, `\blue{\textbf{...}}`, is optional: to approve (remove the
  wrapper), rewrite or delete;
* blue bullets `[Your words: ...]` mark places kept for the authors' own words;
* `[Query: ...]` and `[check]` mark points on which clarification is needed, among
  them the bibliography entries written from memory.

Four passages are taken over from `addendum_v3` without changes (the preamble and the
authors, Lemma 2.3, the table of the fusion systems on the factors of order at most 3^5,
and the list of the pairs of index 2 for these factors); comments in the file say where.  If
the two papers are combined, these are the places where they overlap.

## The names of the groups

28 of the 52 groups have a number in the library GRPS39 of D. Burrell, which is used as in
SmallGroup(3^9,i).  The other 24 (the 21 groups S(a,1,c) and the three groups of 3-class 2)
are descendants of parents whose descendants the library does not contain.  Table 1 and
Table 12 of the paper give, for all 52 groups, the name of the file with the fusion systems
in `../data/systems`.

## Checks

`python3 -I check_addendum_39.py` checks, after editing, that

1. the numbers of groups and fusion systems in Theorem 1.1 are 52, 734 and 322, and agree,
   group by group, with the stored fusion systems (`../data/systems`); the invariants of
   the groups in Theorem 1.1 and Table 1 are those computed by GAP, and the numbers in GRPS39 belong
   to descendants of the given parents;
2. the automizers in all tables of fusion systems are, row by row, those of the stored
   fusion systems (compared by their numbers in the library of small groups);
3. the numbers and index sets in the sections on the direct products, the tables of the
   fusion systems on the factors, the lists of pairs F' < F and Theorem 1.1 agree with each other;
4. the names of the files for the groups S(a,1,c) are those of the isomorphism tests;
5. the tables of Section 4 add up, and agree with each other and with the progress tables
   of `../README.md`;
6. every row of every table is one line, and the last two columns of the tables of
   fusion systems are Out_F(S) and Example(s);
7. citations and bibliography, references and labels match;
8. the passages which are taken over from `addendum_v3` are still the same there (only a
   note, if not);
9. the tables are printed in the order of their numbers.

It also counts the blue passages which are left.  The GAP computations behind the
tables are in `../validation/paper39` (see the README there).

## What the result rests on

About 21.9 million of the groups were treated one by one.  The others are excluded by
arguments (Section 4 of the paper), whose proofs are in the notes of this repository:

* 3-class 2: `../pclass2/notes.md`;
* the descendants of SmallGroup(3^6,122): `../r3c3_122/notes.md`;
* 3-class 3 with four or five generators: `../validation/r4c3_425/notes.md`,
  `../validation/r4c3_big/notes.md`, `../validation/c3gen/notes.md`, `../validation/c3p3/notes.md`.

Section 4 states Theorem 4.1 and the main steps, but these longer proofs are not in the
paper; a query in Section 4 asks whether they should become an appendix.
