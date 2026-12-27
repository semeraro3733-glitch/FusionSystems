# A/B test of FS38_TYPE_LATE (both runs with the shortcuts 1 and 2 on; the "on" run sets FS38_TYPE_LATE := true)
FS38_TYPE_LATE := true;
FS39_AB_OUT := "validation/stage1a_shortcuts/ab3_on.txt";
FS39_AB_PICKS := [ [ 4, 4, 12, 30, "r4c4.12" ], [ 4, 4, 14, 30, "r4c4.14" ], [ 4, 4, 1083, 30, "r4c4.1083" ], [ 4, 4, 1772, 30, "r4c4.1772" ],
  [ 4, 4, 28972, 30, "r4c4.28972" ], [ 4, 4, 7, 20, "r4c4.7" ], [ 3, 4, 14407, 30, "r3c4.14407" ], [ 3, 4, 57, 20, "r3c4.57" ],
  [ "known", 1, 6, 1, "known" ], [ "r4c5", 23618, 23640, 1, "r4c5sys" ],
  [ "r3c5", 1, 126766, 50, "r3c5surv" ], [ "r3c4", 1, 2781287, 25, "r3c4surv" ], [ "r4c5", 1, 27607, 500, "r4c5" ], [ "q9302", 1, 30001, 600, "q9302" ] ];
