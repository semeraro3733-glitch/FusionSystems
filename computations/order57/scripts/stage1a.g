#############################################################################
##
##  stage1a.g     Stage 1a for the groups of order 5^7 (FS76_Cheap of
##                ../order76/scripts/reduce.g, with the additions of
##                tests5.g if that file exists), resumable.
##
##  FS57_Run( k, m, file ): the library numbers congruent to k modulo m
##  which have no line in file yet; one line per group is appended
##  (id;reject;reason;ms  or  id;survive;invariants;candidates;ms).
##  FS57_RunList( idfile, k, m, file ): the same for the numbers listed in
##  idfile (one per line), those at the positions congruent to k modulo m.
##
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order57/scripts/common.g" ) ); fi;
Read( Concatenation( FS76_REPO, "/order76/scripts/reduce.g" ) );
if IsExistingFile( Concatenation( FS76_REPO, "/order57/scripts/tests5.g" ) ) then
    Read( Concatenation( FS76_REPO, "/order57/scripts/tests5.g" ) );
fi;

# Stage 1a with the rule (R0) of Stage 1b in front (optional, off by
# default): for p >= 5 a saturated fusion system with Aut_F(S) a p-group is
# F_S(S) [Diaz-Glesser-Mazza-Park, Corollary 6.2], so S is rejected if Aut(S)
# is a 5-group.  On a sample of 40 groups with library numbers above 22700
# this made Stage 1a slower (60 s instead of 49 s), so it is not used.
if not IsBound( FS57_R0First ) then FS57_R0First := false; fi;
FS57_Cheap := function( S )
    local a;
    if FS57_R0First and FS76_P = 5 and Index( S, Center( S ) ) > 25 and RankPGroup( S ) <= 4 then
        a := AutomorphismGroupPGroup( S, "Over" );
        SetFSAutRec( S, a );
        if IsPrimePowerInt( a.size ) then return rec( status := "reject", reason := "Aut(S) is a 5-group (R0)" ); fi;
    fi;
    return FS76_Cheap( S );
end;

FS57_RunIds := function( ids, file )
    local done, id, S, t, r, line;
    done := FS57_DoneIds( file );
    for id in ids do
        if id in done then continue; fi;
        S := SmallGroup( FS76_ORDER, id );
        t := Runtime();
        r := CALL_WITH_CATCH( FS57_Cheap, [ S ] );
        if r[1] then
            line := FS76_Line( id, r[2] );
        else
            line := Concatenation( String( id ), ";error;", String( r[2] ) );
        fi;
        FS76_AppendLine( file, Concatenation( line, ";", String( Runtime() - t ) ) );
    od;
end;

FS57_Run := function( k, m, file )
    FS57_RunIds( Filtered( [ 1 .. NrSmallGroups( FS76_ORDER ) ], id -> id mod m = k mod m ), file );
end;

FS57_RunList := function( idfile, k, m, file )
    local ids;
    ids := List( Filtered( SplitString( StringFile( idfile ), "\n" ), l -> Length( l ) > 0 ), Int );
    FS57_RunIds( ids{ Filtered( [ 1 .. Length( ids ) ], i -> i mod m = k mod m ) }, file );
end;
