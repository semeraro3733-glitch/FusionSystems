# A copy of FS39_LZ_PointTest of scripts/stage1a_lazy.g (9 December 2026) under the name PR_PointTest, for r4c3_var.g,
# which runs the Stage 1a without the two passes (scripts/unit1a.g), where stage1a_lazy.g is not read.
PR_Counts := rec( pointcalls := 0, pointms := 0 );
PR_PointTest := function( E, Phi, type )
    local D, mp, r, qs, q, m, ks, gens, f, v, x, sizes, nz, ok, k, t;
    D := FS38_RequiredDivisor( type );
    if D = 1 then return false; fi;
    t := Runtime();
    PR_Counts.pointcalls := PR_Counts.pointcalls + 1;
    mp := ModuloPcgs( E, Phi );
    r := Length( mp );
    qs := [];
    for q in Set( Factors( D ) ) do
        m := OrderMod( 3, q );
        if m > r then
            # GL(r, 3) has no element of order q
            PR_Counts.pointms := PR_Counts.pointms + Runtime() - t;
            return true;
        fi;
        ks := List( [ 1 .. QuoInt( r, m ) ], j -> r - j * m );
        if ForAll( ks, k -> k <= 1 ) then Add( qs, [ q, ks ] ); fi;
    od;
    if qs = [] or r > 5 then
        PR_Counts.pointms := PR_Counts.pointms + Runtime() - t;
        return false;
    fi;
    gens := List( [ 1 .. r ], i -> mp[i] );
    f := [];
    for v in NormedRowVectors( GF(3)^r ) do
        x := Product( [ 1 .. r ], i -> gens[i]^IntFFE( v[i] ) );
        Add( f, Size( Agemo( ClosureGroup( Phi, x ), 3 ) ) );
    od;
    sizes := List( Collected( f ), c -> c[2] );
    for q in qs do
        nz := Filtered( sizes, s -> s mod q[1] <> 0 );
        ok := false;
        for k in q[2] do
            if k = 0 and nz = [] then ok := true; fi;
            if k = 1 and Length( nz ) = 1 and nz[1] mod q[1] = 1 then ok := true; fi;
        od;
        if not ok then
            # no element of order q[1] stabilises the partition
            PR_Counts.pointms := PR_Counts.pointms + Runtime() - t;
            return true;
        fi;
    od;
    PR_Counts.pointms := PR_Counts.pointms + Runtime() - t;
    return false;
end;
