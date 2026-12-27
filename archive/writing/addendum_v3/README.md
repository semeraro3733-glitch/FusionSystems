# Addendum for the orders 3^8, 5^7 and 7^6: the self-contained version

`addendum_v3.tex` (`addendum_v3.pdf`, 24 pages) is the addendum to

> C. Parker and J. Semeraro, *Algorithms for fusion systems with applications to
> p-groups of small order*, Math. Comp. 90 (2021), 2415-2461

for the groups of order 3^8, 5^7 and 7^6, written as a single file: all tables and the
bibliography are inline, and nothing else is needed to compile it
(`pdflatex addendum_v3.tex`, three times).  It describes all saturated fusion systems F
with O_p(F) = 1 and O^p(F) = F on these groups,

| order | groups | groups with fusion systems | fusion systems | realizable | exotic |
|-------|--------|----------------------------|----------------|------------|--------|
| 3^8 | 1 396 077 | 16 | 305 | 101 | 204 |
| 5^7 | 34 297 | 9 | 147 | 36 | 111 |
| 7^6 | 860 | 6 | 273 | 124 | 149 |

with a finite group realizing each of the realizable ones.  The groups of order 3^9
are only mentioned as work in progress; the interim results for them are in
`../addendum_v2` and `../../order39`.

## State of the text (21 December 2026)

The file is a draft for the authors to edit.  In it

* text in blue and bold, `\blue{\textbf{...}}`, is optional: to approve (remove the
  wrapper), rewrite or delete;
* blue bullets `[Your words: ...]` mark places kept for the authors' own words;
* `[Query: ...]` and `[check]` mark points on which clarification is needed, among
  them the bibliography entries written from memory.

## The direct products

Ten of the 31 groups are direct products of two non-abelian groups (eight of order
3^8, SmallGroup(5^7,32953) and SmallGroup(7^6,262)), and they carry 506 of the 725
fusion systems.  As in A.5.9, A.5.12 and A.6.4-A.6.6 of the original paper, these fusion systems are
not listed in tables: they are described by their constituents, the fusion systems
on the two factors (Section 2.2 of the file: products, diagonal fusion systems,
fusion systems of wreath type), and for each group the text gives the fusion systems
on the factors, the pairs F' < F which are used, and the numbers of fusion systems
of each kind.  Only the six fusion systems on a Sylow 3-subgroup of Alt(18) which
are not built from the factors have a table.

The individual lists, with all automizers, are the generated tables
`../addendum_v2/tables/prod_*.tex` (order 3^8), `../addendum_v2/tables57/prod_32953.tex`
and `../addendum_v2/tables76/prod_262_*.tex`; they were part of the text in the
version of 20 December (commit 919e919c).  `check_addendum_v3.py` verifies that the
description in the text gives exactly these 506 fusion systems, with the same
realizable ones.

## Checks

`python3 -I check_addendum_v3.py` checks, after editing, that

1. the rows of the 18 tables which have a generated counterpart are still those of
   the generated tables (`../addendum_v2/tables`, `tables76`, and the tables of the
   groups of maximal class and of SmallGroup(5^7,23224) in
   `../addendum_v2/addendum_v2.tex`), up to the order of the columns;
2. the description of the fusion systems on the direct products agrees with the
   generated tables (see above), and the numbers and index sets in the text, the
   table of the fusion systems on the factors and the lists of pairs F' < F agree
   with this description;
3. the numbers in Theorems 1.1, 1.2 and 1.3 agree with the tables and with the
   description of the direct products, group by group and in total;
4. every row of every table is one line, and the last two columns of the tables of
   fusion systems are Out_F(S) and Example(s);
5. citations and bibliography match;
6. the tables are printed in the order of their numbers.

It also counts the blue passages which are left.

## The tables

The columns are in the order of the original paper: for the groups of maximal
class and the groups (p wr p) x p the abelian subgroup A of index p first, if
there is one, then the subgroups V_i, then the subgroups E_i; for the groups of
Lie type the unipotent radicals in the order of their names; then Out_F(S) and
the examples.  With respect to the generated tables and to `../addendum_v2`:

* SmallGroup(5^7,1287): the columns are A = gamma_1(S), V_0, E_0 (there V_0, E_0,
  gamma_1);
* SmallGroup(5^7,23224): the subgroups called E and Q there are V_0 and E_0 here,
  as for the Sylow 3-subgroups of Alt(12) and Alt(15) in the original paper, and
  the columns are A, V_0, E_0 (there A, Q, E);
* the table of the fusion systems on 7^{1+2}_+ has Out_F(S) after the essential
  subgroups;
* SmallGroup(7^6,773): the unipotent radicals called E_1, E_2, E_3 there are Q_1,
  Q_2, Q_3 here, as for PSL_4(3) in the original paper (A.5.7);
* SmallGroup(7^6,780): the columns are Q = 7^4 and R = 7^{1+4}_+, in this order
  (there E_2 and E_1, in the other order), as for PSU_4(3) in the original paper
  (A.5.8);
* SmallGroup(7^6,807): the unipotent radicals called E_1 and E_2 there are Q and
  R here, as for G_2(5) in the original paper (A.5.26);
* the six groups M', M_f of order 5^7 share one table with one row;
* the exotic fusion systems of Diaz, Ruiz and Viruel are called F_DRV(3^8,i), as
  in the original paper;
* in the tables of Theorems 1.1, 1.2 and 1.3 every group has one line (set in
  9pt), and the direct products are W x X and X x Y (there X x W and Y x X).

## Changes with respect to `../addendum_v2`

* No section on the order 3^9.
* The fusion systems on SmallGroup(7^6,794) are listed in full, and the Example
  column is complete (PSL_7(8) and its extensions, Proposition 5.1); the
  realizable fusion systems on the direct products are those with realizable
  constituents (Proposition 2.1).
* Proposition 2.1 is stated in two parts.  The earlier form, "a fusion system built
  from the factors is realizable if and only if its constituents are", needs that a
  pair F' < F of realizable constituents is realized by a group and a normal
  subgroup of it; this holds in all cases which occur, and is now said.
* The three theorems have a column "# exotic".
* SmallGroup(7^6,794) is identified as the Blackburn group B(7,6;0,0,0,0).
* New in the text: the classification for the order 2^10 (arXiv:2612.12978), the
  infinite family of *Twisted polynomial p-groups and a family of simple exotic fusion
  systems*, the q-pearls of van Beek and Gautam, and the reference to this
  repository.

## Layout

Short tables stand in the text (`\placetable{...}`; if there is no room on the page,
a new page is started), long tables are printed at the top of the next page
(`\afterpage{...}`); see the comment in the preamble.  With this, the tables are
numbered in the order in which they are printed, wherever the page breaks fall.
There are no landscape pages any more.
