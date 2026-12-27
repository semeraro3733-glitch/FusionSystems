# dbg_bcc.g (15 December 2026, 00:50 UTC; copied here at 01:12 UTC): read after validation/borel_split/run_part.g (and after
# validation/q425_trivial_borel/wquot4.g, if that is read).  Wraps FS_BorelCompatibleCandidates (as validation/p9_30807/run_hb6.g,
# without the wquot2/wquot3 dual check): a line at the start and the end of each outermost call with the time and resident
# memory, and Info level 3 inside the calls for proto-essentials that are not "maxenough" (one line per candidate: |A|,
# |N_A(T)|, number of subgroups of N_A(T) of order |Aut_B(P)|, conjugates found).  It changes no result.
FS39_DbgRSS := function()
    local f, l, r;
    f := InputTextFile( "/proc/self/status" ); r := "?";
    while true do
        l := ReadLine( f );
        if l = fail then break; fi;
        if Length( l ) > 6 and l{[1..6]} = "VmRSS:" then r := Chomp( l{[7..Length(l)]} ); fi;
    od;
    CloseStream( f );
    return r;
end;
FS39_DbgBCC := rec( depth := 0 );
MakeReadWriteGlobal( "FS_BorelCompatibleCandidates" );
FS39_DbgBCCOrig := FS_BorelCompatibleCandidates;
FS_BorelCompatibleCandidates := function( arg )
    local P, cc, kind, bnd, t, r, lev;
    if FS39_DbgBCC.depth > 0 then return CallFuncList( FS39_DbgBCCOrig, arg ); fi;
    P := arg[2]; cc := arg[3];
    if IsRecord( cc ) and IsBound( cc.kind ) then kind := Concatenation( cc.kind, " (", String( FS_CandCount( cc ) ), ")" );
    elif IsRecord( cc ) then kind := Concatenation( "frame (", String( FS_CandCount( cc ) ), ")" );
    else kind := Concatenation( "list (", String( Length( cc ) ), ")" ); fi;
    bnd := "none";
    if Length( arg ) > 4 and IsRecord( arg[5] ) and IsBound( arg[5].kind ) then bnd := arg[5].kind; fi;
    Print( "#DBG BCC start: |P| = ", Size( P ), ", candidates ", kind, ", maxenough ", arg[4], ", bound ", bnd,
           ", RSS ", FS39_DbgRSS(), "\n" );
    lev := InfoLevel( InfoFusionSystems );
    if not arg[4] then SetInfoLevel( InfoFusionSystems, 3 ); fi;
    t := Runtime();
    FS39_DbgBCC.depth := 1;
    r := CallFuncList( FS39_DbgBCCOrig, arg );
    FS39_DbgBCC.depth := 0;
    SetInfoLevel( InfoFusionSystems, lev );
    Print( "#DBG BCC end: |P| = ", Size( P ), ", ", Length( r ), " candidates, ", Runtime() - t, " ms, RSS ", FS39_DbgRSS(), "\n" );
    return r;
end;
MakeReadOnlyGlobal( "FS_BorelCompatibleCandidates" );
