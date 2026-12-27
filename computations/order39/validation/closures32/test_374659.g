FS39_USE_CLOSURES32 := true;
S := PcGroupCode( 118975173776389569093058075253621549142667795304393153861335274241, 3^9 );
D := "/tmp/claude-0/-home-user-fusionsystems/cda788a2-df33-54cd-8757-e1680b93e5e1/scratchpad";
SetInfoLevel( InfoFusionSystems, 1 );
res := FS39_Stage2( S, "r5c4.374659 (closures32 test)", Concatenation( D, "/c32_374659.log" ), Concatenation( D, "/c32_374659_ckpt.txt" ) );
Print( "RESULT ", Length( res.descriptions ), " ", res.time, " ", res.incomplete, "\n" );
for d in res.descriptions do Print( "SYSTEM ", d, "\n" ); od;
QUIT;
