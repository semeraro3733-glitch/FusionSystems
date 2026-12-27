# the three r4c4 groups with systems of this session's units u2327-u2329 (29 November 2026)
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/r4c4_products/ident_products.g" ) );
FSP_Identify( "r4c4.6981759", 307236173374053286183455568607467609080712945651454982934 );
FSP_Identify( "r4c4.6980491", 15609214722047111018821092750468303057778435004971794 );
FSP_Identify( "r4c4.6984357", 307236173374053286183455568607467609081751746645191703318 );
QUIT;
