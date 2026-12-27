# Positive control for a Stage 1a file (CL_FILE, read after scripts/stage1a_cache.g with FS39_CHAIN_CACHE = false):
# every group of data/systems/*.g that is stored here must survive Stage 1a, and every essential subgroup of each of
# its known systems must be S-conjugate to a candidate of the Stage 1a record.  Output CL_OUT.  Run in the context of
# scripts/stage1b2_batch.g.
FS39_CHAIN_CACHE := false;
Read( FS39_Path( "scripts/stage1a_cache.g" ) );
Read( CL_FILE );
SizeScreen( [ 4096, 100 ] );
PrintTo( CL_OUT, "" );
CL_bad := 0; CL_ness := 0;
for f in SortedList( Filtered( DirectoryContents( FS39_Path( "data/systems" ) ), f -> Length( f ) > 2 and f{[ Length( f ) - 1 .. Length( f ) ]} = ".g" ) ) do
    label := f{[ 1 .. Length( f ) - 2 ]};
    w := SplitString( label, "." );
    if w[1] = "known" then rc := [ "known", 0 ];
    else rc := List( SplitString( w[1]{[ 2 .. Length( w[1] ) ]}, "c" ), Int );
    fi;
    Unbind( FS39_SYSTEMS );
    Read( FS39_Path( "data/systems/", f ) );
    if not IsBound( FS39_ReadFamily( rc[1], rc[2] )[ Int( w[2] ) ] ) then
        AppendTo( CL_OUT, label, ": not stored here\n" ); continue;
    fi;
    S := FS39_Group( rc[1], rc[2], Int( w[2] ) );
    S := PcGroupCode( CodePcGroup( S ), Size( S ) );
    pcgsS := Pcgs( S );
    t := Runtime();
    r := FS38_Cheap( S );
    t := Runtime() - t;
    if r.status <> "survive" then
        CL_bad := CL_bad + 1;
        AppendTo( CL_OUT, label, ": ERROR: rejected in Stage 1a: ", r.reason, "\n" );
        continue;
    fi;
    miss := 0; ness := 0;
    for sys in FS39_SYSTEMS do
        for e in sys.data.ess do
            ness := ness + 1;
            Es := SubgroupNC( S, List( e.gens, v -> PcElementByExponentsNC( pcgsS, v ) ) );
            if not ForAny( r.cands, c -> Size( c.E ) = Size( Es ) and IsConjugate( S, c.E, Es ) ) then miss := miss + 1; fi;
        od;
    od;
    CL_ness := CL_ness + ness;
    if miss > 0 then CL_bad := CL_bad + 1; fi;
    AppendTo( CL_OUT, label, ": survive, ", Length( r.cands ), " candidates ", List( r.cands, c -> c.order ), "; ", Length( FS39_SYSTEMS ),
              " systems, ", ness, " essentials, ", miss, " not among the candidates; ", t, " ms\n" );
od;
AppendTo( CL_OUT, "# groups with an error: ", CL_bad, "; essentials checked: ", CL_ness, "\n" );
if IsBound( FS39_LZ_Counts ) then AppendTo( CL_OUT, "# LZ ", FS39_LZ_Counts, "\n" ); fi;
QUIT;
