#############################################################################
##
##  make_cc_cache.g   the t-closures of GL(n,3), n = 5, for every
##                    unipotent Jordan type of an element of order 3, from
##                    ../order38/scripts/cyclic_closures.g (CC_ClosuresGL),
##                    written to data/cc_cache_gl5.g (29 November 2026, for the class of r6c3.52310 with Out(P)/O_3 = GL(5,3) x GL(2,3)).
##
##  scripts/flag_closures.g reads that file into CC.cache, so that the table
##  route of FS39_FlagTableClosures does not compute them again in every
##  Stage 2 process (about 10 s for GL(4,3)).  Each entry is the record that
##  CC_ClosuresGL itself stores (t0 and the generators of the closures, one
##  per C_GL(t0)-class); CC_ClosuresGL conjugates them to the given t.
##
##  usage (in order39): gap -q -b -o 4g -l ";<repo>/gap" scripts/make_cc_cache.g -c 'QUIT;'
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/cyclic_closures.g" ) );
FS39_MakeCCCache := function( file )
    local out, n, type, t, t0, L, key, e, ints;
    ints := m -> List( m, r -> List( r, IntFFE ) );
    out := OutputTextFile( file, false ); SetPrintFormattingStatus( out, false );
    AppendTo( out, "# t-closures of GL(5,3), one entry per unipotent Jordan type (CC_ClosuresGL; scripts/make_cc_cache.g)\n" );
    for n in [ 5 ] do
        for type in CC_UnipotentTypes( n ) do
            t := ImmutableMatrix( GF( 3 ), CC_JordanMatrix( GF( 3 ), type ) );
            t0 := Runtime();
            L := CC_ClosuresGL( n, 3, t );
            key := Concatenation( "c", String( n ), "_3_", String( CC_JordanType( t ) ), "_false" );
            if not IsBound( CC.cache.( key ) ) then Error( "FS39_MakeCCCache: no cache entry ", key ); fi;
            e := CC.cache.( key );
            AppendTo( out, "CC.cache.(\"", key, "\") := rec( t0 := ImmutableMatrix( GF(3), ", ints( e.t0 ), " * Z(3)^0 ), gens := List( ",
                      List( e.gens, l -> List( l, ints ) ), ", l -> List( l, m -> ImmutableMatrix( GF(3), m * Z(3)^0 ) ) ) );\n" );
            Print( "#C GL(", n, ",3), type ", type, ": ", Length( L ), " closures of orders ", List( e.gens, l -> Size( Group( l ) ) ), " (", Runtime() - t0, " ms)\n" );
        od;
    od;
    CloseStream( out );
end;
FS39_MakeCCCache( "data/cc_cache_gl5.g" );
