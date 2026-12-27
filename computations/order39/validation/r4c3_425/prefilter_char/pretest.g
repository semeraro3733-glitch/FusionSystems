# The prefilter of Stage 1b (FS39_PreFilter1b, scripts/stage1b.g with the characteristic-subgroup test, 8 December 2026)
# on a sample of survivors of Stage 1a of q425: one line per group, idx;reject|keep|error;reason;ms.
# Run with:  gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g -c 'INFILE := "<sample>"; OUTFILE := "<out>";' validation/r4c3_425/prefilter_char/pretest.g
SetPrintFormattingStatus( "*stdout*", false );
OUT := OutputTextFile( OUTFILE, false ); SetPrintFormattingStatus( OUT, false );
for l in SplitString( StringFile( INFILE ), "\n" ) do
    w := SplitString( l, ";" );
    if Length( w ) < 5 then continue; fi;
    S := PcGroupCode( Int( w[5] ), 3^9 );
    t := Runtime();
    pre := CALL_WITH_CATCH( FS39_PreFilter1b, [ S ] );
    t := Runtime() - t;
    if not pre[1] then AppendTo( OUT, w[1], ";error;", ReplacedString( String( pre[2] ), "\n", " " ), ";", t, "\n" );
    elif pre[2] = fail then AppendTo( OUT, w[1], ";keep;;", t, "\n" );
    else AppendTo( OUT, w[1], ";reject;", ReplacedString( pre[2], ";", "," ), ";", t, "\n" ); fi;
od;
CloseStream( OUT );
QUIT;
