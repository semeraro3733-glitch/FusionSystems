#############################################################################
##
##  compare_ps.g   Comparison of the output of the pipeline for the groups of
##                 order p^n (data/systems/<id>.g in FS76_DIR) with the fusion
##                 systems of Parker and Semeraro (ps_reference.g): every
##                 system of the reference list must be saturated and
##                 isomorphic to exactly one system of the pipeline, and
##                 every system of the pipeline must occur.
##
##  usage: gap -l ";<repo>/gap" -c 'FS76_P := 7; FS76_N := 5; FS76_DIR := "<repo>/order76/validation/7_5";' \
##             compare_ps.g -c 'FS76_ComparePS( "<file>.g", "<NAME>", [ ids of all groups with systems ] ); QUIT;'
##
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order76/scripts/common.g" ) ); fi;
Read( Concatenation( FS76_REPO, "/order76/scripts/ps_reference.g" ) );
Read( Concatenation( FS76_REPO, "/order76/scripts/reference_systems.g" ) );

FS76_ComparePS := function( file, name, ids )
    local L, k, F, S, id, mine, m, used, ok, sat, cache, i, total;
    Read( file ); L := ValueGlobal( name );
    cache := rec(); used := rec(); ok := true;
    for k in [ 1 .. Length( L ) ] do
        F := FS76_PSSystem( L[k] );
        sat := IsSaturated( F );
        S := UnderlyingGroup( F );
        id := FS76_LibraryNumberByIso( S ).id;
        if id = fail then Print( "reference system ", k, ": the group is not identified\n" ); ok := false; continue; fi;
        if not IsBound( cache.( id ) ) then
            cache.( id ) := FS76_LoadSystems( id );
            if cache.( id ) = fail then cache.( id ) := rec( systems := [], descs := [] ); fi;
            used.( id ) := List( cache.( id ).systems, x -> 0 );
        fi;
        mine := cache.( id );
        m := Filtered( [ 1 .. Length( mine.systems ) ], i -> IsIsomorphicFusionSystems( F, mine.systems[i] ) );
        for i in m do used.( id )[i] := used.( id )[i] + 1; od;
        Print( "reference system ", k, ": group ", id, ", saturated ", sat, ", isomorphic to the systems ", m, " of the pipeline (", Length( mine.systems ), " on this group)\n" );
        if not sat or Length( m ) <> 1 then ok := false; fi;
    od;
    total := 0;
    for id in ids do
        if not IsBound( cache.( id ) ) then
            cache.( id ) := FS76_LoadSystems( id );
            if cache.( id ) = fail then cache.( id ) := rec( systems := [], descs := [] ); fi;
            used.( id ) := List( cache.( id ).systems, x -> 0 );
        fi;
        total := total + Length( cache.( id ).systems );
        Print( "group ", id, ": ", Length( cache.( id ).systems ), " systems of the pipeline, matched ", used.( id ), " times\n" );
        if ForAny( used.( id ), x -> x <> 1 ) then ok := false; fi;
    od;
    Print( Length( L ), " reference systems, ", total, " systems of the pipeline; bijection up to isomorphism: ", ok, "\n" );
    return ok;
end;

