# Stage 1b (FS38_Stage1b) on the T122 survivors of the sample (r3c3_122/sample_t122.txt; codes in sample_enum.txt),
# 1 December 2026.  Output: dimA;Worbit;f;<Stage 1b line>;ms
SetPrintFormattingStatus( "*stdout*", false ); BreakOnError := false;
OUTS := OutputTextFile( OUTFILE, false ); SetPrintFormattingStatus( OUTS, false );
codes := SplitString( StringFile( INFILE ), "\n" );
t122 := SplitString( StringFile( T122FILE ), "\n" );
for k in [ 1 .. Length( t122 ) ] do
    w := SplitString( t122[k], ";" );
    if w[4] <> "true" then continue; fi;
    v := SplitString( codes[k], ";" );
    S := PcGroupCode( Int( v[4] ), 3^9 );
    t := Runtime();
    res := CALL_WITH_CATCH( FS38_Stage1b, [ S ] );
    if res[1] then line := FS38_Stage1bLine( k, res[2] ); else line := Concatenation( String( k ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) ); fi;
    AppendTo( OUTS, v[1], ";", v[2], ";", v[3], ";", line, ";", Runtime() - t, "\n" );
od;
CloseStream( OUTS );
QUIT;
