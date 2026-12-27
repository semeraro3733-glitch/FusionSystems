# which stored subgroup of the six further systems on known.4 is not essential, and why
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
S := PcGroupCode( 259903703777976785330044350025367552, 3^9 );
Read( FS_Repo( "order39/data/systems/known.4.g" ) );
for i in [ 54, 56 ] do
    F := FS39_SystemFromData( S, FS39_SYSTEMS[i].data );
    Print( "SYSTEM ", i, ": ", FS39_SYSTEMS[i].desc, "\n" );
    Print( "  stored: ", List( FS39_SYSTEMS[i].data.ess, e -> [ Size( Subgroup( S, List( e.gens, v -> PcElementByExponents( Pcgs( S ), v ) ) ) ) ] ), "\n" );
    for E in F!.ess do
        c := FS_NodeOf( F, E )[1];
        A := FS_AutSubgroup( FS_AutHandle( E ), Concatenation( FS_AutSGenerators( F, E ), FS_AutFGenerators( F, E ) ) );
        Print( "  E of order ", Size( E ), ", |N_S(E):E| = ", Index( Normalizer( S, E ), E ), ", ", Size( Centre( E ) ), ", |Out_F(E)| = ", Size( A ) / Index( E, Centre( E ) ),
               ", genuine: ", FS_IsGenuineEssentialNode( F, c ), ", fully normalized ", FS_IsFullyNormalized( F, E ), "\n" );
    od;
od;
QUIT;
