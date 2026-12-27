SetInfoLevel( InfoFusionSystems, 2 );
r := FS76_Stage2( SmallGroup( 7^6, CMP_ID ), "cmp", Concatenation( CMP_DIR, "log.txt" ), Concatenation( CMP_DIR, "ckpt.txt" ) );
Print( "#R ", Length( r.descriptions ), " systems, incomplete ", r.incomplete, "\n" );
QUIT;
