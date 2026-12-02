# PqDescendants( SmallGroup( 6561, PID ) : StepSize := 1 ) with AutomorphismGroupPGroup( G ) replaced by
# AutomorphismGroupPGroup( G, INIT ) (INIT "Char" or "Full"; "default" leaves it), after Reset with SEED; writes the list
# of the codes of the descendants (in the order of PqDescendants) to OUTF_<PID>_<INIT>_<SEED> (order.out: md5 sums).
SetPrintFormattingStatus( "*stdout*", false );
P := SmallGroup( 6561, PID );
if INIT <> "default" then
    ORIG_AGPG := AutomorphismGroupPGroup;
    MakeReadWriteGlobal( "AutomorphismGroupPGroup" );
    AutomorphismGroupPGroup := function( arg ) if Length( arg ) = 1 then return ORIG_AGPG( arg[1], INIT ); fi; return CallFuncList( ORIG_AGPG, arg ); end;
fi;
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
t := Runtime();
d := PqDescendants( P : StepSize := 1 );
c := List( d, CodePcGroup );
PrintTo( Concatenation( OUTF, "_", String( PID ), "_", INIT, "_", String( SEED ) ), c, "\n" );
AppendTo( OUTF, "pid ", PID, " init ", INIT, " seed ", SEED, ": ", Length( d ), " descendants, ", Runtime() - t, " ms\n" );
QUIT;
