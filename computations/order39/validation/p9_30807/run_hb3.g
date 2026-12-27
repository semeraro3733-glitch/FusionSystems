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
S := PcGroupCode( 20138403960341299850409133076870909518677761, 3^9 );
Print( "#S |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", class ", NilpotencyClassOfGroup( S ),
       ", rank ", RankPGroup( S ), ", S/S' ", AbelianInvariants( S ), "\n" );
t := Runtime();
FS39_HB_LOGFILE := FS39_Path( "validation/p9_30807/stage2_hb3.log" );
res := FS39_Stage2( S, "p9.30807", FS39_HB_LOGFILE, FS39_Path( "validation/p9_30807/stage2_hb3_ckpt.txt" ) );
Print( "#P p9.30807: ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
Print( "#P DONE\n" );
QUIT;
