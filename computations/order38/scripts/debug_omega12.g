# Why is F_S(POmega12+(2)) missing from the 47 systems found on Syl_3(Alt(18))?
# Reproduce the enumeration (as in FS38_Stage2 / AllFusionSystems) on the
# group's own Sylow subgroup for the Borel subgroup Aut_F(S) only.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reference_a18_classical.g" ) );
FS38_DebugOmega12 := function()
    local G, PG, F, S, cheap, opts, proto, classcands, i, h, A, borels, b, hits, L, M, d, copts, w, j;
    G := Omega( 1, 12, 2 ); PG := FS38_PermOnLines( G, FS38_IsotropicVector( G, 12, 2, false ) );
    F := GroupFusionSystem( PG, 3 );
    S := F!.S;
    Print( "F_S(POmega12+(2)): ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
    cheap := FS38_Cheap( S );
    opts := rec( OpTriv := true, pPerfect := true, OutFSOrders := fail, exhaustive := false );
    opts.protoCandidates := List( cheap.cands, c -> c.E );
    opts.candidates := FS38_TableCandidates;
    proto := ProtoEssentialSubgroups( S, rec( candidates := opts.protoCandidates ) );
    Print( Length( proto.autreps ), " Aut(S)-classes of proto-essentials, orders ", List( proto.autreps, Size ), "; S-classes: ", Length( proto.sreps ), "\n" );
    classcands := [];
    for i in [ 1 .. Length( proto.autreps ) ] do
        classcands[i] := ProtoEssentialAutomizerCandidates( S, proto.autreps[i], rec( candidates := opts.candidates ) );
        Print( "  class ", i, " (order ", Size( proto.autreps[i] ), "): ", FS_CandCount( classcands[i] ), " candidate classes" );
        if IsRecord( classcands[i] ) then Print( " (frame record; extra: ", Length( classcands[i].extra ), ")" );
        else Print( ", orders ", Collected( List( classcands[i], Size ) ) ); fi;
        Print( "\n" );
    od;
    h := FS_AutHandle( S );
    A := FS_ComplementData( F ).autF;
    Print( "Aut_F(S): order ", Size( A ), ", Out order ", Size( A ) / Size( FS_AutInn( h ) ), "\n" );
    borels := BorelSubgroups( S );
    Print( Length( borels ), " Borels, orders ", List( borels, x -> Size( x.model ) ), "\n" );
    hits := Filtered( [ 1 .. Length( borels ) ], j -> Size( borels[j].model ) = Size( A ) / Size( FS_AutInn( h ) ) * 1 and
                 RepresentativeAction( h.model, A, ClosureGroup( borels[j].model, FS_AutInn( h ) ) ) <> fail );
    if hits = [] then
        hits := Filtered( [ 1 .. Length( borels ) ], j -> RepresentativeAction( h.model, A, borels[j].model ) <> fail );
    fi;
    Print( "Borels conjugate to Aut_F(S): ", hits, "\n" );
    SetInfoLevel( InfoFusionSystems, 3 );
    for j in hits do
        b := borels[j];
        L := FS_FusionSystemsForBorel( S, b, proto, classcands, opts );
        Print( "Borel ", j, ": ", Length( L ), " systems\n" );
        for M in L do
            d := FS38_DescLine( FS38_Describe( M ) );
            Print( "   ", d, "\n      isomorphic to F_S(POmega12+(2)): ", IsIsomorphicFusionSystems( M, F ), "\n" );
        od;
    od;
end;
