if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
FS39_DIR := "<scratch directory with links data, scripts, r6c3_9302 to order39 and an empty logs>";
Read( FS_Repo( "order39/scripts/stage2.g" ) );
SetInfoLevel( InfoFusionSystems, 1 );
