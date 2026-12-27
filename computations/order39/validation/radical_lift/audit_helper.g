# For a helper session: the audit of the FS_RadicalCandidates lifting bug (FusionSystems <= 1.2.8) on its own
# Stage 1b survivors with a non-elementary-abelian candidate of index >= 9.  Needs FusionSystems 1.2.9 and
# order39/validation/radical_lift/old_vs_fixed.g from the default branch.  Input: a file of lines label;code
# (FS39_AUDIT_INPUT), output: the #A lines on standard output.
#   usage: gap -q -b -o 4g -l ";<repo>/gap" scripts/stage2.g -c 'FS39_AUDIT_INPUT := "audit_in.txt";' validation/radical_lift/audit_helper.g
Read( FS39_Path( "validation/radical_lift/old_vs_fixed.g" ) );
BreakOnError := false;
FS39AuditList := List( Filtered( SplitString( StringFile( FS39_AUDIT_INPUT ), "\n" ), x -> x <> "" ), x -> SplitString( x, ";" ) );
for x in FS39AuditList do
    r := CALL_WITH_CATCH( FS_RadicalAuditGroup, [ x[1], PcGroupCode( Int( x[2] ), 3^9 ) ] );
    if not r[1] then Print( "#A ", x[1], ": ERROR\n" ); fi;
od;
Print( "#A done\n" );
QUIT;
