# Cyclic Out_S(P) of order 9 on P/Phi(P) (23 November 2026)

`FS39_CyclicJordanExcluded` (`scripts/transvection.g`, used by the Stage 2 candidate hook of
`scripts/tables27.g` when `FS39_USE_CYCLIC9` is true, the default from 14:50 UTC): a candidate P that
is not elementary abelian, with Out_S(P) cyclic of order 9 and P/Phi(P) of dimension at most 6, is not
essential unless the dimension is 6 and a generator of Out_S(P) acts on P/Phi(P) as a single Jordan
block (Lemma l:c9 of the addendum, applied to the faithful action of Out_F(P) on P/Phi(P); the kernel
of Aut(P) -> GL(P/Phi(P)) is a 3-group and O_3(Out_F(P)) = 1).

`check.txt` (`cyclic9_check.g`): on the 18 groups with fusion systems used for the checks of the U-test
no Stage 1a candidate has type C9, so the test never applies there.  On r3c5.3034 and r3c5.3076 it
excludes the class of order 3^7 (P = 3^{1+4}_+ x 3^2, Out_S(P) acting as J_5 + J_1), whose automizer
candidates had exceeded 7 GB; Stage 2 then takes 32 s for each, 0 systems.
