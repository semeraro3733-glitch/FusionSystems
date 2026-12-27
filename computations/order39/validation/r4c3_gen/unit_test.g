# run from order39 as (UNIT 670 or 669, ATT the value of FS39_GenAttempt):
#   gap -q -b -o 3g -l ";/home/user/fusionsystems/gap" scripts/unit1a.g -c 'UNIT := 670; ATT := 0; UNIT1A := "scripts/unit1a.g"; OUTF := "u670.txt"; CODESF := "u670_codes.txt"; LOGF := "validation/r4c3_gen/unit670.log";' validation/r4c3_gen/unit_test.g < /dev/null > u670.run 2>&1
# one unit of data/stage1a/r4c3_units.txt through FS39_RunUnit with the unit1a.g to test (UNIT1A), FS39_GenAttempt ATT
SetPrintFormattingStatus( "*stdout*", false );
Read( UNIT1A );
FS39_GenAttempt := ATT;
line := First( SplitString( StringFile( FS39_Path( "data/stage1a/r4c3_units.txt" ) ), "\n" ), l -> StartsWith( l, Concatenation( String( UNIT ), ";" ) ) );
w := SplitString( line, ";" );
segs := List( SplitString( w[4], "," ), s -> List( SplitString( ReplacedString( s, ":", "-" ), "-" ), Int ) );
AppendTo( LOGF, "unit ", UNIT, ": first index ", w[2], ", ", w[3], " groups, ", Length( segs ), " segments\n" );
t := Runtime();
FS39_RunUnit( 4, 3, segs, OUTF, CODESF );
AppendTo( LOGF, "unit ", UNIT, " done in ", Runtime() - t, " ms; generation: ", FS39_GenStats, "\n" );
QUIT;
