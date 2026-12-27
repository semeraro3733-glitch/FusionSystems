# Stage 1b (FS38_Stage1b) on the Stage 1a survivors of the sampled reduced descendants of 3^6#122 (1 December 2026).
# INFILE: lines dimA;Worbit;f;code (sample_enum.txt); S1A: the Stage 1a lines in the same order (sample_enum_1a.txt).
SetPrintFormattingStatus( "*stdout*", false ); BreakOnError := false;
OUTS := OutputTextFile( OUTFILE, false ); SetPrintFormattingStatus( OUTS, false );
codes := SplitString( StringFile( INFILE ), "\n" );
s1a := SplitString( StringFile( S1A ), "\n" );
for k in [ 1 .. Length( s1a ) ] do
    w := SplitString( s1a[k], ";" );
    if w[5] <> "survive" then continue; fi;
    v := SplitString( codes[k], ";" );
    S := PcGroupCode( Int( v[4] ), 3^9 );
    t := Runtime();
    res := CALL_WITH_CATCH( FS38_Stage1b, [ S ] );
    if res[1] then line := FS38_Stage1bLine( k, res[2] ); else line := Concatenation( String( k ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) ); fi;
    AppendTo( OUTS, v[1], ";", v[2], ";", v[3], ";", line, ";", Runtime() - t, "\n" );
od;
CloseStream( OUTS );
QUIT;
