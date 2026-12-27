# Corrected descriptions (full automizers Aut_F(E)) of the systems on
# Syl_3(Alt(18)) and Syl_3(PSp4(9)): the enumeration is repeated (it is
# deterministic, so the numbering agrees with logs/reference_known_ident.log)
# and the descriptions are written to logs/redescribe_known.log.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_RedescribeKnown := function( which )
    local K, i, r, out, j, old, stored, F, E, hE, A;
    K := FS_KnownGroups38();
    out := OutputTextFile( FS_Repo( "order38/logs/redescribe_known.log" ), true ); SetPrintFormattingStatus( out, false );
    for i in which do
        r := FS38_Stage2( K[i].group, K[i].name, Concatenation( FS_Repo( "order38/logs/stage2_known_" ), String( i ), "_v2.log" ), rec() );
        AppendTo( out, K[i].name, ": ", Length( r.systems ), " fusion systems, incomplete = ", r.incomplete, "\n" );
        for j in [ 1 .. Length( r.systems ) ] do
            F := r.systems[j];
            # the stored (generating) automizers, for comparison
            stored := [];
            for E in F!.ess do
                hE := FS_AutHandle( E );
                A := FS_AutSubgroup( hE, Concatenation( FS_AutSGenerators( F, E ), F!.essauts[ Position( F!.ess, E ) ] ) );
                Add( stored, Size( A ) / Index( E, Center( E ) ) );
            od;
            AppendTo( out, "  F", j, ": ", FS38_DescLine( r.descriptions[j] ), "  [stored automizer orders: ", stored, "]\n" );
        od;
    od;
    AppendTo( out, "DONE\n" );
    CloseStream( out );
end;
