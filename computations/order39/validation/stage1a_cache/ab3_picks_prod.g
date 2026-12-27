# A/B check of the production file scripts/stage1a_keep.g (item 3), 29 November 2026
Read( "scripts/stage1a_keep.g" );
FS39_AB_OUT := "validation/stage1a_cache/ab3_prod.txt";
FS39_AB_PICKS := [ [ 4, 4, 17815, 60, "r4c4.17815" ], [ 4, 4, 17822, 40, "r4c4.17822" ], [ 4, 4, 1083, 30, "r4c4.1083" ],
  [ "known", 1, 6, 1, "known" ], [ "r4c5", 23618, 23640, 1, "r4c5sys" ], [ "r3c5", 1, 126766, 50, "r3c5surv" ] ];
FS39_KC := rec( kc3 := FS39_KC3_Counts, ec := FS39_EC_Counts );
