# run_hb7.g (15 December 2026, 01:51 UTC): run_hb6.g (below) with validation/q425_trivial_borel/wquot4.g and wquot5.g
# as well (and the timers of wquot5t.g), without the checks of run_hb6.g (FS39_WQ3_CHECK = 0 and no DUAL comparison:
# the DUAL comparison calls the functions of wquot2.g and wquot3.g, which use RepresentativeAction in W).  run_hb6.g,
# resumed after the container restart of 00:27 UTC from its checkpoint (Borels 1-31), started Borel 32 at about
# 00:39 UTC and printed nothing after 00:41:08 UTC: in the DUAL comparison, on the first candidate of the first class
# of order 729 (|N_A(T)| = |Aut_B(P)| = 144, |W| = 3265173504), after the subgroup step.  This is the step where
# Borel 19 of p9.34830 stopped (RepresentativeAction( W, sw, Aut_B(P) ) in the permutation group W, minutes and
# more); wquot5.g builds that element from W/O_3(W) (validation/wquot/notes.md).  Resumed from a copy of
# stage2_hb6_ckpt.txt (Borels 1-31, 0 systems), log stage2_hb7.log.
#   run (in order39): nohup sh validation/p9_30807/launch8.sh > /dev/null 2>&1 &
# Copy of run_hb6.g:
# run_hb6.g (14 December 2026, 17:16 UTC): run_hb5.g (below) with validation/q425_trivial_borel/wquot3.g as well: in
# FS_BorelCompatibleCandidates, for a proto-essential that is not maxenough, the subgroups sw of N_A(T) of order
# |Aut_B(P)| containing T are taken up to N_A(T)-conjugacy (the package takes all of them; same candidates, see the
# header of wquot3.g).  run_hb5.g (wquot2.g) reached candidate 186 of 311 in the first class of order 729 of Borel 7
# by 17:09 UTC, about 1.5 minutes per candidate of order 23040 (547 subgroups sw each), RSS 2.33 GB and growing.
# Checks in this run: (1) FS39_WQ3_CHECK = 14: the first 14 calls of FS39_WQ3_Subs also compute the package's list of
# subgroups and check that each is N_A(T)-conjugate to exactly one representative; (2) DUAL: for the first outermost
# call of FS_BorelCompatibleCandidates with a list of more than 20 candidates and maxenough false, the candidates of
# FS39_WQ2_BorelCompatibleCandidates (wquot2.g: all subgroups) and FS39_WQ3_BorelCompatibleCandidates (wquot3.g) are
# computed for a sub-list (the first 8 and the last 3 candidates) and compared as sets (an Error on a difference).
# Resumed from a copy of stage2_hb5_ckpt.txt (Borels 1-6, 0 systems).
#   run (in order39): nohup sh validation/p9_30807/launch6.sh > /dev/null 2>&1 &
# Copy of run_hb5.g:
# run_hb5.g (14 December 2026, 16:34 UTC): run_hb4.g (below) with validation/q425_trivial_borel/wquot2.g as well: the exact
# W-conjugacy test before the two calls of RepresentativeAction in FS_BorelCompatibleCandidates that wquot.g does not
# reach (the candidates of a proto-essential that is not maxenough).  run_hb4.g reached Borel 7/34 at 16:21 UTC and,
# after "proto-essential of order 6561: 3 compatible automizer candidates", grew from 1.77 GB (16:27) to 2.40 GB
# (16:32) with no further output, as run_hb3.g; it was stopped at 16:32.  In Borel 7 the class of order 6561 has
# candidates, so the classes of order 729 (311 classes of candidates) are not maxenough, and their candidates go
# through RepresentativeAction( W, sw, Aut_B(P) ) with no invariant test.  Here: #DBG lines at the entry and exit of
# FS_BorelCompatibleCandidates (outermost calls: |P|, the kind of the candidates, maxenough, the bound, time, RSS, the
# counters of wquot2.g) and of FS_OvergroupRestrictions, InfoFusionSystems at level 3 inside FS_BorelCompatibleCandidates
# for a class that is not maxenough, and the rest as in run_hb4.g.  Resumed from a copy of stage2_hb4_ckpt.txt
# (Borels 1-6).
#   run (in order39): nohup sh validation/p9_30807/launch5.sh > /dev/null 2>&1 &
# Copy of run_hb4.g:
# run_hb4.g (14 December 2026, 15:57 UTC): run_hb3.g (below) with validation/q425_trivial_borel/hypbound3.g (the exact
# W-conjugacy test of Lemma 4 of validation/q425_trivial_borel/notes.md in the hyperfocal bound) and wquot.g (the same
# test inside the package: FS_SameLayerInvariant and FS_ClosureMeetsAutB answer exactly, so RepresentativeAction in
# W = N_{Aut(P)}(T) runs only for conjugate pairs).  run_hb3.g (from 14:54 UTC) reached Borel 7/34 (the first with
# |Out_F(S)| = 4) at about 15:35 and then grew by about 150 MB a minute after "proto-essential of order 6561: 3 compatible
# automizer candidates" (run_hb3_rss.txt), in the next class (order 729, 311 classes of automizer candidates) with
# no output at InfoFusionSystems level 2; A's 4g and 8g runs ended in the same Borel.  The candidates of that class go
# through FS_SylowNormalizerClass (W-classes of the groups N_A(T)), where a failing RepresentativeAction enumerates a
# W-orbit.  Here: resumed from a copy of stage2_hb3_ckpt.txt (Borels 1-6), with a #DBG line for every call of
# FS_SylowNormalizerClass taking more than 2 s, and the counters of both files at the end.
#   run (in order39): nohup sh validation/p9_30807/launch4.sh > /dev/null 2>&1 &
# p9.30807 (parent 2187#6478; helper A's handover of 14:30 UTC 14 December 2026): Stage 2 ran out of memory at -o 8g
# (13:27-14:28 UTC, resumed from the 4g checkpoint of 13 December with Borels 1-6, all 0 systems) in Borel 7/34, the
# first with |Out_F(S)| = 4 (4 B-classes of proto-essential subgroups of orders [ 6561, 729, 729, 729 ]), after about
# 48 min in that Borel; the 4g run of 13 December ended there too.  Code from A's work/p9/codes_all.txt:
# 30807;2187;6478;32;20138403960341299850409133076870909518677761.  Here: validation/p9_30641/run_hb3.g (the same parent)
# with this group: the hyperfocal bounds hypbound.g/hypbound2.g for every Borel subgroup, the closures K with
# FS_ClosureMeetsAutB false removed before FS_MaxenoughClosureCandidates, and the #DBG lines.  A fresh run (A's checkpoint
# stays on A's machine).
#   run (in order39): gap -q -b -o 8g validation/p9_30807/run_hb3.g > validation/p9_30807/run_hb3.out
# Copy of validation/p9_30641/run_hb3.g:
# p9.30641 (parent 2187#6478; helper A's handover of 10:55 UTC 14 December 2026): Stage 2 ran out of memory at -o 8g
# in the first Borel subgroup (|Out_F(S)| = 1; 3 B-classes of proto-essential subgroups of orders [ 6561, 6561, 2187 ];
# P of order 6561 with Out/O_3 = GL(5,3) x GL(2,3) and 26 classes of automizer candidates).  Here: Stage 2 with the
# current defaults and InfoFusionSystems at level 2, to see the step that needs the memory; log and checkpoint in this
# directory (a resumed run continues from the checkpoint).
#   run: gap -q -b -o 6g validation/p9_30641/run_hb2.g > validation/p9_30641/run_hb2.out (14 Dec 11:27 UTC): as run.g, with the
#   hyperfocal bound of validation/q425_trivial_borel/hypbound.g and hypbound2.g for every Borel subgroup (the same
#   failure as q425.201465/201784 there: three proto-essential classes of orders 6561, 6561, 2187 in the trivial Borel
#   subgroup), and the #DBG lines of run_dbg.g for FS_MaxenoughClosureCandidates.
#   run_hb3.g (14 Dec 12:38 UTC): as run_hb2.g, but the closures K with no W-conjugate of N_K(T) in Aut_B(P)
#   (FS_ClosureMeetsAutB false) are removed before FS_MaxenoughClosureCandidates.  They give no candidate: a candidate
#   A = K^w Aut_B(P) needs N_K(T)^w <= N_A(T) = Aut_B(P), so the coset scan of the package rejects every coset of
#   N_W(K) in W for them (the package itself skips such K only above FS_Options.closureCosetBound).  In run_hb2.g,
#   Borel 2 spent more than 45 minutes building the coset actions (up to 177147 cosets) of 11 such closures.
#   The result is the same; log and checkpoint stage2_hb3.log, stage2_hb3_ckpt.txt.
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/hypbound.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/hypbound2.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/hypbound3.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot2.g" ) );
FS39_WQ3_CHECK := 0;
Read( FS39_Path( "validation/q425_trivial_borel/wquot3.g" ) );
# (run_hb7.g) wquot4.g, wquot5.g and the timers of wquot5t.g
Read( FS39_Path( "validation/q425_trivial_borel/wquot4.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot5.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot5t.g" ) );
SetInfoLevel( InfoFusionSystems, 2 );
# diagnostics: FS_MaxenoughClosureCandidates with |W : N_W(K)| and the resident memory per closure K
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
MakeReadWriteGlobal( "FS_MaxenoughClosureCandidates" );
FS39_DbgMaxenoughOrig := FS_MaxenoughClosureCandidates;
FS_MaxenoughClosureCandidates := function( F0, P, closures )
    local h, M, T, AutB, W, K, d, i, t, r, keep, m;
    h := FS_AutHandle( P );
    M := h.model;
    T := FS_AutSubgroup( h, FS_AutSGenerators( F0, P ) );
    AutB := FS_AutSubgroup( h, FS_AutBGenerators( F0, P ) );
    if IsBound( h.closureNT ) and h.closureNT.T = T then
        W := h.closureNT.W;
    else
        W := Normalizer( M, T );
        h.closureNT := rec( T := T, W := W );
    fi;
    Print( "#DBG maxenough: |P| = ", Size( P ), ", |T| = ", Size( T ), ", |Aut_B(P)| = ", Size( AutB ), ", |W| = ", Size( W ),
           ", ", Length( closures ), " closures, RSS ", FS39_DbgRSS(), "\n" );
    keep := [];
    for i in [ 1 .. Length( closures ) ] do
        K := closures[i];
        if Size( K ) = Size( T ) then Add( keep, K ); continue; fi;
        t := Runtime();
        if HasFSClosureData( K ) then d := FSClosureData( K ); else
            d := rec( R := Normalizer( W, K ), Qs := rec() );
            SetFSClosureData( K, d );
        fi;
        if not IsBound( d.NKT ) then d.NKT := Normalizer( K, T ); fi;
        m := FS_ClosureMeetsAutB( h, d.NKT, T, AutB );
        if m then Add( keep, K ); fi;
        Print( "#DBG   closure ", i, ": |K| = ", Size( K ), ", |N_K(T)| = ", Size( d.NKT ), ", |W : N_W(K)| = ", Index( W, d.R ),
               ", meets Aut_B ", m, " (", Runtime() - t, " ms), RSS ", FS39_DbgRSS(), "\n" );
    od;
    Print( "#DBG maxenough: ", Length( keep ), " of ", Length( closures ), " closures kept (the others meet Aut_B(P) in no W-conjugate of N_K(T))\n" );
    t := Runtime();
    r := FS39_DbgMaxenoughOrig( F0, P, keep );
    Print( "#DBG maxenough result: ", r = fail, " fail, ", Runtime() - t, " ms, RSS ", FS39_DbgRSS(), "\n" );
    return r;
