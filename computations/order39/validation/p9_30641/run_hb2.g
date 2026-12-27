# p9.30641 (parent 2187#6478; helper A's handover of 10:55 UTC 14 December 2026): Stage 2 ran out of memory at -o 8g
# in the first Borel subgroup (|Out_F(S)| = 1; 3 B-classes of proto-essential subgroups of orders [ 6561, 6561, 2187 ];
# P of order 6561 with Out/O_3 = GL(5,3) x GL(2,3) and 26 classes of automizer candidates).  Here: Stage 2 with the
# current defaults and InfoFusionSystems at level 2, to see the step that needs the memory; log and checkpoint in this
# directory (a resumed run continues from the checkpoint).
#   run: gap -q -b -o 6g validation/p9_30641/run_hb2.g > validation/p9_30641/run_hb2.out (14 Dec 11:27 UTC): as run.g, with the
#   hyperfocal bound of validation/q425_trivial_borel/hypbound.g and hypbound2.g for every Borel subgroup (the same
#   failure as q425.201465/201784 there: three proto-essential classes of orders 6561, 6561, 2187 in the trivial Borel
#   subgroup), and the #DBG lines of run_dbg.g for FS_MaxenoughClosureCandidates.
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
    local h, M, T, AutB, W, K, d, i, t, r;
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
    for i in [ 1 .. Length( closures ) ] do
        K := closures[i];
        if Size( K ) = Size( T ) then continue; fi;
        t := Runtime();
        if HasFSClosureData( K ) then d := FSClosureData( K ); else
            d := rec( R := Normalizer( W, K ), Qs := rec() );
            SetFSClosureData( K, d );
        fi;
        if not IsBound( d.NKT ) then d.NKT := Normalizer( K, T ); fi;
        Print( "#DBG   closure ", i, ": |K| = ", Size( K ), ", |N_K(T)| = ", Size( d.NKT ), ", |W : N_W(K)| = ", Index( W, d.R ),
               ", meets Aut_B ", FS_ClosureMeetsAutB( h, d.NKT, T, AutB ), " (", Runtime() - t, " ms), RSS ", FS39_DbgRSS(), "\n" );
    od;
    t := Runtime();
    r := FS39_DbgMaxenoughOrig( F0, P, closures );
    Print( "#DBG maxenough result: ", r = fail, " fail, ", Runtime() - t, " ms, RSS ", FS39_DbgRSS(), "\n" );
    return r;
end;
S := PcGroupCode( 155921098001364143174559841566861057, 3^9 );
Print( "#S |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", class ", NilpotencyClassOfGroup( S ),
       ", rank ", RankPGroup( S ), ", S/S' ", AbelianInvariants( S ), "\n" );
t := Runtime();
FS39_HB_LOGFILE := FS39_Path( "validation/p9_30641/stage2_hb2.log" );
res := FS39_Stage2( S, "p9.30641", FS39_HB_LOGFILE, FS39_Path( "validation/p9_30641/stage2_hb2_ckpt.txt" ) );
Print( "#P p9.30641: ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
Print( "#P DONE\n" );
QUIT;