#############################################################################
##  A coarser comparison which does not depend on the pc generators which
##  MAGMA chooses for the subgroups E (the stored automorphisms are given by
##  the images of these generators; for most subgroups they are the stored
##  generators of E in the order of their depths, but not for all):
##  the signature [ |Out_F(S)|, sorted list of [ |E|, |Out_F(E)| ] ] over the
##  stored essential subgroups.  For elementary abelian E the order of
##  Aut_F(E) is the order of the group of the matrices of the stored maps
##  (in any basis); for the other subgroups a pc sequence is determined for
##  which all stored maps are automorphisms.
FS76_PSSubgroupOrder := function( S, a )
    local pc, p, gl, Esub, k, mats, h, m, i, w, x, homs, imgs, A, tails, b, c, d, cand, n, ok, res;
    pc := FamilyPcgs( S ); p := PrimePGroup( S ); n := Length( pc );
    gl := List( a.gens, w -> FS76_PSWord( pc, w ) );
    Esub := Subgroup( S, gl );
    k := Length( Pcgs( Esub ) );
    if IsElementaryAbelian( Esub ) then
        mats := [];
        for h in a.homs do
            if Length( h ) <> k then return fail; fi;
            m := NullMat( k, k, GF( p ) );
            for i in [ 1 .. k ] do for x in h[i] do m[i][ x[1] ] := m[i][ x[1] ] + x[2] * One( GF( p ) ); od; od;
            if RankMat( m ) < k then return fail; fi;
            Add( mats, m );
        od;
        return [ Size( Esub ), Size( Group( mats, IdentityMat( k, GF( p ) ) ) ), "matrices" ];
    fi;
    # the stored generators in the order of their depths, if they form a pc
    # sequence of E for which all the stored maps are automorphisms
    SortBy( gl, x -> DepthOfPcElement( pc, x ) );
    if Length( gl ) = k and Length( Set( gl, x -> DepthOfPcElement( pc, x ) ) ) = k then
        homs := []; ok := true;
        for h in a.homs do
            if Length( h ) <> k then ok := false; break; fi;
            imgs := List( h, w -> FS76_PSWord( gl, w ) );
            A := GroupHomomorphismByImages( Esub, Esub, gl, imgs );
            if A = fail or not IsBijective( A ) then ok := false; break; fi;
            Add( homs, A );
        od;
        if ok then
            homs := Filtered( homs, h -> not IsOne( h ) );
            if Length( homs ) = 0 then return [ Size( Esub ), 1, "stored generators" ]; fi;
            return [ Size( Esub ), Size( Group( homs ) ) / Size( Esub / Center( Esub ) ), "stored generators" ];
        fi;
    fi;
    # the stored generators in another order (the pc generators of a
    # subgroup need not be ordered by their depths in S): all orders for
    # which the stored maps are automorphisms must give the same order of
    # the group they generate
    if Length( gl ) = k and k <= 6 then
        res := [];
        for x in PermutationsList( gl ) do
            homs := []; ok := true;
            for h in a.homs do
                if Length( h ) <> k then ok := false; break; fi;
                imgs := List( h, w -> FS76_PSWord( x, w ) );
                A := GroupHomomorphismByImages( Esub, Esub, x, imgs );
                if A = fail or not IsBijective( A ) then ok := false; break; fi;
                Add( homs, A );
            od;
            if ok then
                homs := Filtered( homs, h -> not IsOne( h ) );
                if Length( homs ) = 0 then AddSet( res, 1 ); else AddSet( res, Size( Group( homs ) ) / Size( Esub / Center( Esub ) ) ); fi;
                if Length( res ) > 1 then break; fi;
            fi;
        od;
        if Length( res ) = 1 then return [ Size( Esub ), res[1], "stored generators, reordered" ]; fi;
    fi;
    # E = S with other pc generators E.1, ..., E.n (a presentation of S in
    # which E.1, ..., E.r are a basis of S/Phi(S), r the rank of S): Out_F(S)
    # is a p'-group and acts faithfully on S/Phi(S), so its order is the
    # order of the group of the matrices of the stored maps on S/Phi(S)
    if Size( Esub ) = Size( S ) then
        k := RankPGroup( S );
        mats := [];
        for h in a.homs do
            m := NullMat( k, k, GF( p ) );
            for i in [ 1 .. k ] do for x in h[i] do if x[1] <= k then m[i][ x[1] ] := m[i][ x[1] ] + x[2] * One( GF( p ) ); fi; od; od;
            if RankMat( m ) < k then return fail; fi;
            Add( mats, m );
        od;
        return [ Size( Esub ), Size( Group( mats, IdentityMat( k, GF( p ) ) ) ), "Frattini quotient" ];
    fi;
    return fail;
end;

FS76_PSSignature := function( r )
    local S, l, pc, orders, sig2;
    S := FS76_PcGroupFromMagmaCompact( r.code );
    l := List( r.autos, a -> FS76_PSSubgroupOrder( S, a ) );
    # the reduced signature: |Out_F(E)| only for the elementary abelian E (0 for the others)
    if l[1] = fail then return rec( S := S, sig := fail, sig2 := fail, how := l ); fi;
    pc := FamilyPcgs( S );
    orders := List( r.autos, a -> Size( Subgroup( S, List( a.gens, w -> FS76_PSWord( pc, w ) ) ) ) );
    sig2 := [ l[1][2], SortedList( List( [ 2 .. Length( l ) ], function( i )
                if l[i] <> fail and l[i][3] = "matrices" then return l[i]{[ 1, 2 ]}; fi;
                return [ orders[i], 0 ]; end ) ) ];
    if fail in l then return rec( S := S, sig := fail, sig2 := sig2, how := l ); fi;
    return rec( S := S, sig := [ l[1][2], SortedList( List( l{[ 2 .. Length( l ) ]}, x -> x{[ 1, 2 ]} ) ) ], sig2 := sig2, how := Set( l, x -> x[3] ) );
end;

