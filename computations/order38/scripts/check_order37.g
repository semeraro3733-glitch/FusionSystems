# The eight groups of order 3^7 of Parker's data files All3to7/F2187-<id>:
# our enumeration (AllFusionSystems with the Stage 2 machinery of order38,
# i.e. the cheap candidate tests and the GL_n(3) tables) for comparison.
# Output: logs/order37_<id>.log and a summary line in logs/order37.log.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_Order37 := function( ids )
    local id, S, r, out, t, sh, F;
    for id in ids do
        S := SmallGroup( 2187, id );
        t := Runtime();
        r := CALL_WITH_CATCH( FS38_Stage2, [ S, Concatenation( "SmallGroup(2187,", String( id ), ")" ),
                 Concatenation( FS_Repo( "order38/logs/order37_" ), String( id ), ".log" ), rec() ] );
        out := OutputTextFile( FS_Repo( "order38/logs/order37.log" ), true ); SetPrintFormattingStatus( out, false );
        if r[1] then
            sh := List( r[2].systems, F -> Reversed( SortedList( List( FS_GenuineEssentialClasses( F ), c -> LogInt( Size( F!.S ) / Index( F!.S, F!.nodes[ c[1] ].rep ), 3 ) ) ) ) );
            AppendTo( out, id, ";", Length( r[2].systems ), ";", Runtime() - t, ";", Collected( sh ), ";incomplete=", r[2].incomplete, "\n" );
        else
            AppendTo( out, id, ";error;", String( r[2] ), "\n" );
        fi;
        CloseStream( out );
    od;
end;
