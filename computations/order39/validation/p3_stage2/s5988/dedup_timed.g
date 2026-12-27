# dedup_timed.g (15 Dec 2026, scratch): FS_DedupConjugates of the package with a line per call (sizes of the groups) and
# per RepresentativeAction (sizes, time), to see which comparisons the setup of p3.5988 makes.  Changes no result.
MakeReadWriteGlobal( "FS_DedupConjugates" );
FS_DedupConjugates := function( list, C )
    local res, K, inv, r, old, t0, t1, ra;
    t0 := Runtime();
    if Length( list ) > 1 then Print( "#DD call: ", Length( list ), " groups of orders ", List( list, Size ), ", |C| = ", Size( C ), "\n" ); fi;
    res := [];
    for K in list do
        inv := [ Size( K ), Collected( List( ConjugacyClasses( K ), c -> [ Order( Representative( c ) ), Size( c ) ] ) ) ];
        old := false;
        for r in res do
            if r.inv = inv then
                Print( "#DD   RepresentativeAction( C, K1, K2 ) for two groups of order ", Size( K ), " ...\n" );
                t1 := Runtime(); ra := RepresentativeAction( C, r.K, K );
                Print( "#DD   ... ", ra <> fail, " (", Runtime() - t1, " ms)\n" );
                if ra <> fail then old := true; break; fi;
            fi;
        od;
        if not old then Add( res, rec( K := K, inv := inv ) ); fi;
    od;
    if Length( list ) > 1 then Print( "#DD done: ", Length( res ), " of ", Length( list ), " (", Runtime() - t0, " ms)\n" ); fi;
    return List( res, r -> r.K );
end;
MakeReadOnlyGlobal( "FS_DedupConjugates" );
Print( "#I dedup_timed.g read\n" );
