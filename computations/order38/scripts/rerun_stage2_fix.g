#############################################################################
##
##  rerun_stage2_fix.g
##
##  Recomputation of the Stage 2 results after the fix of the restricted
##  closure candidates (package commit "fix the restricted closure
##  candidates"): the groups whose Stage 2 result dates from after
##  18 October 13:16 (commit 9b90515, which introduced the error).  The new
##  results are written to data/stage2_fix_<k>.txt (one file per process,
##  same format as data/stage2.txt), the logs to logs/stage2fix/<id>.log;
##  data/stage2.txt is left alone until the comparison is done.
##    FS38_RerunStage2Fix( ids, k )
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_RerunStage2Fix := function( ids, k )
    local outfile, done, f, line, id, S, t, r, newline;
    outfile := Concatenation( FS_Repo( "order38/data/stage2_fix_" ), String( k ), ".txt" );
    # resumable: skip the ids already in the output file
    done := [];
    if IsExistingFile( outfile ) then
        f := InputTextFile( outfile );
        line := ReadLine( f );
        while line <> fail do
            if Length( line ) > 1 then Add( done, Int( SplitString( line, ";" )[1] ) ); fi;
            line := ReadLine( f );
        od;
        CloseStream( f );
    fi;
    for id in ids do
        if id in done then continue; fi;
        S := SmallGroup( 6561, id );
        t := Runtime();
        r := CALL_WITH_CATCH( FS38_Stage2, [ S, Concatenation( "SmallGroup(6561,", String( id ), ")" ),
                  Concatenation( FS_Repo( "order38/logs/stage2fix/" ), String( id ), ".log" ), rec() ] );
        if r[1] then
            newline := Concatenation( String( id ), ";", String( Length( r[2].systems ) ), ";", String( Runtime() - t ), ";",
                      JoinStringsWithSeparator( List( r[2].descriptions, FS38_DescLine ), " | " ) );
            if IsBound( r[2].incomplete ) and r[2].incomplete then Append( newline, ";INCOMPLETE" ); fi;
        else
            newline := Concatenation( String( id ), ";error;", String( r[2] ) );
        fi;
        AppendTo( outfile, newline, "\n" );
    od;
end;
