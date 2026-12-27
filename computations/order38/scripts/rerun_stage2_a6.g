#############################################################################
##
##  rerun_stage2_a6.g
##
##  Recomputation of the Stage 2 results that used a row of the GL_5(3) or
##  GL_6(3) look-up table which grew on 14 December 2026 (the missing A6
##  candidates, data/gl56_a6_extra.g, read by scripts/reduce.g): the groups
##  with an elementary abelian candidate of rank 5 or 6 and N_S(E)/E = 3^2
##  whose T lies in GL_5 rows 3, 4 or GL_6 rows 5, 7, 8, 9, 10
##  (order39/validation/gl_a6/probe.g).  The new results are written to
##  data/stage2_a6_<k>.txt (one file per process, same format as
##  data/stage2.txt), the logs to logs/stage2a6/<id>.log; data/stage2.txt is
##  left alone until the comparison is done.
##    FS38_RerunStage2A6( ids, k )
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
if not IsBound( FS38_A6ExtraRows ) or not IsBound( FS38_A6ExtraRows[6] ) then
    Error( "rerun_stage2_a6.g: the tables do not contain the A6 candidates" );
fi;
FS38_RerunStage2A6 := function( ids, k )
    local outfile, done, f, line, id, S, t, r, newline, out;
    outfile := Concatenation( FS_Repo( "order38/data/stage2_a6_" ), String( k ), ".txt" );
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
                  Concatenation( FS_Repo( "order38/logs/stage2a6/" ), String( id ), ".log" ), rec() ] );
        if r[1] then
            newline := Concatenation( String( id ), ";", String( Length( r[2].systems ) ), ";", String( Runtime() - t ), ";",
                      JoinStringsWithSeparator( List( r[2].descriptions, FS38_DescLine ), " | " ) );
            if IsBound( r[2].incomplete ) and r[2].incomplete then Append( newline, ";INCOMPLETE" ); fi;
        else
            newline := Concatenation( String( id ), ";error;", String( r[2] ) );
        fi;
        # without line wrapping (the first runs, 40881, 704128, 1387989 and 390249, wrote wrapped lines; the files
        # were joined afterwards)
        out := OutputTextFile( outfile, true ); SetPrintFormattingStatus( out, false );
        AppendTo( out, newline, "\n" );
        CloseStream( out );
    od;
end;
