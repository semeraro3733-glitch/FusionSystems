# faster FS38_CharList / FS38_CharListPlus with the same output (2026-12-07): subgroup equality by the
# canonical pcgs relative to the family pcgs of the parent group (a complete invariant of a subgroup)
FS39_SKey := function( U )
    local fp;
    fp := FamilyPcgs( Parent( U ) );
    return List( CanonicalPcgs( InducedPcgs( fp, U ) ), x -> ExponentsOfPcElement( fp, x ) );
end;
FS39_CharListFast := function( X )
    local base0, base, keys, i, j, U, k, add, n;
    n := Size( X );
    base0 := [ Center( X ), FrattiniSubgroup( X ), DerivedSubgroup( X ), Agemo( X, 3 ) ];
    U := LowerCentralSeriesOfGroup( X );
    if Length( U ) > 2 then Add( base0, U[3] ); fi;
    U := UpperCentralSeriesOfGroup( X );
    if Length( U ) > 2 then Add( base0, U[2] ); fi;
    Add( base0, Omega( Center( X ), 3 ) );
    Add( base0, Center( FrattiniSubgroup( X ) ) );
    Add( base0, Centralizer( X, DerivedSubgroup( X ) ) );
    base := []; keys := [];
    for U in base0 do
        if Size( U ) > 1 and Size( U ) < n then
            k := FS39_SKey( U );
            if not k in keys then Add( base, U ); AddSet( keys, k ); fi;
        fi;
    od;
    add := function( U )
        local k;
        if Size( U ) > 1 and Size( U ) < n then
            k := FS39_SKey( U );
            if not k in keys then Add( base, U ); AddSet( keys, k ); fi;
        fi;
    end;
    for i in [ 1 .. Length( base ) ] do
        for j in [ i + 1 .. Length( base ) ] do
            # if one contains the other, the intersection and the closure are both in the list already
            if IsSubset( base[j], base[i] ) or IsSubset( base[i], base[j] ) then continue; fi;
            add( Intersection( base[i], base[j] ) );
            add( ClosureGroup( base[i], base[j] ) );
        od;
    od;
    return base;
end;
FS39_CharListPlusFast := function( S, base )
    local L, keys, X, add, n;
    n := Size( S );
    L := []; keys := [];
    add := function( Y )
        local k;
        if Size( Y ) > 1 and Size( Y ) < n then
            k := FS39_SKey( Y );
            if not k in keys then Add( L, Y ); AddSet( keys, k ); fi;
        fi;
    end;
    for X in base do add( X ); od;
    add( Omega( S, 3 ) ); add( Agemo( S, 3 ) );
    for X in ShallowCopy( L ) do
        add( Centralizer( S, X ) ); add( Omega( X, 3 ) ); add( Agemo( X, 3 ) ); add( Center( X ) ); add( CommutatorSubgroup( X, S ) );
    od;
    return L;
end;
