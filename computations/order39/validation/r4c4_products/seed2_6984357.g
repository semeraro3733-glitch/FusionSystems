# r4c4.6984357 recomputed from Stage 1a with the random seed 2, 29 November 2026, in a scratch directory (own data/systems, data/borels, logs, work; the other data linked read only); the scratch path is replaced by <scratch>.
# seed-2 recomputation of r4c4.6984357, 29 November 2026, in a scratch directory
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
FS39_DIR := "<scratch>";
Read( FS_Repo( "order39/scripts/stage2.g" ) );
Read( FS_Repo( "order39/scripts/unit1a.g" ) );
Read( FS_Repo( "order39/scripts/recompute_group.g" ) );
FS39_SEED := 2;
SetInfoLevel( InfoFusionSystems, 1 );
FS39_RecomputeGroup( 4, 4, 6984357 );
QUIT;
