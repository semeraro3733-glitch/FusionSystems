# Comparison harness (19 November 2026): every call of FS_BorelCompatibleCandidates with
# closure candidates is made twice, with the new and with the old (HEAD) versions of
# FS_MaxenoughClosureCandidates and FS_CandidatesFromClosures, the closure caches cleared
# before each, and the candidate lists are compared as sets.
SCR := "<scratch>/";
Read( Concatenation( SCR, "old_closure_funcs.g" ) );
FS_NEW_MCC := FS_MaxenoughClosureCandidates;
FS_NEW_CFC := FS_CandidatesFromClosures;
FS_NEW_BCC := FS_BorelCompatibleCandidates;
MakeReadWriteGlobal( "FS_MaxenoughClosureCandidates" );
MakeReadWriteGlobal( "FS_CandidatesFromClosures" );
MakeReadWriteGlobal( "FS_BorelCompatibleCandidates" );
FS_CMP := rec( depth := 0, calls := 0, mismatches := 0, cands := 0, newMCCfail := 0, oldMCCfail := 0, newMCC := 0, cfcNew := 0, cfcOld := 0, hallSizes := 0 );
FS_ResetClosureCaches := function( closures )
    local K, d;
    for K in closures do
        if HasFSClosureData( K ) then
            d := FSClosureData( K );
            d.Qs := rec();
            Unbind( d.As ); Unbind( d.hall ); Unbind( d.hallcls ); Unbind( d.hallBySize ); Unbind( d.hallPc );
        fi;
    od;
end;
FS_NEW_MCC_W := function( arg ) local r; FS_CMP.newMCC := FS_CMP.newMCC + 1; r := CallFuncList( FS_NEW_MCC, arg ); if r = fail then FS_CMP.newMCCfail := FS_CMP.newMCCfail + 1; fi; return r; end;
FS_OLD_MCC_W := function( arg ) local r; r := CallFuncList( FS_OLD_FS_MaxenoughClosureCandidates, arg ); if r = fail then FS_CMP.oldMCCfail := FS_CMP.oldMCCfail + 1; fi; return r; end;
FS_NEW_CFC_W := function( arg ) FS_CMP.cfcNew := FS_CMP.cfcNew + 1; return CallFuncList( FS_NEW_CFC, arg ); end;
FS_OLD_CFC_W := function( arg ) FS_CMP.cfcOld := FS_CMP.cfcOld + 1; return CallFuncList( FS_OLD_FS_CandidatesFromClosures, arg ); end;
FS_BorelCompatibleCandidates := function( arg )
    local cc, rnew, rold, ok;
    cc := arg[3];
    if FS_CMP.depth > 0 or not ( IsRecord( cc ) and IsBound( cc.kind ) and cc.kind = "closures" ) then
        return CallFuncList( FS_NEW_BCC, arg );
    fi;
    FS_CMP.depth := FS_CMP.depth + 1;
    FS_CMP.calls := FS_CMP.calls + 1;
    FS_ResetClosureCaches( cc.closures );
    FS_MaxenoughClosureCandidates := FS_NEW_MCC_W; FS_CandidatesFromClosures := FS_NEW_CFC_W;
    rnew := CallFuncList( FS_NEW_BCC, arg );
    FS_ResetClosureCaches( cc.closures );
    FS_MaxenoughClosureCandidates := FS_OLD_MCC_W; FS_CandidatesFromClosures := FS_OLD_CFC_W;
    rold := CallFuncList( FS_NEW_BCC, arg );
    FS_MaxenoughClosureCandidates := FS_NEW_MCC; FS_CandidatesFromClosures := FS_NEW_CFC;
    FS_CMP.depth := FS_CMP.depth - 1;
    ok := Length( rnew ) = Length( rold )
          and ForAll( rnew, A -> ForAny( rold, B -> Size( A ) = Size( B ) and A = B ) )
          and ForAll( rold, A -> ForAny( rnew, B -> Size( A ) = Size( B ) and A = B ) );
    FS_CMP.cands := FS_CMP.cands + Length( rnew );
    if not ok then
        FS_CMP.mismatches := FS_CMP.mismatches + 1;
        Print( "#CMP MISMATCH: ", Length( rnew ), " new vs ", Length( rold ), " old candidates\n" );
    fi;
    return rnew;
end;
FS_HarnessRun := function( fam, c, i )
    local S, r;
    S := FS39_Group( fam, c, i );
    r := FS39_Stage2( S, Concatenation( "harness ", fam, ".", String( i ) ),
                      Concatenation( SCR, "harness/", fam, ".", String( i ), ".log" ), Concatenation( SCR, "harness/", fam, ".", String( i ), "_ckpt.txt" ) );
    Print( "#CMP ", fam, ".", i, ": ", Length( r.descriptions ), " systems, incomplete ", r.incomplete, "; ", FS_CMP, "\n" );
end;
