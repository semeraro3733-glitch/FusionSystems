# Addendum for the orders 3^8, 5^7 and 7^6: the self-contained version

`addendum_v3.tex` (`addendum_v3.pdf`, 34 pages) is the addendum to

> C. Parker and J. Semeraro, *Algorithms for fusion systems with applications to
> p-groups of small order*, Math. Comp. 90 (2021), 2415-2461

for the groups of order 3^8, 5^7 and 7^6, written as a single file: all tables and the
bibliography are inline, and nothing else is needed to compile it
(`pdflatex addendum_v3.tex`, three times).  It lists all saturated fusion systems F
with O_p(F) = 1 and O^p(F) = F on these groups,

| order | groups | groups with fusion systems | fusion systems | realizable | exotic |
|-------|--------|----------------------------|----------------|------------|--------|
| 3^8 | 1 396 077 | 16 | 305 | 101 | 204 |
| 5^7 | 34 297 | 9 | 147 | 36 | 111 |
| 7^6 | 860 | 6 | 273 | 124 | 149 |

with a finite group realizing each of the realizable ones.  The groups of order 3^9
are only mentioned as work in progress; the interim results for them are in
`../addendum_v2` and `../../order39`.

## State of the text (20 December 2026)

The file is a draft for the authors to edit.  In it

* text in blue and bold, `\blue{\textbf{...}}`, is optional: to approve (remove the
  wrapper), rewrite or delete;
* blue bullets `[Your words: ...]` mark places kept for the authors' own words;
* `[Query: ...]` and `[check]` mark points on which clarification is needed, among
  them the bibliography entries written from memory.

`python3 -I check_addendum_v3.py` checks, after editing, that the rows of the tables
are still those of the generated tables, that the numbers in Theorems 1.1, 1.2 and
1.3 agree with the tables, that citations and bibliography match, and that the
tables are printed in the order of their numbers; it also counts the blue passages
which are left.

## Where the tables come from

The rows of the tables are copies of

* `../addendum_v2/tables/*.tex` for the order 3^8
  (`../scripts/addendum_v2_tables.py`),
* `../addendum_v2/tables57/prod_32953.tex` (`../../order57/scripts/addendum_tables.py`)
  and the table of SmallGroup(5^7,23224) in `../addendum_v2/addendum_v2.tex`,
* `../addendum_v2/tables76/*.tex` for the order 7^6
  (`../../order76/scripts/addendum_tables.py`),

and the small tables for the groups of maximal class are those of
`../addendum_v2/addendum_v2.tex`.  The 107 fusion systems on SmallGroup(5^7,32953)
are set in two blocks side by side.

## Changes with respect to `../addendum_v2`

* No section on the order 3^9.
* Every fusion system is listed: the full tables for the eight direct products of
  order 3^8, for SmallGroup(5^7,32953) and for SmallGroup(7^6,262) and
  SmallGroup(7^6,794) are part of the text.
* The Example column of the tables for SmallGroup(7^6,262) and SmallGroup(7^6,794)
  is complete (no question marks): the groups of Proposition 2.1(2), and PSL_7(8)
  and its extensions (Proposition 5.1).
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

Short tables stand in the text (`\placetable{...}`), long tables are printed at the
top of the next page and wide tables on landscape pages after the current page
(`\afterpage{...}`); see the comment in the preamble.  With this, the tables are
numbered in the order in which they are printed, wherever the page breaks fall.
