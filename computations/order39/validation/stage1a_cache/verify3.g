# verification of aut_transport.g (item 4) with keep_cache.g (item 3), 29 November 2026: FS39_AT_VERIFY and FS39_EC_VERIFY
FS39_AT_VERIFY := true; FS39_EC_VERIFY := true;
Read( "validation/stage1a_cache/aut_transport_draft.g" );
Read( "validation/stage1a_cache/keep_cache_draft.g" );
FS39_AB_OUT := "validation/stage1a_cache/verify3.txt";
FS39_AB_PICKS := [ [ 4, 4, 17815, 60, "r4c4.17815" ], [ 4, 4, 17822, 60, "r4c4.17822" ], [ 4, 4, 1083, 40, "r4c4.1083" ], [ 4, 4, 27277, 30, "r4c4.27277" ],
  [ 3, 4, 100, 20, "r3c4.100" ], [ 3, 4, 2000, 20, "r3c4.2000" ], [ "r4c5", 23618, 23640, 1, "r4c5sys" ], [ "r3c5", 1, 126766, 100, "r3c5surv" ] ];
# the counters, printed by ab_test.g at the end (FS39_KC is only read there)
FS39_KC := rec( at := FS39_AT_Counts, kc3 := FS39_KC3_Counts, ec := FS39_EC_Counts );
