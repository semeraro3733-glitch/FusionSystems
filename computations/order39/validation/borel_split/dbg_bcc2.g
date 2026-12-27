# dbg_bcc2.g (15 December 2026, 01:43 UTC): dbg_bcc.g with less output, for the parts of p9.34830.  Read after
# validation/borel_split/run_part.g and after validation/q425_trivial_borel/wquot5.g and wquot5t.g (if they are read).
# Wraps FS_BorelCompatibleCandidates: a line at the start and the end of each outermost call with the time and resident
# memory.  Inside the calls for proto-essentials that are not "maxenough" the InfoFusionSystems level is
# FS39_DBG_INNER_LEVEL (default 2: no line per candidate; dbg_bcc.g used 3).  If wquot5t.g was read, the end line also
# gives the change of its totals FS39_WQ5T_TOTAL during the call (candidates, and ms in the subgroups sw, the exact test,
# the conjugator, the normalizer and transversal, and the loop over the conjugates, with the number of conjugates).
# It changes no result.
if not IsBound( FS39_DBG_INNER_LEVEL ) then FS39_DBG_INNER_LEVEL := 2; fi;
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
    local P, cc, kind, bnd, t, r, lev, t0, d, k;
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
    if not arg[4] then SetInfoLevel( InfoFusionSystems, FS39_DBG_INNER_LEVEL ); fi;
    t0 := fail;
    if IsBound( FS39_WQ5T_TOTAL ) then t0 := ShallowCopy( FS39_WQ5T_TOTAL ); fi;
    t := Runtime();
    FS39_DbgBCC.depth := 1;
    r := CallFuncList( FS39_DbgBCCOrig, arg );
    FS39_DbgBCC.depth := 0;
    SetInfoLevel( InfoFusionSystems, lev );
    Print( "#DBG BCC end: |P| = ", Size( P ), ", ", Length( r ), " candidates, ", Runtime() - t, " ms, RSS ", FS39_DbgRSS(), "\n" );
    if t0 <> fail then
        d := rec();
        for k in RecNames( t0 ) do d.(k) := FS39_WQ5T_TOTAL.(k) - t0.(k); od;
        Print( "#DBG WQ5T: ", d.cands, " candidates; ms: subgroups sw ", d.subs, ", exact test ", d.conj, ", conjugator ",
               d.repact, ", normalizer and transversal ", d.norm, ", ", d.nconj, " conjugates ", d.loop, "\n" );
    fi;
    return r;
end;
MakeReadOnlyGlobal( "FS_BorelCompatibleCandidates" );
