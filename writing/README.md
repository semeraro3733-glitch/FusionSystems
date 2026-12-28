# Writing

| folder | |
|---|---|
| [`addendum/`](addendum/README.md) | **The paper**: one document with all complete results (orders 3^8, 3^9, 5^7, 5^8, 7^6 and 7^7, and two infinite families of exotic fusion systems).  Start with [`addendum.pdf`](addendum/addendum.pdf). |
| [`in_progress/`](in_progress/README.md) | **Results in progress**: the place for working notes on orders that are not finished, one file for each order.  When an order is finished, its note becomes a section of the paper.  At the moment there is none. |

Earlier versions, and the separate papers and notes from which the present paper was put together, are in [`../archive/writing`](../archive/README.md).
Please edit only the files in this folder.

## Moving a finished order into the paper

The notes use the same preamble, macros and format of the tables as `addendum/addendum.tex`, so that a section can be copied as it is:

1. the theorem with the table of the groups goes to Section 2, next to the theorems of the other orders;
2. the tables of the fusion systems become a new section in Part 1, and the proofs a new subsection of the section on the proofs in Part 2;
3. the numbers of groups go into the tables of the section on the computation, and the new references into the bibliography;
4. the numbers in the title, the abstract, the Main Result, the two tables of the introduction and the section on direct products are updated;
5. `results/<order>` is completed, and the new order is added to `addendum/check_addendum.py` and `../results/build/make_readmes.py`.
