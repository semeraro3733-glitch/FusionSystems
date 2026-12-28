# Saturated fusion systems on p-groups of small order

This repository contains lists of saturated fusion systems on finite *p*-groups of small order, the paper that describes them, a GAP
package for computations with fusion systems, and all programs and logs of the classifications.  It continues

> C. Parker and J. Semeraro, *Algorithms for fusion systems with applications to p-groups of small order*, Math. Comp. **90** (2021), 2415–2461,

where the orders 3^4 to 3^7, 5^4 to 5^6, 7^4 and 7^5 were treated.

## Results

For every group S of the following orders all saturated fusion systems F on S with O_p(F) = 1 and O^p(F) = F have been determined up to
isomorphism, and for each of them it has been decided whether it is the fusion system of a finite group or *exotic*.  All orders except 7^7 are complete.

| order | groups of this order | groups with such fusion systems | fusion systems | of finite groups | exotic | |
|---|--:|--:|--:|--:|--:|---|
| 3^8 | 1 396 077 | 16 | 305 | 101 | **204** | [list](results/3_8/README.md) |
| 3^9 | 5 937 876 645 | 52 | 734 | 412 | **322** | [list](results/3_9/README.md) |
| 5^7 | 34 297 | 9 | 147 | 36 | **111** | [list](results/5_7/README.md) |
| 7^6 | 860 | 6 | 273 | 124 | **149** | [list](results/7_6/README.md) |
| 5^8 | not known | 8 | 1 030 | 76 | **954** | [list](results/5_8/README.md), [working note](writing/in_progress/order_5_8.pdf) |
| 7^7 (preliminary) | 113 147 | 2 | 219 | 28 | **191** | [list](results/7_7/README.md), [working note](writing/in_progress/order_7_7.pdf) |

*Preliminary* means: every group has been treated, but the repetition of the computation with the final version of the programs is not finished yet (28 December 2026).

Some of the new exotic fusion systems belong to two infinite families, for all odd primes p and all powers q > p of p (p at least 5 for the
second family), with one class of essential subgroups E on which SL_2(q) acts.  They are constructed in the paper; [`results/3_10`](results/3_10/README.md)
contains the members of the first family of order 3^10.

## Where to find what

| you want to | look here |
|---|---|
| read the results, with proofs | **[`writing/addendum/addendum.pdf`](writing/addendum/addendum.pdf)** |
| look up the fusion systems on one group, or load them into GAP | [`results/`](results/README.md) |
| compute with fusion systems in GAP | [`gap/pkg/FusionSystems`](gap/pkg/FusionSystems/README.md), the GAP package |
| compute with fusion systems in MAGMA | [`magma/`](magma/README.md) |
| check how the classifications were carried out | [`computations/`](computations/README.md), one folder for each order |
| read about the orders 5^8 and 7^7, which are not in the paper yet | [`writing/in_progress/`](writing/in_progress/README.md) |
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
