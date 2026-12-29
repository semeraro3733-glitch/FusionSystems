# Saturated fusion systems on p-groups of small order

This repository contains lists of saturated fusion systems on finite *p*-groups of small order, the paper that describes them, a GAP
package for computations with fusion systems, and all programs and logs of the classifications.  It continues

> C. Parker and J. Semeraro, *Algorithms for fusion systems with applications to p-groups of small order*, Math. Comp. **90** (2021), 2415–2461,

where the orders 3^4 to 3^7, 5^4 to 5^6, 7^4 and 7^5 were treated.

## Results

For every group S of the following orders all saturated fusion systems F on S with O_p(F) = 1 and O^p(F) = F have been determined up to
isomorphism, and for each of them it has been decided whether it is the fusion system of a finite group or *exotic*, and which of the exotic ones are *simple*.

| order | groups of this order | groups with such fusion systems | fusion systems | of finite groups | exotic | simple exotic | |
|---|--:|--:|--:|--:|--:|--:|---|
| 3^8 | 1 396 077 | 16 | 305 | 101 | **204** | **13** | [list](results/3_8/README.md) |
| 3^9 | 5 937 876 645 | 52 | 734 | 412 | **322** | **26** | [list](results/3_9/README.md) |
| 5^7 | 34 297 | 9 | 147 | 36 | **111** | **15** | [list](results/5_7/README.md) |
| 5^8 | not known | 8 | 1 030 | 76 | **954** | **26** | [list](results/5_8/README.md) |
| 7^6 | 860 | 6 | 273 | 124 | **149** | **51** | [list](results/7_6/README.md) |
| 7^7 | 113 147 | 2 | 219 | 28 | **191** | **60** | [list](results/7_7/README.md) |

The smaller orders are treated in the article of Parker and Semeraro, and the order p^3 in one of A. Ruiz and A. Viruel (Math. Z. 248, 2004).  Those fusion systems were computed again, with the same
result, and they are stored here in the same form.  So this repository contains all such fusion systems on groups of order at most 3^9, 5^8 and 7^7, for p = 3, 5 and 7.  Their numbers (all / exotic / simple exotic):

| | p^3 | p^4 | p^5 | p^6 | p^7 | p^8 | p^9 |
|---|---|---|---|---|---|---|---|
| p = 3 | [4](results/3_3/README.md) / 0 / **0** | [15](results/3_4/README.md) / 8 / **4** | [16](results/3_5/README.md) / 8 / **7** | [70](results/3_6/README.md) / 12 / **8** | [88](results/3_7/README.md) / 45 / **5** | [305](results/3_8/README.md) / 204 / **13** | [734](results/3_9/README.md) / 322 / **26** |
| p = 5 | [3](results/5_3/README.md) / 0 / **0** | [30](results/5_4/README.md) / 24 / **10** | [58](results/5_5/README.md) / 55 / **45** | [102](results/5_6/README.md) / 54 / **23** | [147](results/5_7/README.md) / 111 / **15** | [1 030](results/5_8/README.md) / 954 / **26** | |
| p = 7 | [13](results/7_3/README.md) / 3 / **2** | [8](results/7_4/README.md) / 6 / **2** | [11](results/7_5/README.md) / 11 / **6** | [273](results/7_6/README.md) / 149 / **51** | [219](results/7_7/README.md) / 191 / **60** | | |

The fusion systems of the six new orders live on very few groups, and most of them on direct products:

| type of the group | groups | fusion systems | exotic | simple exotic |
|---|--:|--:|--:|--:|
| direct products of smaller non-abelian groups | 30 | 2 219 | **1 543** | 0 |
| maximal class | 18 | 267 | **250** | **152** |
| members of the two infinite families of the paper (see below) | 31 | 117 | **107** | **32** |
| five fibre products of order 3^9 | 5 | 25 | **16** | 0 |
| Sylow subgroups of Alt(30) and Alt(35) for p = 5 and of PSL_5(19) for p = 3 | 3 | 46 | **15** | **7** |
| Sylow p-subgroups of six other groups of Lie type in characteristic p | 6 | 34 | 0 | 0 |
| together | 93 | 2 708 | **1 931** | **191** |

Only 191 of the 1 931 exotic fusion systems are simple.  They are listed in Table 3 on page 3 of the [paper](writing/addendum/addendum.pdf),
with the papers in which the groups were considered before.  As far as we know, 22 of them are new: one on each of 20 groups of order 3^9, and
two on a group of order 5^8.  Of the other exotic fusion systems, 348 are direct products of two smaller simple fusion systems, and the
remaining 1 392 have a proper normal subsystem of index prime to p.

All but one of the 22 new simple fusion systems belong to two infinite families of exotic fusion systems, for all odd primes p and all powers
q > p of p (p at least 5 for the second family), with one class of essential subgroups E on which SL_2(q) acts.  They are constructed in the paper; [`results/3_10`](results/3_10/README.md)
contains the members of the first family of order 3^10.  The two families are complete: every saturated fusion system F on S with O_p(F) = 1, in which every essential
subgroup E is abelian and not normal in S and |N_S(E)/E| > p, belongs to one of them, apart from seven fusion systems on two groups of order 5^8.

The order 3^10 is in progress: [`computations/order310`](computations/order310/README.md) contains a proof that only the groups of some explicit lists have to be considered, and the state of the computation.

## Where to find what

| you want to | look here |
|---|---|
| read the results | **[`writing/addendum/addendum.pdf`](writing/addendum/addendum.pdf)**: first the summary, the groups and the tables of the fusion systems, order by order; then the proofs and the computations |
| look up the fusion systems on one group, or load them into GAP | [`results/`](results/README.md) |
| search all fusion systems, exotic or not | [`results/index.tsv`](results/index.tsv), a table with one line for each of them |
| compute with fusion systems in GAP | [`gap/pkg/FusionSystems`](gap/pkg/FusionSystems/README.md), the GAP package |
| compute with fusion systems in MAGMA | [`magma/`](magma/README.md) |
| check how the classifications were carried out | [`computations/`](computations/README.md), one folder for each order |
| find an older version of a paper or program | [`archive/`](archive/README.md) |

## Loading a fusion system

With GAP 4.12 or later and its standard packages, in a clone of this repository:

```bash
gap -l ";$PWD/gap"
```

```gap
gap> Read( "results/load.g" );
gap> r := FusionResults( "5_7", "1287" );;     # SmallGroup( 5^7, 1287 )
gap> r.number;  r.descriptions[1];
5
"|Out_F(S)| = 4 (C4); essentials: 5^2 [1 S-class(es), N:E=5, Out_F(E) = SL(2,5) of order 120]"
gap> F := FusionResult( "5_7", "1287", 1 );;   # the first of the five fusion systems on this group
gap> IsSaturated( F );  IsOpFTrivial( F );
true
true
```

## Comments and corrections

Please open an issue.  If you use the lists or the programs, please cite the paper above and this repository.  The GAP package may be
distributed under the GNU General Public License, version 2 or later.
