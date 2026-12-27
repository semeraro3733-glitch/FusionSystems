# All saturated fusion systems with O_3(F) = 1 = O^3(F) on the groups of
# order 3^n (n = 5, 6), with the shapes (orders of the essential subgroups),
# for comparison with Parker's data files.  Output: logs/order3n_<n>.log
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_Order3n := function( n )
    local out, i, S, M, j, t, F, sh, total, shapes;
    out := OutputTextFile( Concatenation( FS_Repo( "order38/logs/order3n_" ), String( n ), ".log" ), false );
    SetPrintFormattingStatus( out, false );
    total := 0; shapes := [];
    for i in [ 1 .. NumberSmallGroups( 3^n ) ] do
        S := SmallGroup( 3^n, i );
        if IsAbelian( S ) then continue; fi;
        t := Runtime();
        M := CALL_WITH_CATCH( AllFusionSystems, [ S ] );
        if not M[1] then AppendTo( out, "SmallGroup(", 3^n, ",", i, "): ERROR ", M[2], "\n" ); continue; fi;
        M := M[2];
        if Length( M ) = 0 then continue; fi;
        total := total + Length( M );
        AppendTo( out, "SmallGroup(", 3^n, ",", i, ") ", StructureDescription( S ), ": ", Length( M ), " systems (", Runtime() - t, " ms)\n" );
        for F in M do
            sh := List( F!.ess, E -> LogInt( Size( E ), 3 ) ); Sort( sh ); sh := Reversed( sh );
            Add( shapes, sh );
            AppendTo( out, "   shape ", sh, ": ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
        od;
    od;
    AppendTo( out, "TOTAL ", total, " systems; shapes ", Collected( shapes ), "\nDONE\n" );
    CloseStream( out );
end;
