SetPrintFormattingStatus( "*stdout*", false ); BreakOnError := false;
codes := SplitString( StringFile( "r3c3_122/sample_enum.txt" ), "\n" );
ks := [ 30, 60, 90, 120, 150, 200, 250, 300 ];
lines1 := []; lines2 := [];
FS38_ResetTimers(); t1 := 0;
for k in ks do
    S := PcGroupCode( Int( SplitString( codes[k], ";" )[4] ), 3^9 );
    t := Runtime(); r := FS38_Cheap( S ); t1 := t1 + Runtime() - t; Add( lines1, FS38_Line( k, r ) );
od;
Print( "with the chain test: ", t1, " ms, timers ", FS38_Timers, "\n" );
FS39_USE_RADICAL_CHAINS := false;
FS38_ResetTimers(); t2 := 0;
for k in ks do
    S := PcGroupCode( Int( SplitString( codes[k], ";" )[4] ), 3^9 );
    t := Runtime(); r := FS38_Cheap( S ); t2 := t2 + Runtime() - t; Add( lines2, FS38_Line( k, r ) );
od;
Print( "without: ", t2, " ms, timers ", FS38_Timers, "\n" );
Print( "same lines: ", lines1 = lines2, "\n" );
QUIT;
