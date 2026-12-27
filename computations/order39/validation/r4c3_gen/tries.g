# AutomorphismGroupPGroup of 6561#PID under many seeds and the three initialisations, with BlockOrbitStabilizer capped
# at CAP calls of the action function (FS39_BOS_Capped of scripts/unit1a.g); one line per try
SetPrintFormattingStatus( "*stdout*", false );
P := SmallGroup( 6561, PID );
FS39_BOS_Max := CAP;
MakeReadWriteGlobal( "BlockOrbitStabilizer" ); BlockOrbitStabilizer := FS39_BOS_Capped;
BreakOnError := false;
nok := 0; nfail := 0;
for seed in SEEDS do
    for init in [ "default", "Char", "Full" ] do
        Reset( GlobalMersenneTwister, seed ); Reset( GlobalRandomSource, seed );
        saved := ShallowCopy( OptionsStack );
        FS39_GenStats.maxcalls := 0;
        t := Runtime();
        if init = "default" then s := CALL_WITH_CATCH( AutomorphismGroupPGroup, [ P ] );
        else s := CALL_WITH_CATCH( AutomorphismGroupPGroup, [ P, init ] ); fi;
        t := Runtime() - t;
        while Length( OptionsStack ) > 0 do Remove( OptionsStack ); od; Append( OptionsStack, saved );
        if s[1] then nok := nok + 1;
            AppendTo( OUTF, PID, ";seed ", seed, ";", init, ";ok;", t, " ms;|A| = ", s[2].size, ";max calls ", FS39_GenStats.maxcalls, "\n" );
        else nfail := nfail + 1;
            AppendTo( OUTF, PID, ";seed ", seed, ";", init, ";capped;", t, " ms;calls ", FS39_BOS_N, "\n" );
        fi;
    od;
od;
AppendTo( OUTF, "# ", PID, ": ", nok, " ok, ", nfail, " capped (cap ", CAP, ")\n" );
QUIT;
