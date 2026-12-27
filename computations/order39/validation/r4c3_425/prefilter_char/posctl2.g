# Positive control, second part: the groups with known systems of r3c4 and r4c4, whose family files are not stored
# here, from their codes (posctl2_in.txt: label;code, from work/recompute and data/stage1a/r4c4/u2327_codes.txt).
# Run with:  gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g -c 'INFILE := "<posctl2_in.txt>";' validation/r4c3_425/prefilter_char/posctl2.g
SetPrintFormattingStatus( "*stdout*", false );
for line in SplitString( StringFile( INFILE ), "\n" ) do
    if Length( line ) = 0 then continue; fi;
    w := SplitString( line, ";" );
    label := w[1];
    S := PcGroupCode( Int( w[2] ), 3^9 );
    if PClassPGroup( S ) = 2 then Print( label, ": p-class 2, not tested\n" ); continue; fi;
    t := Runtime();
    pre := CALL_WITH_CATCH( FS39_PreFilter1b, [ S ] );
    t := Runtime() - t;
    if not pre[1] then Print( label, ": ERROR in the prefilter: ", pre[2], "\n" );
    elif pre[2] = fail then Print( label, ": kept (", t, " ms)\n" );
    else Print( label, ": REJECTED (wrong!): ", pre[2], " (", t, " ms)\n" ); fi;
od;
QUIT;
