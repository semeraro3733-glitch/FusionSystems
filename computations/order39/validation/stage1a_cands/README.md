# The last candidates of Stage 1a without the classes of S (9 December 2026)

`FS38_Candidates(S)` (scripts/stage1a_cache.g, from order38/scripts/reduce.g) lists the candidates `C_S(xA/A)` of
Stage 1a along the refined lower central series `S = ser[1] > ... > ser[n] = 1`. For each quotient `Q = S/ser[i]`
(`ser[i] < S'`) it takes the distinct centralizers `C_Q(xb)`, for `xb` of order 3 with `C_Q(xb) <> Q`, from the
conjugacy classes of `Q` and pulls them back to `S`. Since 29 November the quotients are cached by their
presentation (`stage1a_cache.g`), but the last term (`Q = S`) still needed `ConjugacyClasses(S)`. After the faster
`FS38_CharList` (`validation/stage1a_charlist/`), a profile of the q425 sample (120 groups, 75.2 s) had 12.6 s in
`FS38_Candidates`, of which 7.5 s were for the classes of `S`.

Since 16:50 UTC, `scripts/stage1a_lazy.g` computes the last term from the classes of
`Q = S/ser[n-1]`, which are stored by the presentation of `Q`. The classes of `S` are no longer computed.

## The last term from the classes of S/<z>

Let `ser[n-1] = <z>`. It has order 3 and is central. Let `q: S -> Q = S/<z>`.

* Take `x` in `S` whose image `xb` has order 3, and let `D` be the preimage of `C_Q(xb)`. For `d` in `D`, `[x, d]`
  lies in `<z>`, which is central, so `d -> [x, d]` is a homomorphism from `D` to `<z>`. Its kernel is `C_S(x)`,
  because every element that commutes with `x` lies in `D`. Also `C_S(x z^i) = C_S(x)`.
* If `x` commutes with the lifts of the generators of `C_Q(xb)` (and so with `z` and all of `D`), then
  `C_S(x) = D`. Then either `D = S`, which is not a candidate, or `D` is one of the candidates of the step before:
  the preimages of the `C_Q(xb) <> Q` for the class representatives `xb` of `Q`.
* Otherwise `C_S(x)` has index 3 in `D`. Let `d_1, ..., d_m` be an induced pcgs of `D`, `a_i` the exponent of
  `[x, d_i]` in `z`, and `j` the last index with `a_j <> 0`. The elements `d_i d_j^(-a_i/a_j)` (`i <> j`) lie in the
  kernel and have the depths of the `d_i` (`i <> j`). So they generate a subgroup of order `|D|/3`, which is the
  kernel.
* Every candidate of the last term arises this way, up to conjugacy in `S`. Let `y` have order 3 and
  `C_S(y) <> S`. Then `y` is not in `<z>`, and its image is conjugate to a class representative `xb` of `Q`, so
  `y = (x^g) z^i` for the chosen lift `x` of `xb`. Then `C_S(y) = C_S(x)^g`, and `y^3 = (x^3)^g`, so `x` has
  order 3 too. Conversely, every `C_S(x)` found is the centralizer of an element of order 3.

So the new list meets the same `S`-classes of subgroups as the old one, and no others.

The old list, too, depends on the class representatives that GAP chooses. Stage 1a treats candidates up to
conjugacy in `S`. It records the keys of all `S`-conjugates of a candidate and skips any later candidate that is
conjugate to an earlier one. All its tests are invariant under conjugation in `S`.

The new list follows the order of the classes of `Q`. The decision of Stage 1a does not depend on the order of the
candidates; only the notes and the order of the kept candidates do. In every check below the new list had exactly
the same subgroups, in the same order, as the old one.

## Omega_1(S)

