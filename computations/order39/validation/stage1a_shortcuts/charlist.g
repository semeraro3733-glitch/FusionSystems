# Time the parts of FS38_CharList (base subgroups, intersections, products, the membership tests), and a
# variant with canonical keys for the membership test (same list in the same order?)
FS39_CharListTimed := function( X, acc )
    local base, L, i, j, U, add, t, t0;
    t := Runtime();
    base := [ Center( X ), FrattiniSubgroup( X ), DerivedSubgroup( X ), Agemo( X, 3 ) ];
    L := LowerCentralSeriesOfGroup( X );
    if Length( L ) > 2 then Add( base, L[3] ); fi;
    L := UpperCentralSeriesOfGroup( X );
    if Length( L ) > 2 then Add( base, L[2] ); fi;
    Add( base, Omega( Center( X ), 3 ) );
    Add( base, Center( FrattiniSubgroup( X ) ) );
    Add( base, Centralizer( X, DerivedSubgroup( X ) ) );
    base := DuplicateFreeList( Filtered( base, U -> Size( U ) > 1 and Size( U ) < Size( X ) ) );
    acc.t_base := acc.t_base + Runtime() - t;
    add := function( U ) local t1, b; t1 := Runtime(); b := Size( U ) > 1 and Size( U ) < Size( X ) and not U in base; acc.t_in := acc.t_in + Runtime() - t1; if b then Add( base, U ); fi; end;
    for i in [ 1 .. Length( base ) ] do
        for j in [ i + 1 .. Length( base ) ] do
            t := Runtime(); U := Intersection( base[i], base[j] ); acc.t_int := acc.t_int + Runtime() - t;
            add( U );
            t := Runtime(); U := ClosureGroup( base[i], base[j] ); acc.t_clo := acc.t_clo + Runtime() - t;
            add( U );
            acc.npairs := acc.npairs + 1;
        od;
    od;
    return base;
end;
FS39_CharListKeys := function( X )
    local base, L, i, j, add, pcgs, keys, n;
    base := [ Center( X ), FrattiniSubgroup( X ), DerivedSubgroup( X ), Agemo( X, 3 ) ];
    L := LowerCentralSeriesOfGroup( X );
    if Length( L ) > 2 then Add( base, L[3] ); fi;
    L := UpperCentralSeriesOfGroup( X );
    if Length( L ) > 2 then Add( base, L[2] ); fi;
    Add( base, Omega( Center( X ), 3 ) );
    Add( base, Center( FrattiniSubgroup( X ) ) );
    Add( base, Centralizer( X, DerivedSubgroup( X ) ) );
    base := DuplicateFreeList( Filtered( base, U -> Size( U ) > 1 and Size( U ) < Size( X ) ) );
    pcgs := Pcgs( X ); n := Size( X );
    keys := Set( base, U -> FS38_SubgroupKey( pcgs, U ) );
    add := function( U ) local k; if Size( U ) > 1 and Size( U ) < n then k := FS38_SubgroupKey( pcgs, U ); if not k in keys then AddSet( keys, k ); Add( base, U ); fi; fi; end;
    for i in [ 1 .. Length( base ) ] do
        for j in [ i + 1 .. Length( base ) ] do
            add( Intersection( base[i], base[j] ) );
            add( ClosureGroup( base[i], base[j] ) );
        od;
    od;
    return base;
end;
out := FS39_PROF_OUT; PrintTo( out, "" );
for p in FS39_PROF_PICKS do
    x := GRPS39_CLASS_MATRIX[ p[2] ][ p[3] ][ p[4] ];
    desc := FS39_ParentDescendants( x );
    rng := [ p[5] .. Minimum( p[5] + p[6] - 1, Length( desc ) ) ];
    acc := rec( n := 0, npairs := 0, t_base := 0, t_int := 0, t_clo := 0, t_in := 0, t_plain := 0, t_keys := 0, same := 0 );
    for i in rng do
        S := desc[i];
        if Index( S, Centre( S ) ) <= 9 then continue; fi;
        for Ec in FS38_Candidates( S ) do
            if Size( Ec ) <= 729 or IsCyclic( Ec ) or IsElementaryAbelian( Ec ) then continue; fi;
            N := Normalizer( S, Ec ); if N = Ec then continue; fi;
            acc.n := acc.n + 1;
            E1 := Group( GeneratorsOfGroup( Ec ) ); t := Runtime(); l1 := FS38_CharList( E1 ); acc.t_plain := acc.t_plain + Runtime() - t;
            E2 := Group( GeneratorsOfGroup( Ec ) ); t := Runtime(); l2 := FS39_CharListKeys( E2 ); acc.t_keys := acc.t_keys + Runtime() - t;
            E3 := Group( GeneratorsOfGroup( Ec ) ); l3 := FS39_CharListTimed( E3, acc );
            if List( l1, U -> FS38_SubgroupKey( Pcgs( S ), U ) ) = List( l2, U -> FS38_SubgroupKey( Pcgs( S ), U ) ) then acc.same := acc.same + 1; fi;
            if acc.n >= 150 then break; fi;
        od;
        if acc.n >= 150 then break; fi;
    od;
    AppendTo( out, "r", p[2], "c", p[3], " u", p[1], " parent ", p[4], ": ", acc, "\n" );
od;
QUIT;
