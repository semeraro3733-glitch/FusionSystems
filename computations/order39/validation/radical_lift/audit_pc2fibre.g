# The audit of the FS_RadicalCandidates lifting bug for the 3^9 Stage 1b survivors with a non-elementary-abelian
# candidate of index >= 9 (groups_pc2fibre.txt: label;code).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/radical_lift/old_vs_fixed.g" ) );
BreakOnError := false;
FS39AuditList := List( Filtered( SplitString( StringFile( FS_Repo( "order39/validation/radical_lift/groups_pc2fibre.txt" ) ), "\n" ), x -> x <> "" ), x -> SplitString( x, ";" ) );
for x in FS39AuditList do
    r := CALL_WITH_CATCH( FS_RadicalAuditGroup, [ x[1], PcGroupCode( Int( x[2] ), 3^9 ) ] );
    if not r[1] then Print( "#A ", x[1], ": ERROR\n" ); fi;
od;
Print( "#A done\n" );
QUIT;