end;
# diagnostics: the slow calls of FS_SylowNormalizerClass
FS39_DbgSNC := rec( calls := 0, slow := 0, ms := 0 );
MakeReadWriteGlobal( "FS_SylowNormalizerClass" );
FS39_DbgSNCOrig := FS_SylowNormalizerClass;
FS_SylowNormalizerClass := function( h, A, NA )
    local t, r, n;
    t := Runtime();
    r := FS39_DbgSNCOrig( h, A, NA );
    t := Runtime() - t;
    FS39_DbgSNC.calls := FS39_DbgSNC.calls + 1; FS39_DbgSNC.ms := FS39_DbgSNC.ms + t;
    if t > 2000 then
        FS39_DbgSNC.slow := FS39_DbgSNC.slow + 1;
        n := 0;
        if IsBound( h.closureNT.classes ) then n := Sum( h.closureNT.classes, x -> Length( x.reps ) ); fi;
        Print( "#DBG SylowNormalizerClass: |A| = ", Size( A ), ", |N_A(T)| = ", Size( NA ), ", class ", r.c, ", ", n,
               " registered classes, ", t, " ms, RSS ", FS39_DbgRSS(), ", wquot ", FS39_WQ_STATS, "\n" );
    fi;
    return r;
end;
MakeReadOnlyGlobal( "FS_SylowNormalizerClass" );
# diagnostics (run_hb5.g): the outermost calls of FS_BorelCompatibleCandidates and FS_OvergroupRestrictions
FS39_DbgWQ3 := rec( calls := 0, ms := 0, slow := 0, maxms := 0, dual := 1 );  # (run_hb7.g) dual := 1: no DUAL comparison
FS39_DbgWQ3SubsOrig := FS39_WQ3_Subs;
FS39_WQ3_Subs := function( NA, T, AutB )
    local t, r;
    t := Runtime();
    r := FS39_DbgWQ3SubsOrig( NA, T, AutB );
    t := Runtime() - t;
    FS39_DbgWQ3.calls := FS39_DbgWQ3.calls + 1; FS39_DbgWQ3.ms := FS39_DbgWQ3.ms + t;
    if t > FS39_DbgWQ3.maxms then FS39_DbgWQ3.maxms := t; fi;
    if t > 2000 or FS39_DbgWQ3.calls mod 100 = 1 then
        if t > 2000 then FS39_DbgWQ3.slow := FS39_DbgWQ3.slow + 1; fi;
        Print( "#DBG WQ3 call ", FS39_DbgWQ3.calls, ": |N_A(T)| = ", Size( NA ), ", |T| = ", Size( T ), ", |Aut_B(P)| = ",
               Size( AutB ), ", ", Length( r ), " representatives, ", t, " ms, RSS ", FS39_DbgRSS(), ", stats ", FS39_WQ3_STATS, "\n" );
    fi;
    return r;
