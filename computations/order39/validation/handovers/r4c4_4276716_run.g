# Stage 2 of r4c4.4276716 (helper A, u1426; -o 6g reached in Out(P) of the class of order 3^7 there), 2 December 2026
SetPrintFormattingStatus( "*stdout*", false );
FS39_OUTDATA_DEGREE := 100000;
S := PcGroupCode( 351498796192554535113703022868598192602886535088113409703285902968551303068001770372869, 3^9 );
SetInfoLevel( InfoFusionSystems, 1 );
t := Runtime();
res := FS39_Stage2( S, "the group r4c4.4276716 (helper A, unit u1426) of order 3^9", "work/r4c4_4276716/s2b.log", "work/r4c4_4276716/s2b_ckpt.txt" );
line := Concatenation( "r4c4.4276716;", String( Length( res.descriptions ) ), ";", String( res.time ), ";", JoinStringsWithSeparator( res.descriptions, " | " ) );
if res.incomplete then line := Concatenation( line, ";INCOMPLETE" ); fi;
PrintTo( "work/r4c4_4276716/result2.txt", line, "\n" );
Print( line, "\n" );
QUIT;
