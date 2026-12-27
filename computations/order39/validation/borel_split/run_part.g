# run_part.g (14 December 2026, 23:45 UTC; version 2 at 23:55 UTC): one part of the Borel loop of FS39_Stage2 (scripts/stage2.g) for one group, so that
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
# The file logs/stage2_<label>_part<tag>_keys.txt (in the directory of the part checkpoint) lists the header and,
# for every Borel subgroup in the order of this run, its key (FS39_BorelKey, the key of the checkpoint) and a
# fingerprint: a hash of the generators of its model in Out(S) and, if it has them, of the images of the pcgs of S
# under its generators in Aut(S) (FS39_BorelFingerprint).  The key alone can be coarse (the order and the abelian
# invariants of Out_F(S)), so equal key files, with the fingerprints, mean the same Borel list in the same order;
# merge_ckpt.py --keys compares them.  (Version 2, 14 December 2026, 23:55 UTC: the fingerprints; and FS39_PartRun
# builds S as FS39_RunStage2 does, PcGroupCode and FS39_PresetAut with nothing else computed before FS39_Stage2.)
#
#   run (in order39, stdin from /dev/null):
#   gap -q -b -o 8g -l ";<gap root>" validation/borel_split/run_part.g \
#       -c 'FS39_PartRun( "p9", 34830, CODE, [ 120 .. 149 ], "x1" ); QUIT;' < /dev/null > PART.out
#   (an optional sixth argument names the directory of the part log, checkpoint and key file, default "logs")
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/stage2_wq.g" ) );
SetInfoLevel( InfoFusionSystems, 1 );

FS39_PART := fail;
FS39_PART_FP := [];
FS39_FPHash := function( hash, list )
    local e;
    for e in list do hash := ( hash * 1000003 + e + 1 ) mod 2305843009213693951; od;
    return ( hash * 1000003 + 12345 ) mod 2305843009213693951;
end;
FS39_BorelFingerprint := function( b )
    local hash, K, g, x, src, pcgs, n;
    hash := 7;
    if IsBound( b.model ) then
        K := b.model;
        for g in GeneratorsOfGroup( K ) do
            if IsPerm( g ) then
                n := Maximum( 1, LargestMovedPoint( K ) );
                hash := FS39_FPHash( hash, ListPerm( g, n ) );
            elif IsMultiplicativeElementWithInverseByPolycyclicCollector( g ) then
                hash := FS39_FPHash( hash, Flat( ExtRepOfObj( g ) ) );
            else
                hash := FS39_FPHash( hash, List( String( g ), IntChar ) );
            fi;
        od;
    fi;
    if IsBound( b.gens ) and Length( b.gens ) > 0 then
        src := Source( b.gens[1] );
        pcgs := Pcgs( src );
        for g in b.gens do
            for x in pcgs do hash := FS39_FPHash( hash, ExponentsOfPcElement( pcgs, ImagesRepresentative( g, x ) ) ); od;
        od;
        return Concatenation( "MG", String( hash ) );
    fi;
    return Concatenation( "M", String( hash ) );
end;
FS39_BorelKeyFull := FS39_BorelKey;
FS39_BorelKey := function( b )
    if FS39_PART <> fail then Add( FS39_PART_FP, FS39_BorelFingerprint( b ) ); fi;
    return FS39_BorelKeyFull( b );
end;
FS39_ReadCheckpointFull := FS39_ReadCheckpoint;
FS39_ReadCheckpoint := function( ckfile, hdr, keys )
    local done, i, out, mine, old, fp;
    if FS39_PART = fail then return FS39_ReadCheckpointFull( ckfile, hdr, keys ); fi;
    out := OutputTextFile( FS39_PART.keysfile, false ); SetPrintFormattingStatus( out, false );
    AppendTo( out, hdr, "\n" );
    fp := FS39_PART_FP{ [ Length( FS39_PART_FP ) - Length( keys ) + 1 .. Length( FS39_PART_FP ) ] };
    for i in [ 1 .. Length( keys ) ] do AppendTo( out, i, " ", keys[i], " ", fp[i], "\n" ); od;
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
    # as FS39_Group and FS39_RunStage2 (scripts/common.g, scripts/stage2.g): nothing else is computed before FS39_Stage2
    S := PcGroupCode( code, FS39_ORDER );
    FS39_PresetAut( fam, id, S );
    if IsExistingFile( FS39_Path( "data/borels/", label, ".g" ) ) then
        FS_Options.borelListFile := FS39_Path( "data/borels/", label, ".g" );
    fi;
    Print( "#PART ", label, " part ", tag, ": Borel subgroups ", which, "\n" );
    FS39_PART := rec( which := which, keysfile := FS39_Path( base, "_keys.txt" ) );
    FS39_PART_FP := [];
    t := Runtime();
    res := FS39_Stage2( S, Concatenation( "the group ", label, " of order 3^9, part ", tag ),
                        FS39_Path( base, ".log" ), FS39_Path( base, "_ckpt.txt" ) );
    FS39_PART := fail;
    Print( "#PART ", label, " part ", tag, ": ", Length( res.descriptions ), " systems in its Borel subgroups, incomplete ",
           res.incomplete, ", ", res.time, " ms (this run ", Runtime() - t, " ms)\n" );
    for x in res.descriptions do Print( "#PART   ", x, "\n" ); od;
    Print( "#S ", label, ": |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", class ",
           NilpotencyClassOfGroup( S ), ", rank ", RankPGroup( S ), ", S/S' ", AbelianInvariants( S ), "\n" );
    Print( "#PART DONE\n" );
end;

# A normal run of FS39_Stage2 (no part) with the log and checkpoint of the group in the directory dir, for tests
# (the result is printed, no result log is written).
FS39_FullRun := function( fam, id, code, dir )
    local label, S, t, res, x;
    label := Concatenation( fam, ".", String( id ) );
    S := PcGroupCode( code, FS39_ORDER );
    FS39_PresetAut( fam, id, S );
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
