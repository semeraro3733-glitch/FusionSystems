# T122 + T122b on the 402 sampled groups (1 December 2026): which survive the new rules
SetPrintFormattingStatus( "*stdout*", false ); BreakOnError := false;
Read( "r3c3_122/t122.g" );
FS39_USE_RADICAL_CHAINS := false;
codes := SplitString( StringFile( "r3c3_122/sample_enum.txt" ), "\n" );
OUTS := OutputTextFile( "r3c3_122/sample_t122b.txt", false ); SetPrintFormattingStatus( OUTS, false );
for k in [ 1 .. Length( codes ) ] do
    w := SplitString( codes[k], ";" );
    S := PcGroupCode( Int( w[4] ), 3^9 );
    res := FS38_Cheap( S );
    if res.status <> "survive" then AppendTo( OUTS, k, ";1a-reject\n" ); continue; fi;
    b := FS39_T122b( S, res.cands );
    mv := FS39_T122Movers( S, res.cands );
    if b <> fail then AppendTo( OUTS, k, ";T122b;", b, "\n" );
    elif Length( mv ) = 0 then AppendTo( OUTS, k, ";T122\n" );
    else AppendTo( OUTS, k, ";survive;", mv, ";remaining ", List( FS39_T122Remaining( S, res.cands, FS39_T122Good( S ) ), c -> Size( c.E ) ), "\n" );
    fi;
od;
CloseStream( OUTS );
QUIT;
