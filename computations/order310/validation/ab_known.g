#############################################################################
##  ab_known.g   the condition (AB) of ../scripts/elab310.g on the known fusion systems of results/ (orders 3^3 - 3^9)
##
##  For every essential subgroup P of every system that is abelian and not normal in S the function S1_ABTest must give true.
##  to be set before (optional):  AB_DIRS (default [ "3_3", ..., "3_9" ])
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../results/load.g" ) );;
S1_REPO := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/" );;
s := StringFile( Concatenation( S1_REPO, "order310/scripts/elab310.g" ) );;
i := PositionSublist( s, "S1_ABTest := " );; j := PositionSublist( s, "end;;", i );; Read( InputTextString( s{[ i .. j + 4 ]} ) );;
if not IsBound( AB_DIRS ) then AB_DIRS := [ "3_3", "3_4", "3_5", "3_6", "3_7", "3_8", "3_9" ]; fi;
for dir in AB_DIRS do
    nsys := 0; nab := 0; bad := 0; qs := [];
    for x in FusionResultsGroups( dir ) do
        for j in [ 1 .. x[2] ] do
            F := FusionResult( dir, x[1], j ); nsys := nsys + 1;
            for P in F!.ess do
                if not IsAbelian( P ) or IsNormal( F!.S, P ) then continue; fi;
                nab := nab + 1; Add( qs, Size( Normalizer( F!.S, P ) ) / Size( P ) );
                if not S1_ABTest( F!.S, P ) then bad := bad + 1; Print( "#E ", dir, " ", x[1], " ", j, "\n" ); fi;
            od;
        od;
    od;
    Print( "AB ", dir, ": ", nsys, " systems, ", nab, " abelian essential subgroups that are not normal in S, |N_S(P)/P| ", Collected( qs ), ", condition not satisfied: ", bad, "\n" );
od;
Print( "END\n" ); QUIT;
