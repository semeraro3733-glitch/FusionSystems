# wq6s_wrapper.g (helper B, 26 December 2026, 05:55 UTC): the test functions of test_wq6s.g for a part run of
# validation/borel_split/run_part.g, read after wquot6.g (EXTRA of validation/wquot6/launch_part.sh).  In every call
# of FS_BorelCompatibleCandidates with a list of classes, the results of wquot5.g and wquot6.g are compared, for the
# arguments of the call if maxenough = false, and for the same classes with maxenough := false; an Error only if the
# two results differ as sets (lengths, or a candidate of one list equal to none of the other); differences of the
# order alone are counted.  The counters are printed after FS39_PartRun (#M, #O, #W6, #M total, #W6 total).
if not IsBound( FS39_WQ6_BorelCompatibleCandidates ) or not IsBound( FS39_WQ5_BorelCompatibleCandidates ) then
    Error( "wq6s_wrapper.g: wquot5.g and wquot6.g must be read first" );
fi;
if not IsBound( T6_MAXC ) then T6_MAXC := 100; fi;
T6_IN := false;
T6 := rec( calls := 0, own := 0, ownnonempty := 0, forced := 0, nonempty := 0, cands := 0, big := 0, msold := 0, msnew := 0, orderonly := 0 );
T6_Compare := function( args )
    local t, a, b;
    t := Runtime(); a := CallFuncList( FS39_WQ6_BorelCompatibleCandidates, args ); T6.msnew := T6.msnew + Runtime() - t;
    t := Runtime(); b := CallFuncList( FS39_WQ5_BorelCompatibleCandidates, args ); T6.msold := T6.msold + Runtime() - t;
    # test_wq6s.g: the same candidates, in any order; a difference of the order alone is counted
    if Length( a ) <> Length( b ) or ForAny( a, x -> not ForAny( b, y -> y = x ) ) or ForAny( b, x -> not ForAny( a, y -> y = x ) ) then
        Error( "test_wq6s.g: the results of wquot5.g and wquot6.g differ as sets" );
    fi;
    if ForAny( [ 1 .. Length( a ) ], i -> a[i] <> b[i] ) then T6.orderonly := T6.orderonly + 1; fi;
    return Length( a );
end;
T6_Function := function( arg )
    local res, n;
    res := CallFuncList( FS39_WQ6_BorelCompatibleCandidates, arg );
    if not T6_IN and IsList( arg[3] ) and Length( arg[3] ) > 0 then
        T6.calls := T6.calls + 1;
        if Length( arg[3] ) > T6_MAXC then
            T6.big := T6.big + 1;
        else
            T6_IN := true;
            if arg[4] = false then
                T6.own := T6.own + 1;
                if T6_Compare( arg ) > 0 then T6.ownnonempty := T6.ownnonempty + 1; fi;
            fi;
            T6.forced := T6.forced + 1;
            n := T6_Compare( [ arg[1], arg[2], arg[3], false ] );
            if n > 0 then T6.nonempty := T6.nonempty + 1; T6.cands := T6.cands + n; fi;
            T6_IN := false;
        fi;
    fi;
    return res;
end;
MakeReadWriteGlobal( "FS_BorelCompatibleCandidates" );
FS_BorelCompatibleCandidates := T6_Function;
MakeReadOnlyGlobal( "FS_BorelCompatibleCandidates" );
T6_S0 := ShallowCopy( T6 );
T6_W0 := ShallowCopy( FS39_WQ6_STATS );
T6_OrigPartRun := FS39_PartRun;
FS39_PartRun := function( arg )
    local label;
    CallFuncList( T6_OrigPartRun, arg );
    label := Concatenation( arg[1], ".", String( arg[2] ), " part ", arg[5] );
    Print( "#M ", label, ": ", T6.calls - T6_S0.calls, " calls with a list, ", T6.big - T6_S0.big, " of them above T6_MAXC; own calls with maxenough = false compared ", T6.own - T6_S0.own, " (", T6.ownnonempty - T6_S0.ownnonempty, " with candidates); calls with maxenough := false compared ", T6.forced - T6_S0.forced, ", with candidates ", T6.nonempty - T6_S0.nonempty, " (", T6.cands - T6_S0.cands, " candidates), all equal; ms wquot5.g ", T6.msold - T6_S0.msold, ", wquot6.g ", T6.msnew - T6_S0.msnew, "\n" );
    Print( "#O ", label, ": ", T6.own - T6_S0.own + T6.forced - T6_S0.forced, " comparisons (own ", T6.own - T6_S0.own, ", forced ", T6.forced - T6_S0.forced, "), all equal as sets, ", T6.orderonly - T6_S0.orderonly, " of them only in another order\n" );
    Print( "#W6 ", label, ": step 1: ", FS39_WQ6_STATS.core - T6_W0.core, " calls (not usable in ", FS39_WQ6_STATS.corefail - T6_W0.corefail, "), candidates tested ", FS39_WQ6_STATS.coretests - T6_W0.coretests, ", skipped ", FS39_WQ6_STATS.coreskipped - T6_W0.coreskipped, "; step 2: candidates ", FS39_WQ6_STATS.calls - T6_W0.calls, ", with subgroups ", FS39_WQ6_STATS.listed - T6_W0.listed, " (", FS39_WQ6_STATS.kept - T6_W0.kept, " subgroups), skipped ", FS39_WQ6_STATS.skipped - T6_W0.skipped, ", fallback ", FS39_WQ6_STATS.fallback - T6_W0.fallback, "\n" );
    Print( "#M total: ", T6, "\n" );
    Print( "#W6 total: ", FS39_WQ6_STATS, "\n" );
end;
Print( "#I wq6s_wrapper.g read: FS_BorelCompatibleCandidates compares wquot5.g and wquot6.g as sets (T6_MAXC = ", T6_MAXC, ")\n" );
