#############################################################################
##
##  closure_tables.g   The look-up tables of t-closures of GL_n(p) for
##                     cyclic T = <t> of order p (p = 7, n = 2, ..., 5), one
##                     row per Jordan type of t.  The enumeration is the
##                     recursive Aschbacher analysis of
##                     order38/scripts/cyclic_closures.g, which does not
##                     depend on the prime.
##
##  Output: data/gl<n>_c<p>_table.g with
##   GLTABLE_C<p>_<n> := [ rec( Ttype := "C<p>", jordan := [ sizes ], Tmats := [ t ],
##                              NT := |N_{GL}(T)|, incomplete := [ ... ],
##                              closures := [ rec( size, desc, NKT, irreducible, composition, gens ) ] ) ]
##  (the closure T itself is not listed).
##
##  usage: Read( this ); FS76_MakeClosureTable( n );
##
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order76/scripts/common.g" ) ); fi;
Read( Concatenation( FS76_REPO, "/order38/scripts/cyclic_closures.g" ) );
CC.p := FS76_P;

FS76_ClosureTableFile := function( n )
    return FS76_TablePath( Concatenation( "gl", String( n ), "_c", FS76_PName, "_table.g" ) );
end;

FS76_MakeClosureTable := function( n, order... )
    local a, file, name, ints, rows, r, types, lam, t, tp, t0, Ks, NT, mats, K, desc, c, out, F;
    F := FS76_F;
    a := CC_Ambient( n, FS76_P );
    CC.log := FS76_Path( "logs/gl", String( n ), "_c", FS76_PName, "_closures.log" );
    AppendTo( CC.log, "# (re)start\n" );
    ints := m -> List( m, row -> List( row, IntFFE ) );
    rows := [];
    file := FS76_ClosureTableFile( n );
    name := Concatenation( "GLTABLE_C", FS76_PName, "_", String( n ) );
    # resume: keep the complete rows of an existing table file
    if IsExistingFile( file ) then
        Read( file );
        for r in ValueGlobal( name ) do
            if Length( r.incomplete ) = 0 then
                r := ShallowCopy( r );
                r.Tmats := List( r.Tmats, m -> ImmutableMatrix( F, m * One( F ) ) );
                r.closures := List( r.closures, function( c ) c := ShallowCopy( c ); c.gens := List( c.gens, m -> ImmutableMatrix( F, m * One( F ) ) ); return c; end );
                Add( rows, r );
                CC_Log( "TYPE ", r.jordan, ": ", Length( r.closures ), " closures (from the existing table)" );
            fi;
        od;
    fi;
    types := CC_UnipotentTypes( n );
    # an optional second argument: the Jordan types to be treated first (a
    # row is written as soon as it is complete, and Stage 2 uses the rows
    # which are present)
    if Length( order ) > 0 then types := Concatenation( order[1], Filtered( types, l -> not l in order[1] ) ); fi;
    for lam in types do
        if ForAny( rows, r -> r.jordan = lam ) then continue; fi;
        t := CC_JordanMatrix( F, lam );
        tp := CC_Perm( a, t );
        t0 := Runtime();
        CC.incomplete := [];
        Ks := CC_ClosuresGL( n, FS76_P, t );
        NT := Normalizer( a.Gp, Group( tp ) );
        r := rec( Ttype := Concatenation( "C", FS76_PName ), jordan := lam, Tmats := [ t ], NT := Size( NT ), incomplete := ShallowCopy( CC.incomplete ), closures := [] );
        for mats in Ks do
            K := CC_PermGroup( a, mats );
            if Size( K ) = FS76_P then continue; fi;
            desc := CALL_WITH_CATCH( StructureDescription, [ K ] );
            if desc[1] then desc := desc[2]; else desc := Concatenation( "order ", String( Size( K ) ) ); fi;
            c := rec( size := Size( K ), desc := desc, NKT := Size( Normalizer( K, Group( tp ) ) ),
                      composition := List( MTX.CompositionFactors( GModuleByMats( mats, F ) ), m -> m.dimension ),
                      irreducible := MTX.IsIrreducible( GModuleByMats( mats, F ) ), gens := mats );
            Add( r.closures, c );
        od;
        SortBy( r.closures, c -> [ c.size, c.desc ] );
        CC_Log( "TYPE ", lam, ": ", Length( r.closures ), " closures (", Runtime() - t0, " ms); incomplete = ", r.incomplete );
        Add( rows, r );
        # write after every type (resumable)
        out := OutputTextFile( file, false );
        SetPrintFormattingStatus( out, false );
        AppendTo( out, "# GL(", n, ",", FS76_P, ") look-up table for cyclic T = <t> of order ", FS76_P, ": the t-closures K (t in K = <t^K>, |K|_", FS76_P, " = ", FS76_P, ", K <> T), one per C_{GL}(t)-class\n" );
        AppendTo( out, name, " := [\n" );
        for r in rows do
            AppendTo( out, "rec( Ttype := \"", r.Ttype, "\", jordan := ", r.jordan, ", Tmats := ", List( r.Tmats, ints ), ", NT := ", r.NT, ", incomplete := ", r.incomplete, ",\n   closures := [\n" );
            for c in r.closures do
                AppendTo( out, "     rec( size := ", c.size, ", desc := \"", c.desc, "\", NKT := ", c.NKT, ", irreducible := ", c.irreducible,
                          ", composition := ", c.composition, ", gens := ", List( c.gens, ints ), " ),\n" );
            od;
            AppendTo( out, "   ] ),\n" );
        od;
        AppendTo( out, "];\n" );
        CloseStream( out );
    od;
    CC_Log( "DONE" );
    return rows;
end;
