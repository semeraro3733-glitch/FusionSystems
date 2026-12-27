#############################################################################
##
##  stage1b_batch.g   Stage 1b for the survivors of the first pass of Stage
##                    1a, many groups in one GAP process (resumable).
##
##  FS57_Stage1bBatch( k, m, outfile, attempts ): the library numbers
##  congruent to k modulo m which survive in data/stage1a_pass1/part_*.txt
##  and have no line in outfile.  FS76_Stage1b repeats Stage 1a with the
##  final tables and tests (this is the second pass of Stage 1a: a line
##  "id;reject;|Aut(S)|=0;Stage 1a: ..." is a rejection by Stage 1a) and then
##  applies the tests of Stage 1b.  Before a group is treated its number is
##  appended to the file attempts; a number which occurs there three times without
##  a result (the process was killed three times while treating it) is not tried
##  again and gets the line "id;error;gave up".
##
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order57/scripts/common.g" ) ); fi;
Read( Concatenation( FS76_REPO, "/order57/scripts/stage1b.g" ) );

FS57_Pass1Survivors := function()
    local ids, k, f, line, w;
    ids := [];
    for k in [ 1 .. 64 ] do
        f := FS76_Path( "data/stage1a_pass1/part_", String( k ), ".txt" );
        if not IsExistingFile( f ) then continue; fi;
        for line in SplitString( StringFile( f ), "\n" ) do
            w := SplitString( line, ";" );
            if Length( w ) > 2 and w[2] = "survive" then Add( ids, Int( w[1] ) ); fi;
        od;
    od;
    return Set( ids );
end;

FS57_Stage1bBatch := function( k, m, outfile, attempts )
    local done, tried, ids, id, r, line;
    # (the numbers done by any process: the number of processes may change between runs)
    done := Union( List( [ 1 .. 64 ], function( j ) local f; f := FS76_Path( "data/stage1b/part_", String( j ), ".txt" );
                         if IsExistingFile( f ) then return FS57_DoneIds( f ); fi; return []; end ) );
    tried := [];
    if IsExistingFile( attempts ) then tried := List( Filtered( SplitString( StringFile( attempts ), "\n" ), l -> Length( l ) > 0 ), Int ); fi;
    ids := Filtered( FS57_Pass1Survivors(), id -> id mod m = k mod m and not id in done );
    for id in ids do
        if Number( tried, x -> x = id ) >= 3 then
            FS76_AppendLine( outfile, Concatenation( String( id ), ";error;gave up after three attempts" ) );
            continue;
        fi;
        FS76_AppendLine( attempts, String( id ) );
        r := CALL_WITH_CATCH( FS76_Stage1b, [ SmallGroup( FS76_ORDER, id ) ] );
        if r[1] then
            line := FS76_Stage1bLine( id, r[2] );
        else
            line := Concatenation( String( id ), ";error;", String( r[2] ) );
        fi;
        FS76_AppendLine( outfile, line );
    od;
end;
