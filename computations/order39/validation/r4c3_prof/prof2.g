# function-level profile of Stage 1a on r4c3 descendants (2 December 2026)
plist := GRPS39_CLASS_MATRIX[4][3];
FS39_Prof2 := function( ks, nmax, mode )
    local fns, names, k, x, desc, n, i, S, res, t;
    if mode = "fs" then
        names := Filtered( NamesGVars(), nm -> ( StartsWith( nm, "FS38_" ) or StartsWith( nm, "FS39_" ) )
                    and IsBoundGlobal( nm ) and IsFunction( ValueGlobal( nm ) ) and not nm in [ "FS39_Prof2" ] );
        fns := [];
        for k in Concatenation( names, [ "AutomorphismGroupPGroup" ] ) do
            x := ValueGlobal( k );
            if not ForAny( fns, g -> IsIdenticalObj( g, x ) ) then Add( fns, x ); fi;
        od;
    fi;
    for k in ks do
        x := plist[k];
        desc := FS39_ParentDescendants( x );
        n := Minimum( nmax, Length( desc ) );
        FS39_EC_Counts := rec( calls := 0, hits1 := 0, hits2 := 0, rejected := 0, verified := 0 );
        FS39_CC_Counts := rec( hits := 0, misses := 0 );
        ClearProfile();
        if mode = "fs" then ProfileFunctions( fns ); else ProfileOperationsAndMethods( true ); fi;
        t := Runtime();
        for i in [ 1 .. n ] do
            S := PcGroupCode( FS39_DescCode( desc[i] ), FS39_ORDER );
            res := FS38_Cheap( S );
        od;
        t := Runtime() - t;
        if mode = "fs" then UnprofileFunctions( fns ); else ProfileOperationsAndMethods( false ); fi;
        Print( "=== parent ", k, " (", x[1], "#", x[2], "): ", n, " groups, ", t, " ms\n" );
        Print( "EC ", FS39_EC_Counts, " CC ", FS39_CC_Counts, "\n" );
        DisplayProfile();
    od;
end;
