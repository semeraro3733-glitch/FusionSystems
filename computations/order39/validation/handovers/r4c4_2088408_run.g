# Stage 2 of r4c4.2088408 (helper B, u697; -o 6g reached in Out(P) of the class of order 3^7 there), 2 December 2026
SetPrintFormattingStatus( "*stdout*", false );
FS39_OUTDATA_DEGREE := 100000;
S := PcGroupCode( 1170923921802795633196458840047312310875477157123065140742247359936257, 3^9 );
SetInfoLevel( InfoFusionSystems, 1 );
t := Runtime();
res := FS39_Stage2( S, "the group r4c4.2088408 (helper B, unit u697) of order 3^9", "work/r4c4_2088408/s2b.log", "work/r4c4_2088408/s2b_ckpt.txt" );
line := Concatenation( "r4c4.2088408;", String( Length( res.descriptions ) ), ";", String( res.time ), ";", JoinStringsWithSeparator( res.descriptions, " | " ) );
if res.incomplete then line := Concatenation( line, ";INCOMPLETE" ); fi;
PrintTo( "work/r4c4_2088408/result2.txt", line, "\n" );
Print( line, "\n" );
QUIT;
