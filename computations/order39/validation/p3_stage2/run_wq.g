# run_wq.g (14 December 2026, 19:40 UTC): Stage 2 of one group of family p3, continued from its checkpoint, with the
# additions of scripts/stage2_wq.g (hyperfocal bound for every Borel subgroup, exact W-conjugacy test, N_A(T)-classes,
# closures that meet Aut_B(P)); none of them changes the set of systems found (the header of scripts/stage2_wq.g).
# The local p3 loop (scripts/helper_follow.sh p3) computes Stage 1b and Stage 2 in batches (scripts/stage1b2_batch.g,
# each GAP process stopped after 3600 s).  A group whose Stage 2 did not end inside its batch is continued here exactly
# as FS39_RunStage2( "p3", 0, ID ) would do it (the same log, checkpoint, result log and data/systems file, the random
# seed 1 of the run), with the group rebuilt from its code in data/stage1a/p3/u<unit>_codes.txt (data/groups/p3.txt is
# a working file of the loop which holds only the groups of its current step).  validation/p3_stage2/queue.sh runs it.
#   run (in order39): gap -q -b -o 6g -l ";<gap root>" validation/p3_stage2/run_wq.g -c 'FS39_P3Resume( ID, CODE ); QUIT;'
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/stage2_wq.g" ) );
SetInfoLevel( InfoFusionSystems, 1 );

FS39_P3Resume := function( id, code )
    local label, S, t, res, line, f, out, k;
    label := Concatenation( "p3.", String( id ) );
    Print( "#CODE ", label, " ", code, "\n" );
    S := PcGroupCode( code, FS39_ORDER );
    FS39_PresetAut( "p3", id, S );
    Print( "#S ", label, ": |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", class ",
           NilpotencyClassOfGroup( S ), ", rank ", RankPGroup( S ), ", S/S' ", AbelianInvariants( S ), "\n" );
    if IsExistingFile( FS39_Path( "data/borels/", label, ".g" ) ) then
        FS_Options.borelListFile := FS39_Path( "data/borels/", label, ".g" );
    fi;
    t := Runtime();
    res := FS39_Stage2( S, Concatenation( "the group ", label, " of order 3^9" ),
                        FS39_Path( "logs/stage2_", label, ".log" ), FS39_Path( "logs/stage2_", label, "_ckpt.txt" ) );
    line := Concatenation( label, ";", String( Length( res.descriptions ) ), ";", String( res.time ), ";",
                           JoinStringsWithSeparator( res.descriptions, " | " ) );
    if res.incomplete then line := Concatenation( line, ";INCOMPLETE" ); fi;
    PrintTo( FS39_Path( "logs/stage2_", label, "_result.log" ), "" );
    FS39_AppendLine( FS39_Path( "logs/stage2_", label, "_result.log" ), line );
    if Length( res.data ) > 0 then
        f := FS39_Path( "data/systems/", label, ".g" );
        out := OutputTextFile( f, false ); SetPrintFormattingStatus( out, false );
        AppendTo( out, "# the saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on the group ", label,
                  " of order 3^9 (data/groups): for each the description and the data of FS39_SystemData (scripts/stage2.g)\n" );
        AppendTo( out, "FS39_SYSTEMS := [\n" );
        for k in [ 1 .. Length( res.data ) ] do
            AppendTo( out, "rec( desc := \"", res.descriptions[k], "\",\n     data := ", res.data[k], " ),\n" );
        od;
        AppendTo( out, "];\n" );
        CloseStream( out );
    fi;
    Print( "#P ", label, ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", res.time,
           " ms (this run ", Runtime() - t, " ms)\n" );
    Print( "#P DONE\n" );
end;
