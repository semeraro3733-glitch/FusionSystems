# run_part.g (14 December 2026, 23:45 UTC): one part of the Borel loop of FS39_Stage2 (scripts/stage2.g) for one group, so that
# the Borel loop of a slow group can be shared by several machines.  Notes: validation/borel_split/notes.md.
#
# FS39_Stage2 reads its checkpoint with the global function FS39_ReadCheckpoint and computes, in the order 1 .. nb,
# every Borel subgroup that is not in the list this function returns.  This file wraps that function: while
# FS39_PartRun runs, the Borel subgroups outside the given list count as done with no systems, so only the given
# ones are computed, into a part checkpoint of their own (the same format and header as the checkpoint of the
# group).  Nothing else of FS39_Stage2 changes: the same setup (with the random sources reset to FS39_SEED, so the
# same Borel list in the same order), the same computation in each Borel subgroup.  The part run writes no result
# log and no data/systems file; its line "#PART ... systems" counts only its own Borel subgroups.
#
# validation/borel_split/merge_ckpt.py joins the checkpoint of the group and the part checkpoints (same header,
# and the same key, the same descriptions and data where a Borel subgroup is in two of them).  A normal run of the
# group from the joined checkpoint then computes only the Borel subgroups that are in none of them and writes the
# result as usual.  Systems in different Borel subgroups are not isomorphic (scripts/stage2.g), so the counts add.
#
# The file logs/stage2_<label>_part<tag>_keys.txt (in the directory of the part checkpoint) lists the header and
# the key of every Borel subgroup in the order of this run.  The key of a Borel subgroup not lifted yet includes a
# fingerprint of the generators of its image in Aut(S)/O_3(Aut(S)) (FS39_BorelKey), so equal key files mean the
# same Borel list in the same order; merge_ckpt.py --keys compares them.
#
#   run (in order39, stdin from /dev/null):
#   gap -q -b -o 8g -l ";<gap root>" validation/borel_split/run_part.g \
#       -c 'FS39_PartRun( "p9", 34830, CODE, [ 120 .. 149 ], "x1" ); QUIT;' < /dev/null > PART.out
#   (an optional sixth argument names the directory of the part log, checkpoint and key file, default "logs")
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/stage2_wq.g" ) );
SetInfoLevel( InfoFusionSystems, 1 );

FS39_PART := fail;
FS39_ReadCheckpointFull := FS39_ReadCheckpoint;
FS39_ReadCheckpoint := function( ckfile, hdr, keys )
    local done, i, out, mine, old;
    if FS39_PART = fail then return FS39_ReadCheckpointFull( ckfile, hdr, keys ); fi;
    out := OutputTextFile( FS39_PART.keysfile, false ); SetPrintFormattingStatus( out, false );
    AppendTo( out, hdr, "\n" );
    for i in [ 1 .. Length( keys ) ] do AppendTo( out, i, " ", keys[i], "\n" ); od;
    CloseStream( out );
    done := FS39_ReadCheckpointFull( ckfile, hdr, keys );
    if done = fail then
        if IsReadableFile( ckfile ) and Length( StringFile( ckfile ) ) > 0 then
            # never overwrite a part checkpoint of another Borel list
            old := SplitString( StringFile( ckfile ), "\n" )[1];
            Print( "#PART ERROR: ", ckfile, " has the header ", old, " (or a block with another key), this run ", hdr, "\n" );
            ForceQuitGap( 1 );
        fi;
        done := [];
        PrintTo( ckfile, hdr, "\n" );
    fi;
    mine := Filtered( FS39_PART.which, i -> i <= Length( keys ) );
    Print( "#PART ", hdr, ": ", Length( keys ), " Borel subgroups; this part has ", Length( mine ), " of them (",
           Number( mine, i -> IsBound( done[i] ) ), " already in its checkpoint)\n" );
    for i in [ 1 .. Length( keys ) ] do
        if not i in FS39_PART.which and not IsBound( done[i] ) then
            done[i] := rec( descs := [], data := [], incomplete := false, ms := 0 );
        fi;
    od;
    return done;
end;

FS39_PartRun := function( arg )
    local fam, id, code, which, tag, dir, label, base, S, t, res, x;
    fam := arg[1]; id := arg[2]; code := arg[3]; which := Set( arg[4] ); tag := arg[5];
    if Length( arg ) >= 6 then dir := arg[6]; else dir := "logs"; fi;
    label := Concatenation( fam, ".", String( id ) );
    base := Concatenation( dir, "/stage2_", label, "_part", tag );
    Print( "#CODE ", label, " ", code, "\n" );
    S := PcGroupCode( code, FS39_ORDER );
    FS39_PresetAut( fam, id, S );
    Print( "#S ", label, ": |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", class ",
           NilpotencyClassOfGroup( S ), ", rank ", RankPGroup( S ), ", S/S' ", AbelianInvariants( S ), "\n" );
    if IsExistingFile( FS39_Path( "data/borels/", label, ".g" ) ) then
        FS_Options.borelListFile := FS39_Path( "data/borels/", label, ".g" );
    fi;
    Print( "#PART ", label, " part ", tag, ": Borel subgroups ", which, "\n" );
    FS39_PART := rec( which := which, keysfile := FS39_Path( base, "_keys.txt" ) );
    t := Runtime();
    res := FS39_Stage2( S, Concatenation( "the group ", label, " of order 3^9, part ", tag ),
                        FS39_Path( base, ".log" ), FS39_Path( base, "_ckpt.txt" ) );
    FS39_PART := fail;
    Print( "#PART ", label, " part ", tag, ": ", Length( res.descriptions ), " systems in its Borel subgroups, incomplete ",
           res.incomplete, ", ", res.time, " ms (this run ", Runtime() - t, " ms)\n" );
    for x in res.descriptions do Print( "#PART   ", x, "\n" ); od;
    Print( "#PART DONE\n" );
end;

# A normal run of FS39_Stage2 (no part) with the log and checkpoint of the group in the directory dir, for tests
# (the result is printed, no result log is written).
FS39_FullRun := function( fam, id, code, dir )
    local label, S, t, res, x;
    label := Concatenation( fam, ".", String( id ) );
    S := PcGroupCode( code, FS39_ORDER );
    FS39_PresetAut( fam, id, S );
    Print( "#S ", label, ": |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", class ",
           NilpotencyClassOfGroup( S ), ", rank ", RankPGroup( S ), ", S/S' ", AbelianInvariants( S ), "\n" );
    if IsExistingFile( FS39_Path( "data/borels/", label, ".g" ) ) then
        FS_Options.borelListFile := FS39_Path( "data/borels/", label, ".g" );
    fi;
    t := Runtime();
    res := FS39_Stage2( S, Concatenation( "the group ", label, " of order 3^9" ),
                        FS39_Path( dir, "/stage2_", label, ".log" ), FS39_Path( dir, "/stage2_", label, "_ckpt.txt" ) );
    Print( "#P ", label, ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", res.time,
           " ms (this run ", Runtime() - t, " ms)\n" );
    for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
    Print( "#P DONE\n" );
end;
