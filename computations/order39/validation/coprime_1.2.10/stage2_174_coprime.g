# pc2fibre.174 with FusionSystems 1.2.10 and the coprime method switched on (FS_Options.coprimeFixedCosets),
# to be compared with logs/stage2_pc2fibre.174_result.log (0 systems, 6624939 ms with 1.2.9).
FS_Options.coprimeFixedCosets := true;
S := PcGroupCode( 804926277087226005316178177, 3^9 );
D := "/home/user/fusionsystems/order39/validation/coprime_1.2.10";
SetInfoLevel( InfoFusionSystems, 1 );
res := FS39_Stage2( S, "pc2fibre.174 (1.2.10 coprime)", Concatenation( D, "/stage2_174_coprime.log" ), Concatenation( D, "/stage2_174_coprime_ckpt.txt" ) );
Print( "RESULT ", Length( res.descriptions ), " ", res.time, " ", res.incomplete, "\n" );
QUIT;
