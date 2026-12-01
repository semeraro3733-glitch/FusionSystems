# Stage 1a (FS38_Cheap, the code of scripts/unit1a.g) on the groups of a file of lines  dimA;Worbit;f;code
# (r3c3_122/enum.g, sample mode), 1 December 2026.  Output lines: dimA;Worbit;f;<Stage 1a line>;ms
SetPrintFormattingStatus( "*stdout*", false ); BreakOnError := false;
OUTS := OutputTextFile( OUTFILE, false ); SetPrintFormattingStatus( OUTS, false );
k := 0;
for l in SplitString( StringFile( INFILE ), "\n" ) do
    w := SplitString( l, ";" );
    if Length( w ) < 4 then continue; fi;
    k := k + 1;
    S := PcGroupCode( Int( w[4] ), 3^9 );
    t := Runtime();
    res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
    t := Runtime() - t;
    if res[1] then line := FS38_Line( k, res[2] ); else line := Concatenation( String( k ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) ); fi;
    AppendTo( OUTS, w[1], ";", w[2], ";", w[3], ";", line, ";", t, "\n" );
od;
CloseStream( OUTS );
QUIT;