end;
FS39_DualBCC := function( arg )
    local cc, idx, sub, a2, a3, t, r2, r3, t2, t3, same;
    cc := arg[3];
    idx := Set( Concatenation( [ 1 .. 8 ], [ Length( cc ) - 2 .. Length( cc ) ] ) );
    sub := cc{ idx };
    a3 := ShallowCopy( arg ); a3[3] := sub;
    a2 := ShallowCopy( arg ); a2[3] := sub;
    t := Runtime(); r3 := CallFuncList( FS39_WQ3_BorelCompatibleCandidates, a3 ); t3 := Runtime() - t;
    t := Runtime(); r2 := CallFuncList( FS39_WQ2_BorelCompatibleCandidates, a2 ); t2 := Runtime() - t;
    same := Length( r2 ) = Length( r3 ) and ForAll( r3, K -> ForAny( r2, L -> Size( L ) = Size( K ) and L = K ) );
    FS39_DbgWQ3.dual := FS39_DbgWQ3.dual + 1;
    Print( "#DUAL |P| = ", Size( arg[2] ), ", candidates ", idx, " of ", Length( cc ), " (orders ", List( sub, Size ),
           "): wquot2.g ", Length( r2 ), " candidates (", t2, " ms), wquot3.g ", Length( r3 ), " candidates (", t3,
           " ms), same set ", same, ", RSS ", FS39_DbgRSS(), "\n" );
    if not same then Error( "run_hb6.g: wquot2.g and wquot3.g differ" ); fi;