Rule (R3') uses `Omega_1(S)` (`FS38_CharListPlus`). `FS39_Omega1` (scripts/stage1a_omega.g) took it from the classes
of `S`. Once `FS38_Candidates` stopped computing those classes, this function computed them by itself: in a first
round of timings `FS38_Candidates` was 6.5 s faster, but the `charS` timer grew by 4.9 s.

The same lifts give `Omega_1(S)`. An element of order 3 lies in `<z>`, or it is `(x^g) z^i` as above with `x` of
order 3. So `Omega_1(S)` is the normal closure of `z` and the lifts `x` of order 3. The new code keeps these lifts
for the group whose candidates it has just computed (`FS39_CL_OmegaMemo`, checked by identity of the group object).
For any other group, `FS39_Omega1` computes `Omega_1(S)` as before.

## The switch

`FS39_LZ_CANDLIFT`, set before scripts/stage1a_lazy.g is read:

* `true` (default): the new last term and `Omega_1(S)`;
* `false`: as before;
* `"verify"`: the old and new lists are both computed, and so are both `Omega_1(S)`. There is an error if the sets
  of subgroups differ, and the old list and order are used. The counters `verified` and `reordered` count the last
  terms with the same and with a different order.

The new function replaces `FS38_Candidates` only when it is the function of scripts/stage1a_cache.g, or this
replacement itself when the file is read again. The classes of `Q` are kept for at most `FS39_CC_MAX = 64`
presentations, as the quotient candidates are.

## Checks (verify mode: both lists and both Omega_1(S) for every group)

| run | groups | last terms (store hits) | same set and order | Omega_1 compared | result |
|---|---|---|---|---|---|
| q425 sample (validation/stage1a_lazy/e34ab_q425_in.txt) | 120 | 115 (87) | 115 | 59 | 120 lines identical to the reference |
| p9, 2187#9134, lines 41-80 of validation/c3gen/res9x_2187_9134.txt | 40 | 40 (27) | 40 | 40 | identical to validation/pattern32_fast/time_9134_new.txt |
| p9, 2187#6010, lines 101-130 of validation/c3gen/res9x_2187_6010.txt | 30 | 30 (10) | 30 | 0 | identical to validation/pattern32_fast/time_6010_new.txt |
| positive control (validation/stage1a_lazy/check_lz.g) | 15 with systems | | | | 0 errors; all 742 essentials are conjugate to kept candidates; the same 20 lines as validation/stage1a_lazy/cl_e34.txt apart from times |

Lines are compared after removing the times. The control driver prints no counters of its own. In verify mode any
difference stops it with an error, and it finished with all its lines.

## Timing

Old and new files were run at the same time, under the same load (about 22 on 4 cores):

| sample | before | after |
|---|---|---|
| q425 (time_q425_old.txt, time_q425_new.txt) | 83.3 s (`cands` 13.8 s, `charS` 3.6 s) | 76.7 s (`cands` 7.7 s, `charS` 3.3 s) |
| p9, 2187#9134 lines 41-80 (time_9134_old.txt, time_9134_new.txt) | 39.0 s | 33.6 s |

That is 8% less on the q425 sample and 14% less on the p9 sample, with identical lines.

## Files

* q425cl.g: driver for the q425 sample, appending the counters (`# CL`) and the timers.
* cl9.g: driver for a range of p9 groups (Stage 1a and the prefilter, as in run9s.sh), appending the counters.
* verify_q425.txt, verify_9134.txt, verify_6010.txt, control_verify.txt: the verify-mode runs.
* time_q425_old.txt, time_q425_new.txt, time_9134_old.txt, time_9134_new.txt: the timing pairs.

The code is the last part of scripts/stage1a_lazy.g, from the comment "The last term of FS38_Candidates from the
classes of S/ser[n-1]".

The commands, from the order39 directory (add `-c 'FS39_LZ_CANDLIFT := "verify";'` before the driver for verify
mode):

```
gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g validation/r4c3_425/unit425b.g \
    -c 'QA_IN := "validation/stage1a_lazy/e34ab_q425_in.txt"; QA_OUT := "out";' validation/stage1a_cands/q425cl.g
gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g -c 'PORD := 2187; PID := 9134;' \
    validation/c3gen/stage9.g validation/c3gen/stage9b.g \
    -c 'AB_LZFILE := "scripts/stage1a_lazy.g"; AB_R := "validation/c3gen/res9x_2187_9134.txt"; AB_FIRST := 41; AB_LAST := 80; AB_OUT := "out9134"; AB_OFF := 0;' \
    validation/stage1a_cands/cl9.g
gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g \
    -c 'CL_FILE := "scripts/stage1a_lazy.g"; CL_OUT := "control.txt";' validation/stage1a_lazy/check_lz.g
```

Before the installation, the runs read the new file (scripts/stage1a_lazy.g with this part appended) after the
installed one. The "before" runs of the timing pairs used the installed file of 16:05 UTC.
