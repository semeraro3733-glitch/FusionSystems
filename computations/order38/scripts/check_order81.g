# All saturated fusion systems with O_3(F) = 1 = O^3(F) on the groups of
# order 81, for comparison with the Parker-Semeraro data (All3to4).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_Order81 := function()
    local i, S, M, j, t;
    for i in [ 1 .. NumberSmallGroups( 81 ) ] do
        S := SmallGroup( 81, i );
        if IsAbelian( S ) then continue; fi;
        t := Runtime();
        M := AllFusionSystems( S );
        Print( "SmallGroup(81,", i, ") ", StructureDescription( S ), ": ", Length( M ), " systems (", Runtime() - t, " ms)\n" );
        for j in [ 1 .. Length( M ) ] do Print( "   ", FS38_DescLine( FS38_Describe( M[j] ) ), "\n" ); od;
    od;
end;
