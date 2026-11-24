# How often does a cheap list of characteristic subgroups give a chain with small factors (any chain, not
# only covering pairs) for the candidates that reach the order test (FS38_ExtraOrderTest), and what does
# it cost against FS38_CharList?  Fresh copies of E so that no attribute is cached.
FS39_CheapCharList := function( X )
    local base, L, i, j, n, add, out;
    n := Size( X );
    base := [ Center( X ), FrattiniSubgroup( X ), DerivedSubgroup( X ), Agemo( X, 3 ) ];
    L := LowerCentralSeriesOfGroup( X ); Append( base, L{[ 3 .. Length( L ) ]} );
    Append( base, PCentralSeries( X, 3 ) );
    Add( base, Omega( Center( X ), 3 ) );
    Add( base, Center( FrattiniSubgroup( X ) ) );
    base := Filtered( DuplicateFreeList( base ), U -> Size( U ) > 1 and Size( U ) < n );
    out := ShallowCopy( base );
    add := function( U ) if Size( U ) > 1 and Size( U ) < n and not U in out then Add( out, U ); fi; end;
    for i in [ 1 .. Length( base ) ] do
        for j in [ i + 1 .. Length( base ) ] do
            add( Intersection( base[i], base[j] ) ); add( ClosureGroup( base[i], base[j] ) );
        od;
    od;
    return out;
end;
# a chain 1 < ... < E through members of L whose factors all have Frattini rank < d0?
FS39_DagSmallChain := function( E, L, d0 )
    local M, n, reach, i, j;
    M := Concatenation( [ TrivialSubgroup( E ) ], L, [ E ] );
    SortBy( M, Size ); n := Length( M );
    reach := List( M, x -> false ); reach[1] := true;
    for j in [ 2 .. n ] do
        for i in [ 1 .. j - 1 ] do
            if not reach[i] or Size( M[i] ) >= Size( M[j] ) or not IsSubset( M[j], M[i] ) then continue; fi;
            if Size( M[j] ) / Size( M[i] ) < 3^d0 or Size( M[j] ) / Size( ClosureGroup( FrattiniSubgroup( M[j] ), M[i] ) ) < 3^d0 then reach[j] := true; break; fi;
        od;
    od;
    return reach[n];
end;
FS39_DagReject := function( E, L, type )
    local m, r;
    m := FS38_RequiredDivisor( type );
    if m = 1 then return false; fi;
    for r in Set( Factors( m ) ) do if FS39_DagSmallChain( E, L, FS39_OC_Ord3( r ) ) then return true; fi; od;
    return false;
end;
OD := rec();
ODadd := function( nm, v ) if not IsBound( OD.( nm ) ) then OD.( nm ) := 0; fi; OD.( nm ) := OD.( nm ) + v; end;
_OT0 := FS38_ExtraOrderTest;
FS38_ExtraOrderTest := function( E, pairs, type )
    local cur, E2, E3, t, L0, Lf, d0, df, c0;
    cur := _OT0( E, pairs, type );
    if FS38_RequiredDivisor( type ) = 1 then return cur; fi;
    ODadd( "n", 1 ); if cur then ODadd( "rej_cur", 1 ); fi;
    E2 := Subgroup( Parent( E ), GeneratorsOfGroup( E ) );
    t := Runtime(); L0 := FS39_CheapCharList( E2 ); ODadd( "t_cheaplist", Runtime() - t ); ODadd( "k_cheap", Length( L0 ) );
    t := Runtime(); d0 := FS39_DagReject( E2, L0, type ); ODadd( "t_cheapdag", Runtime() - t );
    if d0 then ODadd( "rej_cheapdag", 1 ); fi;
    if d0 and not cur then ODadd( "cheap_not_cur", 1 ); fi;
    if cur and not d0 then ODadd( "cur_not_cheap", 1 ); fi;
    E3 := Subgroup( Parent( E ), GeneratorsOfGroup( E ) );
    t := Runtime(); Lf := FS38_CharList( E3 ); ODadd( "t_fulllist", Runtime() - t ); ODadd( "k_full", Length( Lf ) );
    df := FS39_DagReject( E3, Lf, type ); if df then ODadd( "rej_fulldag", 1 ); fi;
    c0 := FS39_DagReject( E3, Concatenation( Lf, L0 ), type ); if c0 then ODadd( "rej_union_dag", 1 ); fi;
    return cur;
end;
out := FS39_OD_OUT; PrintTo( out, "" );
for p in FS39_FINE3_PICKS do
    x := GRPS39_CLASS_MATRIX[ p[2] ][ p[3] ][ p[4] ];
    desc := FS39_ParentDescendants( x );
    rng := [ p[5] .. Minimum( p[5] + p[6] - 1, Length( desc ) ) ];
    OD := rec();
    for i in rng do r := FS39_CheapPlain( desc[i] ); od;
    AppendTo( out, "r", p[2], "c", p[3], " u", p[1], " parent ", p[4], " descendants ", rng[1], "-", rng[Length(rng)], ": ", OD, "\n" );
od;
QUIT;
