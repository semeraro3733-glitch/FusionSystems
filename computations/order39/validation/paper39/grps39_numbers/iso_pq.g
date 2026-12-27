# Are the groups with codes A1 and A2 (order 3^9) isomorphic?  Standard presentations by ANUPQ, compared as IsPqIsomorphicPGroup does
LoadPackage( "anupq", false ); LoadPackage( "autpgrp", false );
SPof := G -> PqStandardPresentation( PqFpGroupPcGroup( G ) : Prime := 3, ClassBound := PClassPGroup( G ) );
SPext := P -> [ Length( GeneratorsOfGroup( FreeGroupOfFpGroup( P ) ) ), List( RelatorsOfFpGroup( P ), ExtRepOfObj ) ];
for j in PAIRS do
    t := Runtime();
    e1 := SPext( SPof( PcGroupCode( j[2], 3^9 ) ) ); Print( "#1 ", j[1], " ", Runtime() - t, " ms\n" );
    e2 := SPext( SPof( PcGroupCode( j[3], 3^9 ) ) );
    Print( "#ISO ", j[1], " ", e1 = e2, "\n" );
    PrintTo( Concatenation( "<scratch>/libcmp/iso_", j[1], ".sp" ), "SP1 := ", e1, ";\nSP2 := ", e2, ";\n" );
od;
Print( "#DONE\n" );
QUIT;
