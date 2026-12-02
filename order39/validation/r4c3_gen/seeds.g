# PqDescendants( SmallGroup( 6561, PID ) : StepSize := 1 ) after Reset( GlobalMersenneTwister, SEED ) and
# Reset( GlobalRandomSource, SEED ); one GAP process per (PID, SEED), run with a timeout (seeds.out).
# gap -q -b -o 2g -l ";<gap root>" scripts/unit1a.g -c "SEED := 1; PID := 284965; OUTF := \"...\";" validation/r4c3_gen/seeds.g
SetPrintFormattingStatus( "*stdout*", false );
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
P := SmallGroup( 6561, PID );
t := Runtime();
d := PqDescendants( P : StepSize := 1 );
AppendTo( OUTF, "pid ", PID, " seed ", SEED, ": ", Length( d ), " descendants, ", Runtime() - t, " ms, codes ", List( d, CodePcGroup ), "\n" );
QUIT;
