# Is the fusion system of POmega12+(2) (not among the 47 systems found on
# Syl_3(Alt(18)) by its description) accepted by the saturation criterion?
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reference_a18_classical.g" ) );
FS38_CheckOmega12 := function()
    local G, PG, F, r, d, t;
    for G in [ [ "POmega12+(2)", function() local G; G := Omega( 1, 12, 2 ); return FS38_PermOnLines( G, FS38_IsotropicVector( G, 12, 2, false ) ); end ],
               [ "PSU7(2)", function() local G; G := SU( 7, 2 ); return FS38_PermOnLines( G, FS38_IsotropicVector( G, 7, 4, true ) ); end ] ] do
        t := Runtime();
        PG := G[2]();
        F := GroupFusionSystem( PG, 3 );
        Print( G[1], ": ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
        r := FS_IsSaturatedWithReason( F );
        Print( "  saturation criterion: ", r, "; O_3(F) = 1: ", IsOpFTrivial( F ), "; O^3: ", IsPPerfectFusionSystem( F ), " (", Runtime() - t, " ms)\n" );
        Print( "  essential subgroups: ", List( F!.ess, E -> [ Size( E ), IsElementaryAbelian( E ), Size( Center( E ) ), Index( Normalizer( F!.S, E ), E ) ] ), "\n" );
        Print( "  |Aut_F(E)| : ", List( [ 1 .. Length( F!.ess ) ], i -> Size( Group( Concatenation( F!.essauts[i], FS_InnerAutGenerators( F!.ess[i] ) ) ) ) ), "\n" );
    od;
end;
