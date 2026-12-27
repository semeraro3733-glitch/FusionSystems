if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/radical_lift/old_vs_fixed.g" ) );
for n in [ 40744, 226013 ] do FS_RadicalAuditGroup( Concatenation( "3^8 #", String( n ) ), SmallGroup( 6561, n ) ); od;
QUIT;
