#############################################################################
##
##  check_r0.g   Stage 1b without the rule (R0) ("Aut(S) is a p-group",
##               rule (R5) of the addendum) for the groups rejected by it,
##               so that the result does not depend on that rule.
##               Output: data/stage1b/r0check.txt (resumable).
##
##  usage: gap -q -o 3g scripts/check_r0.g
##
FS57_UseR0 := false;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order57/scripts/stage1b_batch.g" ) );
FS57_R0Ids := function()
    local ids, j, f, line, w;
    ids := [];
    for j in [ 1 .. 64 ] do
        f := FS76_Path( "data/stage1b/part_", String( j ), ".txt" );
        if not IsExistingFile( f ) then continue; fi;
        for line in SplitString( StringFile( f ), "\n" ) do
            w := SplitString( line, ";" );
            if Length( w ) > 3 and w[2] = "reject" and PositionSublist( w[4], "(R0)" ) <> fail then Add( ids, Int( w[1] ) ); fi;
        od;
    od;
    return Set( ids );
end;
FS57_CheckR0 := function()
    local out, done, ids, id, r;
    out := FS76_Path( "data/stage1b/r0check.txt" );
    done := [];
    if IsExistingFile( out ) then done := FS57_DoneIds( out ); fi;
    ids := Filtered( FS57_R0Ids(), id -> not id in done );
    Print( Length( ids ), " groups to treat\n" );
    for id in ids do
        r := CALL_WITH_CATCH( FS76_Stage1b, [ SmallGroup( FS76_ORDER, id ) ] );
        if r[1] then FS76_AppendLine( out, FS76_Stage1bLine( id, r[2] ) );
        else FS76_AppendLine( out, Concatenation( String( id ), ";error;", String( r[2] ) ) ); fi;
    od;
end;
FS57_CheckR0();
Print( "FINISHED\n" );
QUIT;
