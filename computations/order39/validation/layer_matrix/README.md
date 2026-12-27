# The tests of FS38_LayerClosures before the quotient Out(P)/O_3 (29 November 2026)

`scripts/layer_matrix.g` overrides FS38_LayerClosures (`../order38/scripts/layer_closures.g`). The
header of the file has the argument; in short:

* The original forms the abstract quotient Out(P)/R, R = O_3(Out(P)), and only then tests whether the
  action phi on the layers of P/Phi(P) is faithful on it and onto GL(k,3) x GL(n-k,3). If not, it
  returns fail and FS39_FlagClosures, which uses the block matrices of phi and never forms the
  quotient, takes over.
* The override computes phi(Out(P)) from the block matrices of the generators of Out(P) first.
  * If phi(Out(P)) is the full product, phi(R) is trivial (GL(k,3) x GL(n-k,3) has no non-trivial
    normal 3-subgroup), and the original test for faithfulness becomes |phi(Out(P))| |R| = |Out(P)|.
  * If phi(Out(P)) is not the full product, the original fails as well.
* So the override returns fail exactly when the original does, and otherwise calls the original.

## Why

Five r6c3 groups (52310, 52314, 52333, 79036, 83518) stalled in the setup of Stage 2, under both
random seeds. The cause was the quotient Out(P)/O_3 for a class of order 3^8:
* r6c3.83518: Out(P) as a permutation group of degree 26244, |Out(P)| = 2^12 3^19 5,
  |O_3| = 3^16, |Out(P)/O_3| = 552960 = 2^12 3^3 5;
* the quotient took 204 s in one run and more than 800 s of CPU in others (it depends on the random
  sources);
* the layer action is not the full product for these classes (|GL(2,3) x GL(4,3)| = 1.16 * 10^9).
Without the override, the seed-1 rerun of r6c3.79036 passed the class after about an hour, then
reached the memory limit of 4 GB.

## Check

Six finished r6c3 groups were run again with the override, with the seed 1 as in production
(`run_scratch.g`, in a scratch directory):
* r6c3.78503, .78504, .78530, .78543, .78544 and .78545;
* each has one class through the full product of FS38_LayerClosures, one class with "not the full
  product", and one class through FS39_FlagClosures.

* `results6.txt`: the same results (0 systems, complete) for all six.
* `closure_lines_production.txt`, `closure_lines_layer_matrix.txt`: the 18 lines of
  FS38_LayerClosures and FS39_FlagClosures without their times, identical. The closures of the
  product and of Out(P) are found in the same numbers.

On in `scripts/stage2.g` (read after `tables27.g`) from 29 November 2026, about 11:00 UTC.
FS39_LAYER_MATRIX := false switches it off.

## The full product (FS39_LAYER_MATRIX_FULL)

r6c3.52310 then stalled at a class whose layer action *is* the full product:
* |Out(P)| = 3.3 * 10^20 and |O_3| = 3^15, with Out(P)/O_3 = GL(2,3) x GL(5,3);
* the override handed it to the original, which formed the abstract quotient and did not finish.

In that case phi(R) = 1 and ker(phi) = R, so phi itself is a natural homomorphism onto Out(P)/R. With
FS39_LAYER_MATRIX_FULL the override does the steps of the original with phi in place of the abstract
quotient:
* Gbar is the matrix group, and the map psi of the original is the identity;
* the same CC_ProductClosures, FS39_FlagLift (or FS_LiftClosures) and FS_DedupConjugates are applied,
  as in FS39_FlagClosures, which has always used the matrices of the layer action.

Check on the same six groups (`results6_full.txt`, `closure_lines_layer_matrix_full.txt`): the same
results, and the same 18 closure lines. The six full-product lines ("2 closures of the product, 2
closures of Out(P)") now come from the new branch. On from about 12:30 UTC.
