# The paper

[`addendum.pdf`](addendum.pdf): *Saturated fusion systems on groups of order 3^8, 3^9, 5^7, 5^8, 7^6 and 7^7: an addendum to "Algorithms for fusion systems with
applications to p-groups of small order"*.  It contains all complete results of this repository.

| section | |
|---|---|
| 1 | the six theorems with the lists of groups, an outline of the computations, the two families |
| 2 | notation, direct products and fibre products, realizability |
| 3, 4 | the fusion systems on the groups of order 3^8 and 3^9 |
| 5, 6 | the fusion systems on the groups of order 5^7 and 5^8 |
| 7, 8 | the fusion systems on the groups of order 7^6 and 7^7 |
| 9 | the two infinite families of exotic fusion systems, with proofs |
| 10 | the computation: the three stages, the reductions for the orders 3^9, 5^8 and 7^7, checks |

The paper is one self-contained file, `addendum.tex`, with all tables and the bibliography:

```bash
cd writing/addendum && pdflatex addendum && pdflatex addendum && pdflatex addendum
```

## Marks for the authors

The text is complete, but passages in blue still need a decision of the authors: optional sentences, `[Query: ...]` (a question), `[check]` (a bibliographic detail to be confirmed) and
`[Your words: ...]` (a place for a comment that only the authors can make).  In the source they are `\blue{\textbf{...}}`, so a search for `\blue{` finds all of them.

## Checks

```bash
python3 writing/addendum/check_addendum.py
```

compares the tables and numbers of the paper with the data of the computations in a few seconds: every row of the tables of fusion systems, the descriptions of the direct products by their
constituents, the numbers in the theorems, the tables of Section 10, the files in `results/`, and the form of the file (references, citations, order of the tables).  Please run it after
editing.  The formulas of Section 9 are checked by `python3 computations/families/general/check_two_families.py` (half a minute).

## Proofs that are not in the paper

Section 10 leaves out some longer proofs.  They are here:

| statement | proof |
|---|---|
| the fifteen groups of order 3^8 and 5^7 with an elementary abelian direct factor (Section 10.2) | [`archive/writing/paper_3_8/sec_reduction.tex`](../../archive/writing/paper_3_8/sec_reduction.tex), Proposition `prop:1396034`; [`archive/writing/addendum_v2/order57.tex`](../../archive/writing/addendum_v2/order57.tex), Lemma `l:centre5` and Proposition `p:abfactor` |
| the seven groups of order 3^9 with an elementary abelian direct factor (end of Section 10.3) | [`computations/order39/r7c3_notes.md`](../../computations/order39/r7c3_notes.md) for the six groups of rank 7; Lemma 11 of [`computations/order39/pclass2/notes.md`](../../computations/order39/pclass2/notes.md) for UT_3(9) x 3^3 |
| the groups of 3-class 2 (Theorem 10.1) | [`computations/order39/pclass2/notes.md`](../../computations/order39/pclass2/notes.md) |
| the descendants of SmallGroup(3^6,122) (Section 10.5) | [`computations/order39/r3c3_122/notes.md`](../../computations/order39/r3c3_122/notes.md) |
| the groups of 3-class 3 with d(S) = 4, 5 (Section 10.6) | [`computations/order39/validation/r4c3_425/notes.md`](../../computations/order39/validation/r4c3_425/notes.md) and [`computations/order39/validation/q425_u51/notes.md`](../../computations/order39/validation/q425_u51/notes.md) |
| the criteria for p at least 5 and their variants (Theorems 10.5 and 10.6, Section 10.7) | [`computations/order58/THEORY.md`](../../computations/order58/THEORY.md), Section 9 |
| the theorem on direct products (Theorem 10.7) | `THEORY.md`, Section 10 |
| the automorphism of a group of order 5^8 (Proposition 10.8) | `THEORY.md`, Sections 1 to 4 |
| the eleven groups of order 5^8 at the end of Section 10.8 | `THEORY.md`, Sections 9 and 10 (Propositions 16D, 16E, 16H and 16I, Theorem 17) |
| the thirteen fusion systems on a Sylow 5-subgroup of Alt(35) (Proposition 6.4) | `THEORY.md`, Section 11 |

For the order 3^9 these proofs are also written out, with some more detail on the method, in [`archive/writing/addendum_v2/order39.tex`](../../archive/writing/addendum_v2/order39.tex)
(the statements `t:pc2`, `p:r7c3`, `t:122` and `l:zmover` and the text after them).
