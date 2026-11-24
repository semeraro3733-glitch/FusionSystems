# A/B test of FS39_EARLY_ORDER (scripts/stage1a_shortcuts.g, item 5: the order test through cheap characteristic subgroups before
# FS38_CharList), 24 November 2026; both runs with FS39_KERNEL_CM := true, the "ref" run has FS39_EARLY_ORDER := false;
# all other shortcuts on in both runs
FS39_KERNEL_CM := true;
FS39_EARLY_ORDER := false;
FS39_AB_OUT := "validation/stage1a_shortcuts/ab6_ref.txt";
FS39_AB_PICKS := [ [ 4, 4, 1, 40, "r4c4.1" ], [ 4, 4, 10, 40, "r4c4.10" ], [ 4, 4, 14, 30, "r4c4.14" ], [ 4, 4, 1772, 30, "r4c4.1772" ],
  [ 4, 4, 28972, 30, "r4c4.28972" ], [ 3, 4, 14392, 30, "r3c4.14392" ], [ 4, 4, 15, 30, "r4c4.15" ], [ 4, 4, 108, 30, "r4c4.108" ],
  [ 4, 4, 17845, 30, "r4c4.17845" ], [ 4, 4, 28597, 30, "r4c4.28597" ], [ 3, 4, 14363, 30, "r3c4.14363" ],
  [ "known", 1, 6, 1, "known" ], [ "r4c5", 23618, 23640, 1, "r4c5sys" ], [ "r3c5", 1, 126766, 50, "r3c5surv" ] ];
