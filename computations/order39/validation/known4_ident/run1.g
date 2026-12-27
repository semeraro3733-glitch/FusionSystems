# known.4: products and diagonals of the systems on C3 wr C3 and (C3 wr C3) x C3 (13 December 2026)
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/known4_ident/ident4.g" ) );
FSP_Identify3( "known.4", 259903703777976785330044350025367552 );
QUIT;
