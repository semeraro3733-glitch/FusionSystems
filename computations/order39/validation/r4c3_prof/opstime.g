plist := GRPS39_CLASS_MATRIX[4][3];
FS39_OT := rec();
FS39_OTadd := function( nm, t ) if not IsBound( FS39_OT.( nm ) ) then FS39_OT.( nm ) := [ 0, 0 ]; fi; FS39_OT.( nm )[1] := FS39_OT.( nm )[1] + 1; FS39_OT.( nm )[2] := FS39_OT.( nm )[2] + t; end;
FS39_Time := function( nm, f, args ) local t, r; t := Runtime(); r := CallFuncList( f, args ); FS39_OTadd( nm, Runtime() - t ); return r; end;
# FS38_CharList and FS38_CharListPlus of reduce.g with timers per operation (the same code; timing only)
FS39_CharListT := function( X )
    local base, L, i, j, U, add;
    base := [ FS39_Time( "L.Center", Center, [ X ] ), FS39_Time( "L.Frattini", FrattiniSubgroup, [ X ] ), FS39_Time( "L.Derived", DerivedSubgroup, [ X ] ), FS39_Time( "L.Agemo", Agemo, [ X, 3 ] ) ];
    L := FS39_Time( "L.LCS", LowerCentralSeriesOfGroup, [ X ] );
    if Length( L ) > 2 then Add( base, L[3] ); fi;
    L := FS39_Time( "L.UCS", UpperCentralSeriesOfGroup, [ X ] );
    if Length( L ) > 2 then Add( base, L[2] ); fi;
    Add( base, FS39_Time( "L.OmegaZ", Omega, [ Center( X ), 3 ] ) );
    Add( base, FS39_Time( "L.ZFrat", Center, [ FrattiniSubgroup( X ) ] ) );
    Add( base, FS39_Time( "L.CentDer", Centralizer, [ X, DerivedSubgroup( X ) ] ) );
    base := FS39_Time( "L.dedup", function() return DuplicateFreeList( Filtered( base, U -> Size( U ) > 1 and Size( U ) < Size( X ) ) ); end, [] );
    add := function( U ) local t; t := Runtime(); if Size( U ) > 1 and Size( U ) < Size( X ) and not U in base then Add( base, U ); fi; FS39_OTadd( "L.addtest", Runtime() - t ); end;
    for i in [ 1 .. Length( base ) ] do
        for j in [ i + 1 .. Length( base ) ] do
            add( FS39_Time( "L.Intersection", Intersection, [ base[i], base[j] ] ) );
            add( FS39_Time( "L.Closure", ClosureGroup, [ base[i], base[j] ] ) );
        od;
    od;
    FS39_OTadd( "L.length", Length( base ) );
    return base;
end;
FS39_CharListPlusT := function( S, base )
    local L, Y, add, n;
    n := Size( S );
    L := [];
    add := function( Y ) local t; t := Runtime(); if Size( Y ) > 1 and Size( Y ) < n and not Y in L then Add( L, Y ); fi; FS39_OTadd( "P.addtest", Runtime() - t ); end;
    for Y in base do add( Y ); od;
    add( FS39_Time( "P.OmegaS", Omega, [ S, 3 ] ) ); add( FS39_Time( "P.AgemoS", Agemo, [ S, 3 ] ) );
    for Y in ShallowCopy( L ) do
        add( FS39_Time( "P.Centralizer", Centralizer, [ S, Y ] ) ); add( FS39_Time( "P.Omega", Omega, [ Y, 3 ] ) ); add( FS39_Time( "P.Agemo", Agemo, [ Y, 3 ] ) );
        add( FS39_Time( "P.Center", Center, [ Y ] ) ); add( FS39_Time( "P.Comm", CommutatorSubgroup, [ Y, S ] ) );
    od;
    FS39_OTadd( "P.length", Length( L ) );
    return L;
end;
FS39_OTTest := function( ks, nmax )
    local k, x, desc, n, i, S, cs, L1, L2, bad;
    bad := 0;
    for k in ks do
        x := plist[k];
        desc := FS39_ParentDescendants( x );
        n := Minimum( nmax, Length( desc ) );
        for i in [ 1 .. n ] do
            S := PcGroupCode( FS39_DescCode( desc[i] ), FS39_ORDER );
            cs := FS39_CharListT( S );
            L1 := FS39_CharListPlusT( S, cs );
        od;
    od;
    for x in RecNames( FS39_OT ) do Print( x, " ", FS39_OT.( x ), "\n" ); od;
end;
