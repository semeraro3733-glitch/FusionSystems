SetPrintFormattingStatus( "*stdout*", false ); BreakOnError := false;
codes := SplitString( StringFile( "r3c3_122/sample_enum.txt" ), "\n" );
FS38_ResetTimers();
tot := 0;
for k in [ 30, 60, 90, 120, 150, 200, 250, 300 ] do
    v := SplitString( codes[k], ";" );
    S := PcGroupCode( Int( v[4] ), 3^9 );
    t := Runtime(); r := FS38_Cheap( S ); t := Runtime() - t; tot := tot + t;
    Print( k, ": ", r.status, " ", t, " ms\n" );
od;
Print( "timers: ", FS38_Timers, "\ncounts: ", FS38_Counts, "\ntotal ", tot, "\n" );
QUIT;