# the signatures of the systems of the pipeline from the lines of data/stage2.txt
FS76_PipelineSignatures := function( reduced )
    local res, text, line, w, id, descs, s, d, k;
    res := rec();
    text := StringFile( FS76_Path( "data/stage2.txt" ) );
    text := ReplacedString( text, "\\\n", "" );
    for line in SplitString( text, "\n" ) do
        if Length( line ) = 0 or line[1] = '#' then continue; fi;
        w := SplitString( line, ";" );
        id := Int( w[1] );
        if Int( w[2] ) = 0 then res.( id ) := []; continue; fi;
        # the descriptions follow the third semicolon and are separated by " | "
        k := Length( w[1] ) + Length( w[2] ) + Length( w[3] ) + 4;
        s := line{[ k .. Length( line ) ]};
        descs := SplitString( ReplacedString( s, " | ", "\n" ), "\n" );
        if reduced then
            res.( id ) := List( descs, function( d ) local x; x := FS76_SignatureOfLine( d );
                                return [ x[1], SortedList( List( x[2], function( y ) if y[5] then return [ y[1], y[4] ]; fi; return [ y[1], 0 ]; end ) ) ]; end );
        else
            res.( id ) := List( descs, function( d ) local x; x := FS76_SignatureOfLine( d ); return [ x[1], SortedList( List( x[2], y -> [ y[1], y[4] ] ) ) ]; end );
        fi;
        if Length( res.( id ) ) <> Int( w[2] ) then Error( "number of descriptions" ); fi;
    od;
    return res;
end;

# the library number of the group of a reference system (cached by the
# presentation; for the order p^6 by the invariants of known_groups.g)
FS76_PSIdCache := rec();
FS76_PSLibraryNumber := function( r, S )
    local key, l;
    key := String( r.code );
    if not IsBound( FS76_PSIdCache.( key ) ) then
        if Size( S ) >= FS76_P^6 then
            l := FS76_LibraryNumbers( S );
            if Length( l ) = 1 then FS76_PSIdCache.( key ) := l[1]; else FS76_PSIdCache.( key ) := fail; fi;
        else
            FS76_PSIdCache.( key ) := FS76_LibraryNumberByIso( S ).id;
        fi;
    fi;
    return FS76_PSIdCache.( key );
end;

# (an optional third argument: the library numbers to be compared, for a
# reference file which covers only some of the groups; default: all groups
# with reference systems or systems of the pipeline)
FS76_ComparePSSignatures := function( arg )
    local file, name, L, mine, ps, k, x, id, ok, ids, a, b, sigs, reduced;
    file := arg[1]; name := arg[2];
    Read( file ); L := ValueGlobal( name );
    sigs := List( L, FS76_PSSignature );
    # the full signatures if they are known for all reference systems, the reduced ones otherwise
    reduced := ForAny( sigs, x -> x.sig = fail );
    if reduced then Print( "the orders of the automizers of some non-abelian subgroups are not determined: reduced signatures [ |Out_F(S)|, [ |E|, |Out_F(E)| or 0 ] ]\n" ); fi;
    mine := FS76_PipelineSignatures( reduced );
    ps := rec(); ok := true;
    for k in [ 1 .. Length( L ) ] do
        x := sigs[k];
        id := FS76_PSLibraryNumber( L[k], x.S );
        if reduced then a := x.sig2; else a := x.sig; fi;
        if a = fail or id = fail then Print( "reference system ", k, " (group ", id, "): no signature ", x.how, "\n" ); ok := false; continue; fi;
        Print( "reference system ", k, ": group ", id, ", signature ", a, "\n" );
        if not IsBound( ps.( id ) ) then ps.( id ) := []; fi;
        Add( ps.( id ), a );
    od;
    ids := Set( Concatenation( List( RecNames( ps ), Int ), Filtered( List( RecNames( mine ), Int ), id -> Length( mine.( id ) ) > 0 ) ) );
    if Length( arg ) > 2 then ids := Set( Concatenation( List( RecNames( ps ), Int ), arg[3] ) ); fi;
    for id in ids do
        if IsBound( ps.( id ) ) then a := SortedList( ps.( id ) ); else a := []; fi;
        if IsBound( mine.( id ) ) then b := SortedList( mine.( id ) ); else b := []; fi;
        Print( "group ", id, ": ", Length( a ), " reference systems, ", Length( b ), " systems of the pipeline, equal signatures: ", a = b, "\n" );
        if a <> b then ok := false; Print( "   reference: ", a, "\n   pipeline:  ", b, "\n" ); fi;
    od;
    Print( "comparison of the signatures: ", ok, "\n" );
    return ok;
end;
