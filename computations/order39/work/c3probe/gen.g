# Generate the immediate descendants of order 3^9 of one parent with anupq and write their codes (1 December 2026):
# a probe of time and memory for the large parents of r3c3.  Output: work/c3probe/desc_<order>_<id>.txt, lines age;code
SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "anupq", false );
x := FS39_GEN_PARENT;
t := Runtime();
P := SmallGroup( x[1], x[2] );
desc := PqDescendants( P : StepSize := 9 - LogInt( x[1], 3 ) );
Print( "parent ", x[1], "#", x[2], ": ", Length( desc ), " descendants (expected ", x[3], ") in ", Runtime() - t, " ms; memory ",
       Int( GasmanStatistics().full.cumulative / 1 ), "\n" );
f := Concatenation( "work/c3probe/desc_", String( x[1] ), "_", String( x[2] ), ".txt" );
out := OutputTextFile( f, false ); SetPrintFormattingStatus( out, false );
for age in [ 1 .. Length( desc ) ] do
    AppendTo( out, age, ";", CodePcGroup( desc[age] ), "\n" );
od;
CloseStream( out );
Print( "codes written in ", Runtime() - t, " ms\n" );
QUIT;
