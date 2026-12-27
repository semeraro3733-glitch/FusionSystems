# Saturated fusion systems with O_3(F) = 1 = O^3(F) on the 3-groups of
# maximal class of order 3^n, n = 5, 6, 7, 8, via the Stage 2 machinery, for
# the comparison with Diaz-Ruiz-Viruel and Parker-Semeraro (report, Section
# on the maximal class groups).  Output: logs/maxclass_3n.log
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_MaxClassIds := function( n, range )
    local res, i, G;
    res := [];
    for i in range do
        G := SmallGroup( 3^n, i );
        if RankPGroup( G ) = 2 and NilpotencyClassOfGroup( G ) = n - 1 then Add( res, i ); fi;
    od;
    return res;
end;
FS38_MaxClassSystems := function( )
    local out, n, ids, i, S, r, t, F, sh, g1, L, phi, Q, outs;
    out := OutputTextFile( FS_Repo( "order38/logs/maxclass_3n.log" ), false );
    SetPrintFormattingStatus( out, false );
    for n in [ 5 .. 8 ] do
        if n = 8 then ids := FS38_MaxClassIds( n, [ 2200 .. 2240 ] );
        else ids := FS38_MaxClassIds( n, [ 1 .. NumberSmallGroups( 3^n ) ] ); fi;
        AppendTo( out, "order 3^", n, ": maximal class ids ", ids, "\n" );
        for i in ids do
            S := SmallGroup( 3^n, i );
            L := LowerCentralSeries( S ); phi := NaturalHomomorphismByNormalSubgroup( S, L[4] ); Q := Image( phi );
            g1 := PreImage( phi, Centralizer( Q, Image( phi, L[2] ) ) );
            outs := Collected( List( Filtered( Elements( S ), x -> not x in g1 ), Order ) );
            t := Runtime();
            r := CALL_WITH_CATCH( FS38_Stage2, [ S, Concatenation( "SmallGroup(", String( 3^n ), ",", String( i ), ")" ),
                     Concatenation( FS_Repo( "order38/logs/maxclass_s2_" ), String( 3^n ), "_", String( i ), ".log" ), rec() ] );
            if not r[1] then AppendTo( out, "SmallGroup(", 3^n, ",", i, "): ERROR ", r[2], "\n" ); continue; fi;
            r := r[2];
            AppendTo( out, "SmallGroup(", 3^n, ",", i, "): |Aut(S)| = ", Collected( Factors( Size( AutomorphismGroup( S ) ) ) ),
                      ", gamma_1(S) abelian: ", IsAbelian( g1 ), " (", AbelianInvariants( g1 / DerivedSubgroup( g1 ) ), "), orders outside gamma_1(S): ", outs,
                      ": ", Length( r.systems ), " systems (", Runtime() - t, " ms), incomplete = ", r.incomplete, "\n" );
            for F in r.systems do
                sh := List( FS_GenuineEssentialClasses( F ), c -> LogInt( Size( F!.nodes[ c[1] ].rep ), 3 ) ); Sort( sh ); sh := Reversed( sh );
                AppendTo( out, "   shape ", sh, ": ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
            od;
        od;
    od;
    AppendTo( out, "DONE\n" );
    CloseStream( out );
end;
