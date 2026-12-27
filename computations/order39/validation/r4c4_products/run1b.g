# the two r4c4 product groups 6980491 (W x B) and 6984357 (Y x B), 29 November 2026 (r4c4.6981759: run1.g, run1_6981759.out)
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/r4c4_products/ident_products.g" ) );
FSP_Identify( "r4c4.6980491", 15609214722047111018821092750468303057778435004971794 );
FSP_Identify( "r4c4.6984357", 307236173374053286183455568607467609081751746645191703318 );
QUIT;
