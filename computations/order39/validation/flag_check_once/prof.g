SetInfoLevel( InfoFusionSystems, 1 );
PECX := ProtoEssentialAutomizerCandidates;
MakeReadWriteGlobal( "ProtoEssentialAutomizerCandidates" );
ProtoEssentialAutomizerCandidates := function( arg )
    local t, r;
    t := Runtime();
    r := CallFuncList( PECX, arg );
    Print( "# PROF PEC |P| = ", Size( arg[2] ), ": ", Runtime() - t, " ms, count ", FS_CandCount( r ), "\n" );
    return r;
end;
MakeReadOnlyGlobal( "ProtoEssentialAutomizerCandidates" );
PSX := ProtoEssentialSubgroups;
MakeReadWriteGlobal( "ProtoEssentialSubgroups" );
ProtoEssentialSubgroups := function( arg )
    local t, r;
    t := Runtime();
    r := CallFuncList( PSX, arg );
    Print( "# PROF ProtoEssentialSubgroups: ", Runtime() - t, " ms\n" );
    return r;
end;
MakeReadOnlyGlobal( "ProtoEssentialSubgroups" );
PROF := function( idx )
    local S, t, res;
    S := FS39_Group( "q425", 0, idx );
    t := Runtime();
    res := FS39_Stage2( S, Concatenation( "q425.", String( idx ), " (profile)" ),
        Concatenation( PROFDIR, "/stage2_", String( idx ), ".log" ), Concatenation( PROFDIR, "/ckpt_", String( idx ), ".txt" ) );
    Print( "# PROF total ", idx, ": ", Runtime() - t, " ms, ", Length( res.descriptions ), " systems\n" );
end;
