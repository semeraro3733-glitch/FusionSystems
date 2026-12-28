# Results in progress

One working note for each order that is not yet in the [paper](../addendum/README.md).

| note | groups with fusion systems | fusion systems | exotic | state |
|---|--:|--:|--:|---|
| **Order 5^8**: [`order_5_8.pdf`](order_5_8.pdf), [`order_5_8.tex`](order_5_8.tex) | 8 | 1 030 | 954 | complete; the repetition of the computation with the final version of the programs is finished |
| **Order 7^7**: [`order_7_7.pdf`](order_7_7.pdf), [`order_7_7.tex`](order_7_7.tex) | 2 | 219 | 191 | all groups have been treated; the computation is being repeated with the final version of the programs |

Each note begins with the state of the work, and then has the form of a section of the paper: the theorem with the list of the groups, a description of the fusion systems on each group with tables, and a short
account of the computation.  As in the paper, blue passages are for the authors: `[Your words: ...]`, `[Query: ...]`, `[check]`.

The notes are self-contained files with the preamble and the macros of the paper:

```bash
cd writing/in_progress && pdflatex order_5_8 && pdflatex order_5_8 && pdflatex order_5_8
```

Numbers such as "Proposition 2.1" with the reference [Add] refer to the paper; the first lines of each note list the labels behind them, in case the numbers change.  How a finished note is moved into the
paper is described in [`../README.md`](../README.md).

The fusion systems themselves, with generators, are in [`results/5_8`](../../results/5_8/README.md) and [`results/7_7`](../../results/7_7/README.md).
The theory with all proofs, the programs and the logs are in [`computations/order58`](../../computations/order58/README.md) and [`computations/order77`](../../computations/order77/README.md).
