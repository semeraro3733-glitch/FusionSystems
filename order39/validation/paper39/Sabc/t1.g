Read( "<scratch>/fam/model.g" );
LoadPackage( "polycyclic", false );
# which sign choices give consistent presentations for all parameters?
for e1 in [ 1, -1 ] do for e2 in [ 1, -1 ] do for e3 in [ 1, -1, 0 ] do for e4 in [ 1, -1, 0 ] do
    EPS := [ e1, e2, e3, e4 ];
    n := 0; ok := true;
    for a in [ om^0, om ] do for b in [ 0 * om, om^0, om ] do for c in [ 0 * om, om^3 ] do
        if ok then G := ModelGroup( a, b, c ); if G = fail then ok := false; else n := n + 1; fi; fi;
    od; od; od;
    if ok then Print( "#EPS ", EPS, " consistent for ", n, " parameters\n" ); fi;
od; od; od; od;
QUIT;
