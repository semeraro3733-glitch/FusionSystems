# r4c4.6981759 recomputed from Stage 1a with the random seed 2 (production: seed 1, 15 systems), 29 November 2026, 17:44-17:50 UTC.
# Run in a scratch directory: FS39_DIR with its own data/systems, data/borels, logs and work, the other data linked to the
# production files (read only); the scratch path is replaced by <scratch> here.
# seed-2 recomputation of r4c4.6981759 (15 systems in production), 29 November 2026, in a scratch directory
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
FS39_DIR := "<scratch>";
Read( FS_Repo( "order39/scripts/stage2.g" ) );
Read( FS_Repo( "order39/scripts/unit1a.g" ) );
Read( FS_Repo( "order39/scripts/recompute_group.g" ) );
FS39_SEED := 2;
SetInfoLevel( InfoFusionSystems, 1 );
FS39_RecomputeGroup( 4, 4, 6981759 );
QUIT;