end;
FS39_DbgBCC := rec( depth := 0 );
MakeReadWriteGlobal( "FS_BorelCompatibleCandidates" );
FS39_DbgBCCOrig := FS_BorelCompatibleCandidates;
FS_BorelCompatibleCandidates := function( arg )
    local P, cc, kind, bnd, t, r, lev;
    if FS39_DbgBCC.depth > 0 then
        FS39_DbgBCC.depth := FS39_DbgBCC.depth + 1;
        r := CallFuncList( FS39_DbgBCCOrig, arg );
        FS39_DbgBCC.depth := FS39_DbgBCC.depth - 1;
        return r;
    fi;
    P := arg[2]; cc := arg[3];
    if IsRecord( cc ) and IsBound( cc.kind ) then kind := Concatenation( cc.kind, " (", String( FS_CandCount( cc ) ), ")" );
    elif IsRecord( cc ) then kind := Concatenation( "frame (", String( FS_CandCount( cc ) ), ")" );
    else kind := Concatenation( "list (", String( Length( cc ) ), ")" ); fi;
    bnd := "none";
    if Length( arg ) > 4 and IsRecord( arg[5] ) and IsBound( arg[5].kind ) then bnd := arg[5].kind; fi;
    Print( "#DBG BCC start: |P| = ", Size( P ), ", candidates ", kind, ", maxenough ", arg[4], ", bound ", bnd,
           ", RSS ", FS39_DbgRSS(), ", wquot2 ", FS39_WQ2_STATS, "\n" );
    if FS39_DbgWQ3.dual = 0 and not arg[4] and IsList( cc ) and Length( cc ) > 20 then
        FS39_DbgBCC.depth := 1; CallFuncList( FS39_DualBCC, arg ); FS39_DbgBCC.depth := 0;
    fi;
    lev := InfoLevel( InfoFusionSystems );
    if not arg[4] then SetInfoLevel( InfoFusionSystems, 3 ); fi;
    t := Runtime();
    FS39_DbgBCC.depth := 1;
    r := CallFuncList( FS39_DbgBCCOrig, arg );
    FS39_DbgBCC.depth := 0;
    SetInfoLevel( InfoFusionSystems, lev );
    Print( "#DBG BCC end: |P| = ", Size( P ), ", ", Length( r ), " candidates, ", Runtime() - t, " ms, RSS ", FS39_DbgRSS(),
           ", wquot2 ", FS39_WQ2_STATS, ", wquot ", FS39_WQ_STATS, "\n" );
    return r;
