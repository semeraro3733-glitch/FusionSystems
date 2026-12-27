# Can GAP compute the maximal subgroups of GL(5,3), GL(6,3) (needed for a
# top-down enumeration of automizer candidates with cyclic Sylow)?
for n in [ 4, 5, 6 ] do
    G := GL( n, 3 );
    pts := Set( Orbit( G, NormedRowVector( IdentityMat( n, GF(3) )[1] ), OnLines ) );
    P := Image( ActionHomomorphism( G, pts, OnLines ) );
    t := Runtime();
    r := CALL_WITH_CATCH( MaximalSubgroupClassReps, [ P ] );
    if r[1] then
        Print( "GL(", n, ",3): ", Length( r[2] ), " classes of maximal subgroups, orders ", Collected( List( r[2], Size ) ), " (", Runtime() - t, " ms)\n" );
    else
        Print( "GL(", n, ",3): failed: ", r[2], " (", Runtime() - t, " ms)\n" );
    fi;
od;
QUIT;
