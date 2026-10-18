G := GL( 6, 3 );
pts := Set( Orbit( G, NormedRowVector( IdentityMat( 6, GF(3) )[1] ), OnLines ) );
P := Image( ActionHomomorphism( G, pts, OnLines ) );
t := Runtime();
r := CALL_WITH_CATCH( MaximalSubgroupClassReps, [ P ] );
if r[1] then
    Print( "GL(6,3): ", Length( r[2] ), " classes of maximal subgroups, orders ", Collected( List( r[2], Size ) ), " (", Runtime() - t, " ms)\n" );
else
    Print( "GL(6,3): failed: ", r[2], " (", Runtime() - t, " ms)\n" );
fi;
QUIT;
