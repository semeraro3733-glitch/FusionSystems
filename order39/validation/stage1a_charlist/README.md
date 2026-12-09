# A faster FS38_CharList in the lazy Stage 1a (9 December 2026)

`FS38_CharList(X)` (order38/scripts/reduce.g) lists characteristic subgroups of `X`: the centre, the Frattini subgroup,
the derived subgroup, `Agemo_1`, `gamma_3`, `Z_{c-1}` (the second term of the upper central series), `Omega_1(Z)`,
`Z(Phi)` and `C_X(X')`, then one closure pass with intersections and products. Stage 1a uses the list in the order
test and in the chain of characteristic subgroups. On the q425 sample it was the largest single item of the `chain`
timer: 21.7 s for the 1242 candidates `E` of the 115 groups that reach the test.

Since 16:05 UTC `scripts/stage1a_lazy.g` installs a faster version of the same function. It returns **the same subgroups
in the same order**, so every later step and every output line is unchanged.

## What changed

1. **Class shortcuts.** The library computes the upper central series and `Agemo_1` by general methods. For a
   3-group `X` of class `c` the new code uses:
   * `c <= 2`: `Z_{c-1} = Z(X)` and `C_X(X') = X`, since `X' <= Z(X)`. `Agemo_1(X)` is the normal closure `K` of the
     cubes of a pcgs. Indeed `K <= Agemo_1(X)`, and `X/K` has class at most 2 < 3, so it is regular. It is generated
     by elements of order dividing 3, so `Omega_1(X/K) = X/K` has exponent 3, and therefore `Agemo_1(X) <= K`.
   * `c = 3`: `Z_2` is the preimage of `Z(X/Z(X))` under one natural homomorphism.
   * `c >= 3`: `C_X(X')` is the intersection of the centralizers of a minimal generating set of `X'`.
   * `c >= 4`: the library upper central series, as before.

   Everything else is computed as in reduce.g, and the list is built in the same order, with the same filters and the
   same closure pass.
2. **Presentation store.** The key of `X` is `[ |X|, CodePcgs(c) ]` with `c` the canonical pcgs of `X`. Two
   subgroups with the same key have the same pc presentation on `c` and `c'`, so `c_i -> c'_i` is an isomorphism.
   `FS38_CharList` commutes with isomorphisms (every subgroup in it is defined from `X` alone, and the
   duplicate-removal and closure steps compare subgroups only with each other). So the stored list, kept as exponent
   vectors relative to `c`, is rebuilt for `X'` on `c'`. A key that differs only loses a hit, never changes a result.
   The store holds at most `FS39_FC_MAX = 20000` presentations per process and is emptied when full. On the q425
   sample it held 720 presentations in 1.2 MB (mem_q425.txt), about 1.7 KB each, so about 35 MB at the limit.

The switch is `FS39_LZ_CHARLIST`:

* `true` (default): the new function with the store;
* `false`: the function of reduce.g, as before;
* `"verify"`: both are computed for every call, and an error is raised if the two lists differ in any position.

The new function replaces `FS39_EC_CharListOrig` when scripts/stage1a_cache.g has been read (its one-place memo stays
in front), and otherwise replaces `FS38_CharList`. Groups that are not pc 3-groups go to the old function.

## Checks (all in verify mode, so every call compared the two lists)

| run | groups | calls | store hits | compared | result |
|---|---|---|---|---|---|
| q425 sample (validation/stage1a_lazy/e34ab_q425_in.txt) | 120 | 1357 | 637 | 1357 | 120 lines identical to the reference |
| p9, 2187#9134, lines 41-80 of validation/c3gen/res9x_2187_9134.txt | 40 | 160 | 68 | 160 | identical to validation/pattern32_fast/time_9134_new.txt |
| p9, 2187#6010, lines 101-130 of validation/c3gen/res9x_2187_6010.txt | 30 | 284 | 17 | 284 | identical to validation/pattern32_fast/time_6010_new.txt |
| positive control (validation/stage1a_lazy/check_lz.g) | 15 with systems | | | | 0 errors, 742 essentials among the candidates; the same 20 lines as validation/stage1a_lazy/cl_e34.txt apart from times |

Lines are compared after removing the times. The outputs are verify_q425.txt, verify_9134.txt, verify_6010.txt
and control_verify.txt.

## Timing

The installed point-test version (scripts/stage1a_lazy.g of 15:18 UTC) and the new file were run on the q425 sample
at the same time, under the same load (about 24 on 4 cores):

| | total | `chain` timer |
|---|---|---|
| before (time_q425_old.txt) | 94.6 s | 35.3 s |
| after, `FS39_LZ_CHARLIST = true` (time_q425_new.txt) | 84.2 s | 25.4 s |

That is 11% less in total and 28% less in the `chain` timer, with the same 120 lines.

A separate micro-bench on the 1242 captured candidates of the sample, each as a fresh subgroup without stored
attributes, took 21.7 s with the old function, 10.5 s with the class shortcuts alone and 6.6 s with the shortcuts and
the store (637 hits). It gave identical lists for all 1242 candidates. (The bench used scratch prototypes of the
same two functions and is not kept; the verify-mode runs above are the check of the installed code.)

## Files

* q425fc.g: driver for the q425 sample, appending the counters of the store (`# FC`).
* fc9.g: driver for a range of p9 groups (Stage 1a and the prefilter, as in run9s.sh).
* verify_q425.txt, verify_9134.txt, verify_6010.txt, control_verify.txt: the verify-mode runs.
* time_q425_old.txt, time_q425_new.txt: the timing pair.
* q425mem.g, mem_q425.txt: the q425 sample once more, with the size of the store at the end (`# FCmem`).

The commands, from the order39 directory (add `-c 'FS39_LZ_CHARLIST := "verify";'` for verify mode):

```
gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g validation/r4c3_425/unit425b.g \
    -c 'QA_IN := "validation/stage1a_lazy/e34ab_q425_in.txt"; QA_OUT := "out";' validation/stage1a_charlist/q425fc.g
gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g -c 'PORD := 2187; PID := 9134;' \
    validation/c3gen/stage9.g validation/c3gen/stage9b.g \
    -c 'AB_LZFILE := "scripts/stage1a_lazy.g"; AB_R := "validation/c3gen/res9x_2187_9134.txt"; AB_FIRST := 41; AB_LAST := 80; AB_OUT := "out9134"; AB_OFF := 0;' \
    validation/stage1a_charlist/fc9.g
gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g \
    -c 'CL_FILE := "scripts/stage1a_lazy.g"; CL_OUT := "control.txt";' validation/stage1a_lazy/check_lz.g
```
