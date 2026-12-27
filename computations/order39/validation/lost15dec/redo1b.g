#############################################################################
##
##  redo1b.g   Stage 1b again for the groups whose Stage 1b lines were lost in
##             the stop of 15 December 2026 (25 December 2026).
##
##  data/stage1b/<fam>_lost15dec.txt (scripts/lost15dec.py) holds lines that
##  were inferred from the Stage 2 results and the counts published at 03:33
##  UTC on 15 December; the reasons of the rejections are not known.  This
##  file computes Stage 1b again for such groups, with the code of a Stage 1b
##  process of the batch runner (scripts/stage1b2_batch.g, which reads
##  scripts/stage1b.g, scripts/stage2_batch.g and the shortcuts of Stage 1a),
##  but without Stage 2: FS39_RunStage1b as in scripts/stage1b.g.  The codes
##  of the groups are read from data/groups/<fam>.txt and from the code files
##  of the units, data/stage1a/<fam>/u<i>_codes.txt (two codes for one index
##  are an error).
##
##  usage (from order39/): sh validation/lost15dec/run_redo1b.sh <fam>
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage1b2_batch.g" ) );

FS39_LostCodes := function( fam )
    local res, files, f, line, w, i;
    res := [];
    files := [ FS39_Path( "data/groups/", fam, ".txt" ) ];
    if IsDirectoryPath( FS39_Path( "data/stage1a/", fam ) ) then
        Append( files, List( Filtered( DirectoryContents( FS39_Path( "data/stage1a/", fam ) ),
                                       f -> Length( f ) > 10 and f{[ Length( f ) - 9 .. Length( f ) ]} = "_codes.txt" ),
                             f -> FS39_Path( "data/stage1a/", fam, "/", f ) ) );
    fi;
    for f in files do
        if not IsExistingFile( f ) then continue; fi;
        for line in SplitString( StringFile( f ), "\n" ) do
            if Length( line ) = 0 then continue; fi;
            w := SplitString( line, ";" );
            i := Int( w[1] );
            if IsBound( res[ i ] ) and res[ i ].code <> Int( w[5] ) then
                Error( "two different codes for ", fam, ".", i );
            fi;
            res[ i ] := rec( idx := i, porder := Int( w[2] ), pid := Int( w[3] ), age := Int( w[4] ), code := Int( w[5] ) );
        od;
    od;
    return res;
end;

FS39_RedoLost1b := function( fam, ids, file )
    FS39_FamilyCache.( fam ) := FS39_LostCodes( fam );
    FS39_RunStage1b( fam, 0, ids, file );
end;
