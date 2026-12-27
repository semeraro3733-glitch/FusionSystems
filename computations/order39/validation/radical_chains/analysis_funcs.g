# Collect the candidates E of FS38_Cheap that reach the AutPGrp step (after the chain test), for
# a few r4c4 parents, and test whether a finer list of characteristic subgroups (stability kernel)
# rejects the ones the radical test rejects.
FS39_CollectAutCands := function( S )
    local cands, seenkeys, pcgsS, E, N, idx, type, q, Q, Phi, key, g, charsE, pairs, C, idE, asize, out;
    out := [];
    if Index( S, Centre( S ) ) <= 9 then return out; fi;
    cands := FS38_Candidates( S );
    seenkeys := []; pcgsS := Pcgs( S );
    for E in cands do
        if Size( E ) <= 3 or IsCyclic( E ) then continue; fi;
        if IsElementaryAbelian( E ) then continue; fi;
        N := Normalizer( S, E );
        if N = E then continue; fi;
        idx := Index( N, E );
        if idx = 3 then type := "C3"; Q := fail;
        else q := NaturalHomomorphismByNormalSubgroup( N, E ); Q := Image( q ); type := FS38_SylowType( Q ); fi;
        if type = fail then continue; fi;
        Phi := FrattiniSubgroup( E );
        if Index( E, Phi ) < idx^2 then continue; fi;
        if not IsSubset( E, Centralizer( S, E ) ) then continue; fi;
        if not FS38_FaithfulOnFrattiniQuotient( N, E, Phi ) then continue; fi;
        key := FS38_SubgroupKey( pcgsS, E );
        if key in seenkeys then continue; fi;
        for g in RightTransversal( S, N ) do AddSet( seenkeys, FS38_SubgroupKey( pcgsS, ConjugateSubgroup( E, g ) ) ); od;
        asize := fail;
        if Size( E ) <= 729 then
            idE := IdGroup( E );
            key := Concatenation( "g", String( idE[1] ), "_", String( idE[2] ) );
            if IsBound( FS38_AutSizeCache.( key ) ) then
                asize := FS38_AutSizeCache.( key );
                if asize = 3^LogInt( asize, 3 ) then continue; fi;
                if asize mod FS38_RequiredDivisor( type ) <> 0 then continue; fi;
            fi;
        fi;
        charsE := FS38_CharList( E );
        pairs := FS38_CoveringPairs( E, charsE );
        C := FS38_StabilityKernel( N, pairs, E );
        if not IsSubset( E, C ) then continue; fi;
        Add( out, rec( S := S, E := E, N := N, Phi := Phi, type := type, idx := idx, Q := Q, chars := charsE ) );
    od;
    return out;
end;
# the outcome of the Aut step and the radical test for a collected candidate
FS39_AutOutcome := function( r )
    local a, asize, rt;
    a := AutomorphismGroupPGroup( r.E ); asize := a.size;
    if asize = 3^LogInt( asize, 3 ) then return "aut 3-group"; fi;
    if asize mod FS38_RequiredDivisor( r.type ) <> 0 then return "divisor"; fi;
    rt := FS38_RadicalTestGL( r.E, r.N, r.Phi, a );
    if not rt[1] then return "radical"; fi;
    if r.type <> "C3" and not IsCyclic( r.Q ) and IsSolvableGroup( rt[2] ) then return "soluble"; fi;
    return "kept";
end;
# extra characteristic subgroups of E
FS39_ExtraChars := function( E, base )
    local L, X, add, n, Phi, K, nat;
    n := Size( E ); L := ShallowCopy( base );
    add := function( Y ) if Size( Y ) > 1 and Size( Y ) < n and not Y in L then Add( L, Y ); fi; end;
    add( Omega( E, 3 ) );
    for X in ShallowCopy( base ) do
        add( Centralizer( E, X ) ); add( CommutatorSubgroup( X, E ) ); add( Omega( X, 3 ) ); add( Agemo( X, 3 ) ); add( Centre( X ) );
    od;
    # preimages of Z(E/K) for the normal (characteristic) K of the base list
    for K in ShallowCopy( base ) do
        nat := NaturalHomomorphismByNormalSubgroup( E, K );
        add( PreImage( nat, Centre( Image( nat ) ) ) );
    od;
    return L;
