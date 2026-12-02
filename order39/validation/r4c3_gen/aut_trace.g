# AutomorphismGroupPGroup( SmallGroup( 6561, PID ) ) with InfoAutGrp at level 4 after Reset with SEED (aut_trace.out:
# 6561#284965, seed 1 (stopped after 40 s) and seed 3 (216 ms))
SetPrintFormattingStatus( "*stdout*", false );
P := SmallGroup( 6561, PID );
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
SetInfoLevel( InfoAutGrp, 4 );
t := Runtime();
A := AutomorphismGroupPGroup( P );
Print( "done ", Runtime() - t, " ms\n" );
QUIT;
