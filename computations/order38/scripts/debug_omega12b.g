# F27 vs F28: which of the systems on the Borel of F_S(POmega12+(2)) is the
# group's system, and what is their full Aut_F(E3)?  Compares the closure
# (FS_AutFGenerators), a brute-force lower bound (restrictions of
# Aut_F(E2) to E3 = base group) and the containment tests.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reference_a18_classical.g" ) );
FS38_DebugOmega12b := function()
    local G, PG, F, S, cheap, opts, proto, classcands, i, h, A, borels, hits, L, M, E3, hE, full, lower, gens, E, a, j, alpha, d, F0;
    G := Omega( 1, 12, 2 ); PG := FS38_PermOnLines( G, FS38_IsotropicVector( G, 12, 2, false ) );
    F := GroupFusionSystem( PG, 3 ); S := F!.S;
    E3 := First( F!.ess, E -> IsElementaryAbelian( E ) and Size( E ) = 729 );
    hE := FS_AutHandle( E3 );
    Print( "group system: ", FS38_DescLine( FS38_Describe( F ) ), "\n  |Aut_G(E3)| = ", Size( FS_AutSubgroup( hE, Concatenation( FS_AutSGenerators( F, E3 ), FS_AutFGenerators( F, E3 ) ) ) ), "\n" );
    cheap := FS38_Cheap( S );
    opts := rec( OpTriv := true, pPerfect := true, OutFSOrders := fail, exhaustive := false );
    opts.protoCandidates := List( cheap.cands, c -> c.E ); opts.candidates := FS38_TableCandidates;
    proto := ProtoEssentialSubgroups( S, rec( candidates := opts.protoCandidates ) );
    classcands := List( [ 1 .. Length( proto.autreps ) ], i -> ProtoEssentialAutomizerCandidates( S, proto.autreps[i], rec( candidates := opts.candidates ) ) );
    h := FS_AutHandle( S ); A := FS_ComplementData( F ).autF;
    borels := BorelSubgroups( S );
    hits := Filtered( [ 1 .. Length( borels ) ], j -> Size( borels[j].model ) = 16 and RepresentativeAction( h.model, A, ClosureGroup( borels[j].model, FS_AutInn( h ) ) ) <> fail );
    L := FS_FusionSystemsForBorel( S, borels[ hits[1] ], proto, classcands, opts );
    Print( Length( L ), " systems on the Borel\n" );
    for i in [ 1 .. Length( L ) ] do
        M := L[i];
        E := First( M!.ess, E -> IsElementaryAbelian( E ) and Size( E ) = 729 );
        if E = fail then Print( "system ", i, ": no 3^6 among the stored essentials: ", FS38_DescLine( FS38_Describe( M ) ), "\n" ); continue; fi;
        hE := FS_AutHandle( E );
        full := FS_AutSubgroup( hE, Concatenation( FS_AutSGenerators( M, E ), FS_AutFGenerators( M, E ) ) );
        # brute force: stored automizer of E plus restrictions of the full automizers of the stored essentials containing E
        gens := ShallowCopy( Concatenation( FS_AutSGenerators( M, E ), M!.essauts[ Position( M!.ess, E ) ] ) );
        for j in [ 1 .. Length( M!.ess ) ] do
            if M!.ess[j] <> E and IsSubset( M!.ess[j], E ) then
                for a in Concatenation( FS_AutSGenerators( M, M!.ess[j] ), FS_AutFGenerators( M, M!.ess[j] ) ) do
                    if ImagesSet( a, E ) = E then Add( gens, FS_RestrictAut( a, E ) ); fi;
                od;
            fi;
        od;
        for a in M!.autSgens do if ImagesSet( a, E ) = E then Add( gens, FS_RestrictAut( a, E ) ); fi; od;
        lower := FS_AutSubgroup( hE, gens );
        Print( "system ", i, ": ", FS38_DescLine( FS38_Describe( M ) ), "\n   closure |Aut_F(E3)| = ", Size( full ), ", brute-force lower bound = ", Size( lower ),
               ", lower <= closure: ", IsSubset( full, lower ), "\n   IsIsomorphic to group system: ", IsIsomorphicFusionSystems( M, F ) );
        alpha := IsomorphismFusionSystems( F, M );
        if alpha <> fail then
            Print( "; group system contained in M: ", FS_IsContainedIn( F, M, alpha ), ", M contained in group system: ", FS_IsContainedIn( M, F, FS_InverseIso( alpha ) ) );
        fi;
        Print( "\n" );
    od;
end;
