# Test of final.sh / final.g (25 December 2026)

`joined.txt` is the checkpoint of the normal run of p9.86661 in `../test_86661/ref` (10 Borel subgroups, 2 systems).
`final.sh` was run with it under the test label `tst.86661` (a family without a groups file, so the code given was put in
the family list):

    sh validation/borel_split/final.sh tst 86661 <code of p9.86661> validation/borel_split/test_final/joined.txt <sha256-16>

The run read all 10 Borel subgroups from the checkpoint ("# 10 Borel subgroups, 10 of them in the checkpoint",
`stage2.log`) and wrote the result line `result.log`: the same number of systems (2) and the same descriptions as
`logs/stage2_p9.86661_result.log`, and a systems file equal to `data/systems/p9.86661.g` up to the label.  The test
files in `logs/` and `data/systems/` were then removed.  (A first try stopped in FS39_ReadFamily, which needs a groups
file or a Stage 1a directory; final.g now sets an empty family list in that case.  `run_final.out` has both runs.)
