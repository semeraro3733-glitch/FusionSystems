# Stage 2 for a given list of library numbers (reruns), replacing their
# lines in data/stage2.txt.
#   gap -o 12g -c 'Read("run_stage2_ids.g"); FS38_RunStage2Ids( [ 36985, 36986, 36997 ] );'
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_RunStage2Ids := function( ids )
    local id, S, t, r, lines, f, line, out, newline;
    for id in ids do
        S := SmallGroup( 6561, id );
        t := Runtime();
        r := CALL_WITH_CATCH( FS38_Stage2, [ S, Concatenation( "SmallGroup(6561,", String( id ), ")" ),
                  Concatenation( FS_Repo( "order38/logs/stage2_" ), String( id ), ".log" ), rec() ] );
        if r[1] then
            newline := Concatenation( String( id ), ";", String( Length( r[2].systems ) ), ";", String( Runtime() - t ), ";",
                      JoinStringsWithSeparator( List( r[2].descriptions, FS38_DescLine ), " | " ) );
            if IsBound( r[2].incomplete ) and r[2].incomplete then Append( newline, ";INCOMPLETE" ); fi;
        else
            newline := Concatenation( String( id ), ";error;", String( r[2] ) );
            AppendTo( Concatenation( FS_Repo( "order38/logs/stage2_" ), String( id ), ".log" ), "ERROR ", String( r[2] ), "\n" );
        fi;
        # replace the line of this id
        lines := [];
        f := InputTextFile( FS_Repo( "order38/data/stage2.txt" ) );
        line := ReadLine( f );
        while line <> fail do
            if Length( line ) > 0 and line[ Length( line ) ] = '\n' then line := line{[ 1 .. Length( line ) - 1 ]}; fi;
            if Length( line ) > 0 and SplitString( line, ";" )[1] <> String( id ) then Add( lines, line ); fi;
            line := ReadLine( f );
        od;
        CloseStream( f );
        Add( lines, newline );
        out := OutputTextFile( FS_Repo( "order38/data/stage2.txt" ), false ); SetPrintFormattingStatus( out, false );
        for line in lines do AppendTo( out, line, "\n" ); od;
        CloseStream( out );
    od;
end;
