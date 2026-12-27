# check of scripts/autcache.g (9 December 2026): for the proto-essential candidates P = 3^{1+2}_+ x 3^k of some
# groups, the handle of P transported from the first such subgroup of the process against the handle computed
# directly, and the automizer candidates of P with both handles.
# usage (from order39):
#   gap -q -b -o 4g -l ";<repo>/gap" scripts/stage2.g scripts/autcache.g validation/autcache/unit.g \
#       -c 'AC_UNIT( [ [ "q425", 0, 312132 ], ... ] ); QUIT;'
SetInfoLevel( InfoFusionSystems, 0 );
AC_FAIL := 0;
AC_Say := function( arg )
    CallFuncList( Print, Concatenation( [ "# " ], arg, [ "\n" ] ) );
end;
AC_Check := function( label, S, X )
    local h, Y, h1, gX, gY, model, i, x, y, a, b, m, inn, okfrom, okhom, okto, okinn, okout, oksize, c, c1, desc, t0, t1, t2, t3;
    # the transported handle (the cache must already hold another subgroup of this order)
    t0 := Runtime();
    h := FS_AutHandle( X );
    t1 := Runtime() - t0;
    if not IsBound( h.cachedFrom ) then
        AC_Say( label, ": |P| = ", Size( X ), " not transported" ); AC_FAIL := AC_FAIL + 1;
        return;
    fi;
    # the handle computed directly, for a new object Y = X without the cache
    Y := SubgroupNC( Parent( X ), GeneratorsOfGroup( X ) );
    FS39_AUTCACHE := false;
    t0 := Runtime();
    h1 := FS_AutHandle( Y );
    t2 := Runtime() - t0;
    FS39_AUTCACHE := true;
    gX := AsList( Pcgs( X ) );
    gY := List( gX, g -> g );   # the same elements
    # (1) |Aut(P)|
    oksize := Size( h.group ) = Size( h1.group );
    # (2) from: 30 random elements of the model give automorphisms of X, and from is a homomorphism
    okfrom := true; okhom := true; okto := true;
    for i in [ 1 .. 30 ] do
        x := PseudoRandom( h.model ); y := PseudoRandom( h.model );
        a := h.from( x );
        if GroupHomomorphismByImages( X, X, gX, List( gX, g -> ImagesRepresentative( a, g ) ) ) = fail
           or Size( Group( List( gX, g -> ImagesRepresentative( a, g ) ) ) ) <> Size( X ) then okfrom := false; fi;
        # from( x y ) = from( x ) * from( y ) (as maps, x applied first)
        b := h.from( x * y );
        if List( gX, g -> ImagesRepresentative( b, g ) ) <> List( gX, g -> ImagesRepresentative( h.from( y ), ImagesRepresentative( a, g ) ) ) then okhom := false; fi;
        if h.to( a ) <> x then okto := false; fi;
    od;
    # (3) to: the generators of Aut(P) from the direct handle, and inner and S-automorphisms, map back
    for a in Concatenation( GeneratorsOfGroup( h1.group ), List( GeneratorsOfGroup( Normalizer( S, X ) ), g -> ConjugatorAutomorphismNC( X, g ) ) ) do
        b := GroupHomomorphismByImagesNC( X, X, gX, List( gX, g -> ImagesRepresentative( a, g ) ) );
        m := h.to( b );
        if List( gX, g -> ImagesRepresentative( h.from( m ), g ) ) <> List( gX, g -> ImagesRepresentative( b, g ) ) then okto := false; fi;
    od;
    # (4) Inn(P)
    inn := SubgroupNC( h.model, List( GeneratorsOfGroup( X ), g -> h.to( ConjugatorAutomorphismNC( X, g ) ) ) );
    okinn := Size( inn ) = Size( h.inn ) and IsSubset( h.inn, inn ) and Size( h.inn ) = Size( X ) / Size( Centre( X ) );
    # (5) Out(P)
    okout := Size( h.out.Mbar ) * Size( X ) / Size( Centre( X ) ) = Size( h1.group );
    # (6) the automizer candidates with both handles (the candidate function of Stage 2)
    t0 := Runtime();
    c := ProtoEssentialAutomizerCandidates( S, X, rec( candidates := FS39_Stage2Candidates ) );
    t3 := Runtime() - t0;
    FS39_AUTCACHE := false;
    c1 := ProtoEssentialAutomizerCandidates( S, Y, rec( candidates := FS39_Stage2Candidates ) );
    FS39_AUTCACHE := true;
    desc := function( c )
        if IsRecord( c ) then
            return [ "closures", SortedList( List( c.closures, Size ) ), SortedList( List( c.extra, Size ) ) ];
        fi;
        return [ "list", SortedList( List( c, Size ) ) ];
    end;
    if not ( oksize and okfrom and okhom and okto and okinn and okout and desc( c ) = desc( c1 ) ) then AC_FAIL := AC_FAIL + 1; fi;
    AC_Say( label, ": |P| = ", Size( X ), ", |Aut(P)| = ", Size( h1.group ), ": size ", oksize, ", from ", okfrom, ", hom ", okhom,
            ", to ", okto, ", inn ", okinn, ", out ", okout, ", candidates ", desc( c ) = desc( c1 ), " ", desc( c ),
            " (ms: handle ", t1, " cached vs ", t2, " direct; candidates ", t3, " cached)" );
end;
AC_UNIT := function( list )
    local v, S, label, cheap, Xs, X;
    FS39_AUTCACHE := true;
    for v in list do
        label := FS39_Label( v[1], v[2], v[3] );
        S := FS39_Group( v[1], v[2], v[3] );
        cheap := FS38_Cheap( S );
        Xs := Filtered( List( cheap.cands, c -> c.E ), E -> FS39_HeisenbergProductGens( E ) <> fail );
        AC_Say( label, ": ", Length( cheap.cands ), " Stage 1a candidates, ", Length( Xs ), " of type 3^{1+2}_+ x 3^k, orders ", List( Xs, Size ) );
        for X in Xs do
            if First( FS39_AutCacheReps, r -> r.n = LogInt( Size( X ), 3 ) ) = fail then
                # the first of its order: registered by the hook (and computed directly)
                FS_AutHandle( X );
                AC_Say( label, ": |P| = ", Size( X ), " registered as the first of its order" );
            else
                AC_Check( label, S, X );
            fi;
        od;
    od;
    AC_Say( "hits ", FS39_AutCacheHits, ", failures ", AC_FAIL );
end;
