# FS39_Cheap122 (mover-first, then the direct list) on the 402 sampled groups (1 December 2026); compare with
# r3c3_122/sample_t122b.txt (FS38_Cheap + T122b + T122)
SetPrintFormattingStatus( "*stdout*", false ); BreakOnError := false;
Read( "r3c3_122/t122.g" );
Read( "r3c3_122/direct122.g" );
FS39_USE_RADICAL_CHAINS := false;
codes := SplitString( StringFile( "r3c3_122/sample_enum.txt" ), "\n" );
old := SplitString( StringFile( "r3c3_122/sample_t122b.txt" ), "\n" );
OUTS := OutputTextFile( "r3c3_122/sample_direct122.txt", false ); SetPrintFormattingStatus( OUTS, false );
tnew := 0;
for k in [ 1 .. Length( codes ) ] do
    w := SplitString( codes[k], ";" );
    S := PcGroupCode( Int( w[4] ), 3^9 );
    t := Runtime();
    r := FS39_Cheap122( S );
    t1 := Runtime() - t; tnew := tnew + t1;
    if r.status = "survive" then
        AppendTo( OUTS, k, ";survive;", List( r.cands, c -> [ c.order, c.type ] ), ";", t1, ";old ", old[k], "\n" );
    else
        AppendTo( OUTS, k, ";reject;", r.reason, ";", t1, ";old ", old[k], "\n" );
    fi;
od;
AppendTo( OUTS, "# total ms: ", tnew, "\n" );
CloseStream( OUTS );
QUIT;
