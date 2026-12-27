# All saturated fusion systems with O_3(F) = 1 = O^3(F) on the groups of
# order 3^n via the Stage 2 machinery (Stage 1a candidate tests, GL_n(3)
# tables, frame method), for comparison with Parker's data.
# Output: logs/order3n_stage2_<n>.log
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_Order3nStage2 := function( n )
    local out, i, S, r, t, F, sh, total, shapes, inc;
    out := OutputTextFile( Concatenation( FS_Repo( "order38/logs/order3n_stage2_" ), String( n ), ".log" ), false );
    SetPrintFormattingStatus( out, false );
    total := 0; shapes := []; inc := [];
    for i in [ 1 .. NumberSmallGroups( 3^n ) ] do
        S := SmallGroup( 3^n, i );
        if IsAbelian( S ) then continue; fi;
        t := Runtime();
        r := CALL_WITH_CATCH( FS38_Stage2, [ S, Concatenation( "SmallGroup(", String( 3^n ), ",", String( i ), ")" ),
                 Concatenation( FS_Repo( "order38/logs/order3n_s2_" ), String( 3^n ), "_", String( i ), ".log" ), rec() ] );
        if not r[1] then AppendTo( out, "SmallGroup(", 3^n, ",", i, "): ERROR ", r[2], "\n" ); continue; fi;
        r := r[2];
        if r.incomplete then Add( inc, i ); fi;
        if Length( r.systems ) = 0 then continue; fi;
        total := total + Length( r.systems );
        AppendTo( out, "SmallGroup(", 3^n, ",", i, ") ", StructureDescription( S ), ": ", Length( r.systems ), " systems (", Runtime() - t, " ms), incomplete = ", r.incomplete, "\n" );
        for F in r.systems do
            sh := List( FS_GenuineEssentialClasses( F ), c -> LogInt( Size( F!.nodes[ c[1] ].rep ), 3 ) ); Sort( sh ); sh := Reversed( sh );
            Add( shapes, sh );
            AppendTo( out, "   shape ", sh, ": ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
        od;
    od;
    AppendTo( out, "TOTAL ", total, " systems; shapes ", Collected( shapes ), "; incomplete for ", inc, "\nDONE\n" );
    CloseStream( out );
end;
