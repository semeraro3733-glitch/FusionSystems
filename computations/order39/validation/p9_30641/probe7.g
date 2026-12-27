# probe7.g (14 December 2026, 15:15 UTC): p9.30641, Borel 7/16 only.  run_hb3.g (from 12:40 UTC) finished Borel 6 at
# 14:23 UTC and then printed nothing more (not even the B-classes line of Borel 7), so the time goes into the
# hyperfocal bound of hypbound2.g (FS39_BorelHypBound), which runs before the package function.  This probe
# resumes from a copy of the checkpoint (Borels 1-6), replaces FS39_BorelHypBound by a copy of it with a timed line
# for every step (#T lines: maxenough test, class data, Aut_B(P), complements, subgroups, each W-conjugacy test
# RepresentativeAction( W, N_K(T), Z )) and stops after the bound of the first Borel subgroup it meets (Borel 7).
#   run (in order39): gap -q -b -o 4g validation/p9_30641/probe7.g > validation/p9_30641/probe7.out
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/hypbound.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/hypbound2.g" ) );
SetInfoLevel( InfoFusionSystems, 2 );
FS39_PT := function( arg )
    local s;
    s := Concatenation( List( arg, String ) );
    Print( "#T ", s, " [", Runtime(), " ms]\n" );
end;
FS39_BorelHypBound := function( S, borel, proto, classcands )
    local p, F0, kgens, U, info, me, i, P, N, d, AB, Hc, subs, Y, nk, j, NK, ok, m, SK, H, Hold, t, Z, r;
    p := PrimePGroup( S );
    FS_RealizeBorel( borel );
    F0 := FusionSystem( S, borel.gens, [], [] );
    F0!.cpl := FS_ComplementDataOfBorel( S, borel );
    kgens := borel.gens;
    U := []; info := []; me := [];
    FS39_PT( "bound: |Out_F(S)| = ", Size( borel.model ), ", ", Length( proto.sreps ), " S-classes of orders ", List( proto.sreps, Size ) );
    for i in [ 1 .. Length( proto.sreps ) ] do
        P := proto.sreps[i];
        N := Normalizer( S, P );
        me[i] := not ForAny( proto.sreps, Q -> Size( Q ) >= Size( N ) and
                     ForAny( RightTransversal( S, Normalizer( S, Q ) ), g -> IsSubset( Q^g, N ) ) );
        FS39_PT( "class ", i, ": |P| = ", Size( P ), ", maxenough ", me[i] );
        if not me[i] then
            U[i] := P; Add( info, [ Size( P ), "not maxenough" ] ); continue;
        fi;
        d := FS39_HB2_ClassData( S, F0, proto, classcands, i );
        FS39_PT( "class ", i, ": class data, closures ", d.closures );
        if not d.closures then
            U[i] := P; Add( info, [ Size( P ), "not closures" ] ); continue;
        fi;
        AB := FS_AutSubgroup( d.h, FS_AutBGenerators( F0, P ) );
        FS39_PT( "class ", i, ": |Aut_B(P)| = ", Size( AB ), ", |T| = ", Size( d.T ), ", |W| = ", Size( d.W ), ", ", Length( d.comms ), " closures, |N_K(T)| ", List( d.nts, Size ) );
        if not IsSubset( AB, d.T ) or Size( AB ) mod Size( d.T ) <> 0 then
            Error( "hypbound2.g: Aut_S(P) not in Aut_B(P)" );
        fi;
        subs := fail;
        Y := TrivialSubgroup( P ); nk := 0;
        for j in [ 1 .. Length( d.comms ) ] do
            NK := d.nts[j];
            if Size( NK ) = Size( d.T ) then
                ok := true;
            elif Size( AB ) mod Size( NK ) <> 0 then
                ok := false;
            else
                if subs = fail then
                    Hc := ComplementClassesRepresentatives( AB, d.T );
                    FS39_PT( "class ", i, ": ", Length( Hc ), " complement classes, |Hc[1]| = ", Size( Hc[1] ) );
                    if Length( Hc ) = 0 then Error( "hypbound2.g: no complement of T in Aut_B(P)" ); fi;
                    subs := List( AllSubgroups( Hc[1] ), C0 -> ClosureGroup( d.T, C0 ) );
                    FS39_PT( "class ", i, ": ", Length( subs ), " subgroups T C0, orders ", List( subs, Size ) );
                fi;
                m := Size( NK );
                ok := false;
                for Z in Filtered( subs, Z -> Size( Z ) = m ) do
                    t := Runtime();
                    r := RepresentativeAction( d.W, NK, Z );
                    FS39_PT( "class ", i, ", closure ", j, ": RepresentativeAction( W, N_K(T), Z ), |N_K(T)| = ", m, ": ", r <> fail, " (", Runtime() - t, " ms)" );
                    if r <> fail then ok := true; break; fi;
                od;
            fi;
            if ok then
                nk := nk + 1;
                Y := ClosureGroup( Y, d.comms[j] );
            fi;
        od;
        U[i] := FS39_HB2_Inv( P, Y, d.Wauts, [] );
        FS39_PT( "class ", i, ": ", nk, " closures used, |U(P)| = ", Size( U[i] ) );
        Add( info, [ Size( P ), Size( AB ) / Size( d.T ), Length( d.comms ), nk, Size( U[i] ) ] );
    od;
    SK := FS39_HB2_Comm( S, kgens );
    FS39_PT( "|[S, K]| = ", Size( SK ) );
    H := ClosureGroup( SK, Concatenation( [ One( S ) ], Concatenation( List( U, GeneratorsOfGroup ) ) ) );
    repeat
        Hold := Size( H );
        H := NormalClosure( S, H );
        H := FS39_HB2_Inv( S, H, kgens, [] );
    until Size( H ) = Hold;
    FS39_PT( "|H| = ", Size( H ), "; classes ", info );
    Print( "#P probe7: bound of the first Borel subgroup after the checkpoint done\n" );
    QuitGap( 0 );
    return rec( H := H, SK := SK, classes := info, maxenough := me, sizes := List( U, Size ) );
end;
S := PcGroupCode( 155921098001364143174559841566861057, 3^9 );
FS39_HB_LOGFILE := FS39_Path( "validation/p9_30641/probe7.log" );
res := FS39_Stage2( S, "p9.30641", FS39_HB_LOGFILE, FS39_Path( "validation/p9_30641/probe7_ckpt.txt" ) );
Print( "#P probe7: Stage 2 returned without stopping\n" );
QUIT;
