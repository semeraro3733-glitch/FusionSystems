SetPrintFormattingStatus( "*stdout*", false ); BreakOnError := false;
Read( "r3c3_122/t122.g" );
OUTS := OutputTextFile( OUTFILE, false ); SetPrintFormattingStatus( OUTS, false );
codes := SplitString( StringFile( INFILE ), "\n" );
s1a := SplitString( StringFile( S1A ), "\n" );
for k in [ 1 .. Length( s1a ) ] do
    w := SplitString( s1a[k], ";" );
    v := SplitString( codes[k], ";" );
    if w[5] <> "survive" then AppendTo( OUTS, v[1], ";", v[2], ";", v[3], ";stage1a-reject\n" ); continue; fi;
    S := PcGroupCode( Int( v[4] ), 3^9 );
    res := FS38_Cheap( S );
    m := FS39_T122Movers( S, res.cands );
    AppendTo( OUTS, v[1], ";", v[2], ";", v[3], ";", Length( m ) > 0, ";", m, ";good lines ", Length( FS39_T122Good( S ).good ), "\n" );
od;
CloseStream( OUTS );
QUIT;
