# r2c8.3 (maximal class, order 3^9, gamma_1 = C81 x C81, all elements outside gamma_1 of order 3): the proper
# non-trivial strongly closed subgroups of its seven systems (data/systems/r2c8.3.g), for the realizability argument
# (as for SmallGroup(243,26) in order38/report.tex, Section sec:prod27 (b); test as FS38_StronglyClosedSubgroups of
# order38/scripts/exotic_a18.g: N normal in S, Aut_F(S)-invariant, and a(N cap E) <= N for the generators a of the
# stored automizers of the essential subgroups E).  30 November 2026.
SizeScreen( [ 4096, 24 ] );
out := FS39_Path( "validation/r2c8_3/strongly_closed.out" );
PrintTo( out, "" );
Say := function( arg ) local o; o := OutputTextFile( out, true ); SetPrintFormattingStatus( o, false ); CallFuncList( AppendTo, Concatenation( [ o ], arg ) ); CloseStream( o ); end;
S := FS39_Group( 2, 8, 3 );
Read( FS39_Path( "data/systems/r2c8.3.g" ) );
L := LowerCentralSeries( S );
g1 := Centralizer( S, L[ Length( L ) - 2 ] );   # gamma_1 = C_S(gamma_{n-2}(S)/1) for maximal class? checked below
Say( "|S| = ", Size( S ), ", class ", Length( L ) - 1, ", |Z(S)| = ", Size( Center( S ) ), ", Aut-orders of the LCS: ", List( L, Size ), "\n" );
g1 := First( MaximalSubgroups( S ), M -> IsAbelian( M ) );
Say( "abelian maximal subgroup gamma_1: ", AbelianInvariants( g1 ), "; exponents outside it: ", Set( List( Filtered( AsList( S ), x -> not x in g1 ), Order ) ), "\n" );
nS := NormalSubgroups( S );
Say( Length( nS ), " normal subgroups, orders ", Collected( List( nS, Size ) ), "\n" );
SC := function( F )
    local res, N, ok, i, E, M;
    res := [];
    for N in nS do
        if Size( N ) = 1 or N = S then continue; fi;
        ok := ForAll( F!.autSgens, a -> Image( a, N ) = N );
        if not ok then continue; fi;
        for i in [ 1 .. Length( F!.ess ) ] do
            E := F!.ess[i];
            M := Intersection( N, E );
            if Size( M ) = 1 then continue; fi;
            if not ForAll( F!.essauts[i], a -> IsSubset( N, Image( a, M ) ) ) then ok := false; break; fi;
        od;
        if ok then Add( res, N ); fi;
    od;
    return res;
end;
for i in [ 1 .. Length( FS39_SYSTEMS ) ] do
    F := FS39_SystemFromData( S, FS39_SYSTEMS[i].data );
    sc := SC( F );
    Say( "F", i, ": ", Length( F!.ess ), " stored essential subgroups of orders ", List( F!.ess, Size ),
         "; proper non-trivial strongly closed subgroups: ", List( sc, N -> [ Size( N ), N = g1, IsAbelian( N ), AbelianInvariants( N ) ] ), "\n" );
    Say( "    ", FS39_SYSTEMS[i].desc, "\n" );
od;
Say( "DONE\n" );
QUIT;