end;
MakeReadOnlyGlobal( "FS_BorelCompatibleCandidates" );
MakeReadWriteGlobal( "FS_OvergroupRestrictions" );
FS39_DbgORestOrig := FS_OvergroupRestrictions;
FS_OvergroupRestrictions := function( F0, P, bound )
    local t, r;
    Print( "#DBG OvergroupRestrictions start: |P| = ", Size( P ), ", kind ", bound.kind, ", RSS ", FS39_DbgRSS(), "\n" );
    t := Runtime();
    r := FS39_DbgORestOrig( F0, P, bound );
    Print( "#DBG OvergroupRestrictions end: ", Runtime() - t, " ms, RSS ", FS39_DbgRSS(), "\n" );
    return r;
end;
MakeReadOnlyGlobal( "FS_OvergroupRestrictions" );
S := PcGroupCode( 20138403960341299850409133076870909518677761, 3^9 );
Print( "#S |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", class ", NilpotencyClassOfGroup( S ),
       ", rank ", RankPGroup( S ), ", S/S' ", AbelianInvariants( S ), "\n" );
t := Runtime();
FS39_HB_LOGFILE := FS39_Path( "validation/p9_30807/stage2_hb7.log" );
res := FS39_Stage2( S, "p9.30807", FS39_HB_LOGFILE, FS39_Path( "validation/p9_30807/stage2_hb7_ckpt.txt" ) );
Print( "#P p9.30807: ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
Print( "#P wquot.g statistics: ", FS39_WQ_STATS, "\n" );
Print( "#P wquot2.g statistics: ", FS39_WQ2_STATS, "\n" );
Print( "#P wquot3.g statistics: ", FS39_WQ3_STATS, ", timing ", FS39_DbgWQ3, "\n" );
Print( "#P hypbound3.g statistics: ", FS39_HB3_STATS, "\n" );
Print( "#P FS_SylowNormalizerClass: ", FS39_DbgSNC, "\n" );
Print( "#P wquot4.g statistics: ", FS39_WQ4_STATS, "\n#P wquot5.g statistics: ", FS39_WQ5_STATS, "\n#P wquot5t.g timers: ", FS39_WQ5T_TOTAL, "\n" );
Print( "#P DONE\n" );
QUIT;
