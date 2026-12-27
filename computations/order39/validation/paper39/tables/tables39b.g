# tables39b.g   The tables of the saturated fusion systems on a group S of order 3^9 (the addendum on the groups of order 3^9).
#
# For the systems stored in data/systems/<label>.g: the F-classes of essential subgroups as sets of S-classes, with
# Out_F(E) for each, and Out_F(S). The systems are only given up to isomorphism; to put them into one table, each is
# replaced by its image under an automorphism of S, chosen such that few S-classes occur in all (greedy, the systems
# with the most S-classes first). A column of the table is then an S-class of subgroups of S.
#
# T39_Run( label, code, which, out ): which = the numbers of the systems, or fail for all.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
Read( FS_Repo( "order39/scripts/stage2.g" ) );

T39_Type := function( P )
    if IsAbelian( P ) then return Concatenation( "ab ", String( AbelianInvariants( P ) ) ); fi;
    if Size( P ) <= 729 then return Concatenation( String( Size( P ) ), "#", String( IdGroup( P )[2] ) ); fi;
    return Concatenation( "order ", String( Size( P ) ), " d ", String( RankPGroup( P ) ), " cl ", String( NilpotencyClassOfGroup( P ) ),
                          " exp ", String( Exponent( P ) ), " |Z| ", String( Size( Centre( P ) ) ), " |P'| ", String( Size( DerivedSubgroup( P ) ) ),
                          " |Phi| ", String( Size( FrattiniSubgroup( P ) ) ) );
end;

