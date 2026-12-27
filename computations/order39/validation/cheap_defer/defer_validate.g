# Validation of FS39_CheapDefer (scripts/cheap_defer.g) against FS38_Cheap on
# groups of r3c5 for which FS38_Cheap finishes: whenever FS39_CheapDefer( S, rmax )
# rejects, FS38_Cheap( S ) must reject too.  Run with rmax = 6 (as used) and
# rmax = 4, 5 (more candidates deferred, so the comparison exercises the
# deferral more often).
#   gap -q -b -o 4g -l ";<repo>/gap" scripts/stage2.g scripts/unit1a.g scripts/recompute_group.g scripts/cheap_defer.g \
#       validation/cheap_defer/defer_validate.g -c 'FS39_DeferValidate( [ 65150 .. 65260 ], [ 4, 5, 6 ] ); QUIT;'
FS39_DeferValidate := function( idxs, rmaxs )
    local plist, offsets, k, idx, age, desc, S, t, r1, l1, rmax, r2, l2, bad, n, ndec;
    plist := GRPS39_CLASS_MATRIX[3][5];
    offsets := [ 0 ];
    for k in [ 1 .. Length( plist ) ] do offsets[k + 1] := offsets[k] + plist[k][3]; od;
    bad := 0; n := 0; ndec := 0;
    for idx in idxs do
        if idx in Concatenation( [ 65210, 65212, 65213 ], [ 65220 .. 65228 ] ) then continue; fi;
        k := First( [ 1 .. Length( plist ) ], j -> offsets[j] < idx and idx <= offsets[j + 1] );
        age := idx - offsets[k];
        desc := FS39_ParentDescendants( plist[k] );
        S := PcGroupCode( CodePcGroup( desc[age] ), FS39_ORDER );
        t := Runtime();
        r1 := CALL_WITH_CATCH( FS39_CheapOriginal, [ S ] );
        if not r1[1] then
            # (FS38_Cheap itself can exceed the memory limit in AutomorphismGroupPGroup, depending on
            # the random choices of autpgrp: then there is nothing to compare)
            Print( idx, " FS38_Cheap ", Runtime() - t, " ms: error\n" );
            continue;
        fi;
        r1 := r1[2];
        l1 := FS38_Line( idx, r1 );
        Print( idx, " FS38_Cheap ", Runtime() - t, " ms: ", l1{[ 1 .. Minimum( 110, Length( l1 ) ) ]}, "\n" );
        for rmax in rmaxs do
            t := Runtime();
            r2 := CALL_WITH_CATCH( FS39_CheapDefer, [ S, rmax ] );
            if r2[1] then
                l2 := FS38_Line( idx, r2[2] );
                if l2 <> l1 then
                    n := n + 1;
                    if r2[2].status = "reject" then ndec := ndec + 1; fi;
                fi;
                if r2[2].status = "reject" and r1.status <> "reject" then bad := bad + 1; Print( "  BAD\n" ); fi;
            else
                l2 := "error (survives with deferred candidates)";
                n := n + 1;
            fi;
            Print( "  rmax ", rmax, " ", Runtime() - t, " ms: ", l2{[ 1 .. Minimum( 200, Length( l2 ) ) ]}, "\n" );
        od;
    od;
    Print( "# deferral changed the line in ", n, " runs, of which ", ndec, " still rejected; unsound rejections: ", bad, "\n" );
end;
