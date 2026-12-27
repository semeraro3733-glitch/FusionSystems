# AutomorphismGroupPGroup( SmallGroup( 6561, PID ) ) of AutPGrp with the initialisation INIT ("default" = "Over" for
# these groups, "Char", "Full") after Reset of the random sources with SEED; one GAP process per run, timeout 50-60 s.
SetPrintFormattingStatus( "*stdout*", false );
P := SmallGroup( 6561, PID );
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
t := Runtime();
if INIT = "default" then A := AutomorphismGroupPGroup( P ); else A := AutomorphismGroupPGroup( P, INIT ); fi;
AppendTo( OUTF, "pid ", PID, " init ", INIT, " seed ", SEED, ": ", Runtime() - t, " ms, |A| = ", A.size, "\n" );
QUIT;
