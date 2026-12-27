# The audit of the FS_RadicalCandidates lifting bug for the 3^8 Stage 1b survivors with a non-elementary-abelian
# candidate of index >= 9 (groups_38.txt, from ../../../order38/data/snapshot/stage1b_survivors.txt).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/radical_lift/old_vs_fixed.g" ) );
BreakOnError := false;
FS39AuditList := List( Filtered( SplitString( StringFile( FS_Repo( "order39/validation/radical_lift/groups_38.txt" ) ), "\n" ), x -> x <> "" ), Int );
for n in FS39AuditList do
    r := CALL_WITH_CATCH( FS_RadicalAuditGroup, [ Concatenation( "3^8 #", String( n ) ), SmallGroup( 6561, n ) ] );
    if not r[1] then Print( "#A 3^8 #", n, ": ERROR\n" ); fi;
od;
Print( "#A done\n" );
QUIT;
