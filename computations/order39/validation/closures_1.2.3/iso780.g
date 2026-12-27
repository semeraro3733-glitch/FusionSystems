# the 8 systems on SmallGroup(7^6,780): stored (order76/data/systems/780.g) against those of the run with package 1.2.3 (plain checkpoint)
SCR := "<scratch>/";
Read( FS76_Path( "data/systems/780.g" ) );
S := SmallGroup( 7^6, 780 );
old := List( FS76_SYSTEMS_780, r -> FS76_SystemFromData( S, r.data ) );
lines := Filtered( SplitString( StringFile( Concatenation( SCR, "harness/76_780_plain_ckpt.txt" ) ), "\n" ), l -> StartsWith( l, "D: " ) );
new := List( lines, l -> FS76_SystemFromData( S, EvalString( l{[ 4 .. Length( l ) ]} ) ) );
Print( "#ISO ", Length( old ), " stored, ", Length( new ), " new\n" );
used := [];
ok := Length( old ) = Length( new );
for F in new do
    pos := PositionProperty( [ 1 .. Length( old ) ], j -> not j in used and IsIsomorphicFusionSystems( F, old[j] ) );
    if pos = fail then ok := false; Print( "#ISO no stored system isomorphic to a new one\n" ); else Add( used, pos ); fi;
od;
Print( "#ISO result: ", ok, " (matching ", used, ")\n" );
QUIT;
