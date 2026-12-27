# A/B test of the refined FS38_TYPE_LATE (24 November 2026, from 09:45 UTC: the size test |E| < idx^2 instead of the early Frattini index test; the "off" run has FS38_TYPE_LATE := false)
FS38_TYPE_LATE := true;
FS39_AB_OUT := "validation/stage1a_shortcuts/ab4_on.txt";
FS39_AB_PICKS := [ [ 4, 4, 1, 40, "r4c4.1" ], [ 4, 4, 10, 40, "r4c4.10" ], [ 4, 4, 14, 30, "r4c4.14" ], [ 4, 4, 1772, 30, "r4c4.1772" ],
  [ 4, 4, 28972, 30, "r4c4.28972" ], [ 3, 4, 14392, 30, "r3c4.14392" ],
  [ "known", 1, 6, 1, "known" ], [ "r4c5", 23618, 23640, 1, "r4c5sys" ], [ "r3c5", 1, 126766, 50, "r3c5surv" ] ];
