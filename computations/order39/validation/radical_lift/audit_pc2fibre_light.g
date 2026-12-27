# The light audit for pc2fibre: Stage 2 of these p-class 2 groups takes the automizer candidates of an index-9 class from
# FS39_Stage2Candidates (scripts/pclass2_a2.g, from 18 November 2026, before every pc2fibre result), and only falls back to
# the package (and possibly FS_RadicalCandidates) if that returns fail.  So for each non-elementary-abelian candidate class
# of index >= 9: is FS39_Stage2Candidates( S, P ) <> fail?  If so, the radical path was not taken.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/radical_lift/old_vs_fixed.g" ) );
BreakOnError := false;
FS39LightAudit := function( label, S )
    local cheap, c, u;
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then Print( "#L ", label, ": Stage 1a rejects\n" ); return; fi;
    for c in cheap.cands do
        if c.elab or c.index < 9 then continue; fi;
        u := FS39_Stage2Candidates( S, c.E );
        if u = fail then
            Print( "#L ", label, ": |P| = ", Size( c.E ), " ", c.type, ": FAIL (the package would decide)\n" );
            Print( "#L ", label, ":   radical comparison: ", FS_RadicalLiftCompare( FS_OutData( c.E ).Mbar, 3, Image( FS_OutData( c.E ).q, FS_AutSubgroup( FS_AutHandle( c.E ), FS_AutomizerGenerators( S, c.E ) ) ) ), "\n" );
        elif IsRecord( u ) then
            Print( "#L ", label, ": |P| = ", Size( c.E ), " ", c.type, ": handled (", Length( u.closures ), " closures)\n" );
        else
            Print( "#L ", label, ": |P| = ", Size( c.E ), " ", c.type, ": handled (", Length( u ), " candidates)\n" );
        fi;
    od;
end;
FS39AuditList := List( Filtered( SplitString( StringFile( FS_Repo( "order39/validation/radical_lift/groups_pc2fibre.txt" ) ), "\n" ), x -> x <> "" ), x -> SplitString( x, ";" ) );
for x in FS39AuditList do
    r := CALL_WITH_CATCH( FS39LightAudit, [ x[1], PcGroupCode( Int( x[2] ), 3^9 ) ] );
    if not r[1] then Print( "#L ", x[1], ": ERROR\n" ); fi;
od;
Print( "#L done\n" );
QUIT;