end;
FS39_CloseOnce := function( E, L )
    local i, j, M, add, n;
    n := Size( E ); M := ShallowCopy( L );
    add := function( U ) if Size( U ) > 1 and Size( U ) < n and not U in M then Add( M, U ); fi; end;
    for i in [ 1 .. Length( L ) ] do for j in [ i + 1 .. Length( L ) ] do
        add( Intersection( L[i], L[j] ) ); add( ClosureGroup( L[i], L[j] ) );
    od; od;
    return M;
end;
# The stability-kernel test along maximal chains (instead of all covering pairs at once): for each
# covering pair D < D' of the poset of the list (with 1 and E), C(D,D') = elements of N acting
# trivially on D'/D; a maximal chain gives the kernel = intersection along it, the stability group
# of a characteristic series, a normal 3-subgroup of Aut(E).  Returns true if some maximal chain
# has a kernel not contained in E (then the candidate is not radical).
FS39_ChainsReject := function( N, E, chars )
    local L, n, i, j, k, up, Cp, between, dfs, found, nodes;
    L := DuplicateFreeList( Concatenation( [ TrivialSubgroup( E ) ], chars, [ E ] ) );
    SortBy( L, Size );
    n := Length( L );
    up := List( [ 1 .. n ], i -> [] );        # covering successors
    for i in [ 1 .. n ] do
        for j in [ i + 1 .. n ] do
            if Size( L[j] ) = Size( L[i] ) or not IsSubset( L[j], L[i] ) then continue; fi;
            between := false;
            for k in [ i + 1 .. j - 1 ] do
                if Size( L[k] ) > Size( L[i] ) and Size( L[k] ) < Size( L[j] ) and IsSubset( L[k], L[i] ) and IsSubset( L[j], L[k] ) then
                    between := true; break;
                fi;
            od;
            if not between then Add( up[i], j ); fi;
        od;
    od;
    Cp := rec();
    # the elements of C centralising L[j]/L[i] (both normal in N)
    nodes := 0;
    dfs := function( i, C )
        local j, H, q, C2;
        if i = n then return not IsSubset( E, C ); fi;
        for j in up[i] do
            nodes := nodes + 1;
            H := ClosureGroup( C, L[j] );
            q := NaturalHomomorphismByNormalSubgroup( H, L[i] );
            C2 := Intersection( C, PreImage( q, Centralizer( Image( q, C ), Image( q, L[j] ) ) ) );
            if IsSubset( E, C2 ) then continue; fi;     # this branch cannot reject
            if dfs( j, C2 ) then return true; fi;
        od;
        return false;
    end;
    return dfs( 1, N );
end;
# keyed dedup helpers
FS39_AddChar := function( E, L, keys, pcgs, U )
    local k;
    if Size( U ) = 1 or Size( U ) = Size( E ) then return false; fi;
    k := FS38_SubgroupKey( pcgs, U );
    if k in keys then return false; fi;
    AddSet( keys, k ); Add( L, U ); return true;
end;
FS39_VariantList := function( E, base, variant )
    local L, keys, pcgs, X, K, nat, n0, i, j, M;
    pcgs := Pcgs( E ); L := []; keys := [];
    for X in base do FS39_AddChar( E, L, keys, pcgs, X ); od;
    for X in base do
        FS39_AddChar( E, L, keys, pcgs, Omega( X, 3 ) );
        FS39_AddChar( E, L, keys, pcgs, Agemo( X, 3 ) );
        nat := NaturalHomomorphismByNormalSubgroup( E, X );
        FS39_AddChar( E, L, keys, pcgs, PreImage( nat, Centre( Image( nat ) ) ) );
    od;
    if variant >= 3 then FS39_AddChar( E, L, keys, pcgs, Omega( E, 3 ) ); fi;
    if variant >= 2 then
        M := ShallowCopy( L );
        for i in [ 1 .. Length( M ) ] do for j in [ i + 1 .. Length( M ) ] do
            FS39_AddChar( E, L, keys, pcgs, Intersection( M[i], M[j] ) );
            FS39_AddChar( E, L, keys, pcgs, ClosureGroup( M[i], M[j] ) );
        od; od;
    fi;
    return L;
end;
