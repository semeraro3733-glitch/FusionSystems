SetInfoLevel( InfoFusionSystems, 2 );
FS39_USE_UTEST := false;
S := FS39_Group( CMP_R, CMP_C, CMP_I );
r := FS39_Stage2( S, "cmp", Concatenation( CMP_DIR, "log.txt" ), Concatenation( CMP_DIR, "ckpt.txt" ) );
Print( "#R ", Length( r.descriptions ), " systems, incomplete ", r.incomplete, "\n" );
QUIT;