T39_Run := function( label, code, which, out )
    local S, reg, systems, i, F, r, comps, E, c, A, hE, hS, gens, X, todo, id, imgs, g, perms, P, order, C, chosen, best, bestval, orb, reps,
          x, y, k, new, val, L, sys, cols, row, j, e, Out, t0, seenrows, ids, orbs, names, m, stab, dataset, cont, bound, nm;
    t0 := Runtime();
    Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    PrintTo( out, "" );
    S := PcGroupCode( code, 3^9 );
    Read( Concatenation( FS_Repo( "order39/data/systems/" ), label, ".g" ) );
    if which = fail then which := [ 1 .. Length( FS39_SYSTEMS ) ]; fi;
    reg := FS_ClassRegistry( S );
    systems := [];
    for i in which do
        F := FS39_SystemFromData( S, FS39_SYSTEMS[i].data );
        r := rec( no := i, outS := FS_ComplementData( F ).model, ess := [] );
        r.outSdesc := StructureDescription( r.outS ); r.outSorder := Size( r.outS );
        comps := [];
        for E in F!.ess do
            c := Set( FS_ComponentOf( F, FS_NodeOf( F, E )[1] ) );
            if c in comps then continue; fi;
            Add( comps, c );
            if not FS_IsGenuineEssentialNode( F, c[1] ) then Out( "# system ", i, ": a stored subgroup is not essential\n" ); continue; fi;
            m := Maximum( List( c, j -> F!.nodes[j].nS ) );
            if ForAny( c, j -> F!.nodes[j].nS < m ) then Out( "# system ", i, ": not all members of the F-class are fully normalized: ", List( c, j -> F!.nodes[j].nS ), "\n" ); fi;
            hE := FS_AutHandle( E );
            A := FS_AutSubgroup( hE, Concatenation( FS_AutSGenerators( F, E ), FS_AutFGenerators( F, E ) ) );
            Add( r.ess, rec( ids := Set( List( c, j -> FS_RegistryPosition( S, F!.nodes[j].rep )[1] ) ),
                             out := FS38_OutDesc( A, E ), outorder := Size( A ) / Index( E, Centre( E ) ) ) );
        od;
        Add( systems, r );
    od;
    Out( "# ", label, ": ", Length( systems ), " systems rebuilt, ", Runtime() - t0, " ms\n" );
    # the action of Aut(S) on the S-classes
    hS := FS_AutHandle( S );
    gens := List( GeneratorsOfGroup( hS.model ), hS.from );
    X := Set( Concatenation( List( systems, r -> Concatenation( List( r.ess, e -> e.ids ) ) ) ) );
    imgs := List( gens, g -> [] );
    todo := ShallowCopy( X ); X := ShallowCopy( X );
    while Length( todo ) > 0 do
        id := Remove( todo );
        for k in [ 1 .. Length( gens ) ] do
            y := FS_RegistryPosition( S, ImagesSet( gens[k], reg.reps[id] ) )[1];
            imgs[k][ Position( X, id ) ] := y;
            if not y in X then Add( X, y ); Add( todo, y ); fi;
        od;
    od;
    perms := List( imgs, l -> PermList( List( l, y -> Position( X, y ) ) ) );
    P := Group( Concatenation( perms, [ () ] ) );
    Out( "# Aut(S) acts on ", Length( X ), " S-classes as a group of order ", Size( P ), " with orbits of lengths ", List( Orbits( P, [ 1 .. Length( X ) ] ), Length ), "\n" );
    for r in systems do for e in r.ess do e.pos := Set( List( e.ids, y -> Position( X, y ) ) ); od; od;
    order := [ 1 .. Length( systems ) ];
    SortBy( order, i -> [ - Sum( systems[i].ess, e -> Length( e.pos ) ), systems[i].outSorder, i ] );
    C := []; chosen := [];
    for i in order do
        r := systems[i];
        L := List( r.ess, e -> e.pos );
        # the orbit of the tuple of sets, with representatives
        orb := [ L ]; reps := [ () ]; dataset := NewDictionary( L, false ); AddDictionary( dataset, L );
        k := 1; bound := 60000;
        while k <= Length( orb ) and Length( orb ) < bound do
            for g in GeneratorsOfGroup( P ) do
                y := OnTuplesSets( orb[k], g );
                if not KnowsDictionary( dataset, y ) then AddDictionary( dataset, y ); Add( orb, y ); Add( reps, reps[k] * g ); fi;
            od;
            k := k + 1;
        od;
        if k <= Length( orb ) then Out( "# system ", r.no, ": the orbit was cut at ", Length( orb ), "\n" ); fi;
        best := fail; bestval := fail;
        for k in [ 1 .. Length( orb ) ] do
            new := Difference( Union( Concatenation( [ [] ], orb[k] ) ), C );
            # agreement with the systems chosen before: equal or nested F-classes, and F-classes which are unions of others
            val := 0;
            for x in chosen do
                for j in [ 1 .. Length( orb[k] ) ] do
                    for e in x.ess do
                        if e.cpos = orb[k][j] then val := val + 4; if e.out = r.ess[j].out then val := val + 1; fi;
                        elif IsSubset( e.cpos, orb[k][j] ) or IsSubset( orb[k][j], e.cpos ) then
                            val := val + 1; if e.out = r.ess[j].out then val := val + 1; fi;
                        elif Length( Intersection( e.cpos, orb[k][j] ) ) > 0 then val := val - 4; fi;
                    od;
                od;
                for e in x.ess do
                    y := Filtered( orb[k], z -> IsSubset( e.cpos, z ) );
                    if Length( y ) > 1 and Union( y ) = e.cpos then val := val + 4; fi;
                od;
                for j in [ 1 .. Length( orb[k] ) ] do
                    y := Filtered( x.ess, z -> IsSubset( orb[k][j], z.cpos ) );
                    if Length( y ) > 1 and Union( List( y, z -> z.cpos ) ) = orb[k][j] then val := val + 4; fi;
                od;
            od;
            if bestval = fail or [ Length( new ), -val ] < bestval then best := k; bestval := [ Length( new ), -val ]; fi;
        od;
        for j in [ 1 .. Length( r.ess ) ] do r.ess[j].cpos := orb[best][j]; od;
        C := Union( C, Union( Concatenation( [ [] ], orb[best] ) ) );
        Add( chosen, r );
        Out( "# system ", r.no, ": orbit ", Length( orb ), ", new classes ", bestval[1], "\n" );
    od;
    cols := ShallowCopy( C );
    SortBy( cols, x -> [ - Size( reg.reps[ X[x] ] ), x ] );
    orbs := Orbits( P, [ 1 .. Length( X ) ] );
    nm := x -> Concatenation( "P", String( Position( cols, x ) ) );
    for x in cols do
        E := reg.reps[ X[x] ];
        Out( "COLUMN ", nm( x ), ": order 3^", LogInt( Size( E ), 3 ), ", |N_S(P):P| = ", Index( Normalizer( S, E ), E ), ", ", T39_Type( E ),
             ", Aut(S)-orbit no. ", PositionProperty( orbs, o -> x in o ), " of length ", Length( First( orbs, o -> x in o ) ),
             ", number of S-conjugates ", Index( S, Normalizer( S, E ) ), ", |P meet S'| = ", Size( Intersection( E, DerivedSubgroup( S ) ) ),
             ", |P meet Phi(S)| = ", Size( Intersection( E, FrattiniSubgroup( S ) ) ), ", |Phi(P)| = ", Size( FrattiniSubgroup( E ) ),
             "; generators (exponents) ", List( MinimalGeneratingSet( E ), z -> ExponentsOfPcElement( Pcgs( S ), z ) ), "\n" );
        cont := Filtered( cols, y -> y <> x and Size( reg.reps[ X[y] ] ) < Size( E ) and
                          ForAny( AsList( ConjugacyClassSubgroups( S, reg.reps[ X[y] ] ) ), z -> IsSubset( E, z ) ) );
        Out( "   contains conjugates of: ", List( cont, nm ), "\n" );
    od;
    SortBy( systems, r -> r.no );
    for r in systems do
        Out( "ROW ", r.no, " | " );
        for x in cols do
            e := First( r.ess, e -> x in e.cpos );
            if e = fail then Out( "- | " );
            else
                y := First( cols, z -> z in e.cpos );
                if y = x then Out( e.out, " (", e.outorder, ") | " ); else Out( nm( y ), "~", nm( x ), " | " ); fi;
            fi;
        od;
        Out( r.outSdesc, " (", r.outSorder, ")\n" );
    od;
    Out( "# done ", Runtime() - t0, " ms\n" );
end;
